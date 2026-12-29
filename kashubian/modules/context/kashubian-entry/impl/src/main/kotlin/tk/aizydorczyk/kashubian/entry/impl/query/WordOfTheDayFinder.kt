package tk.aizydorczyk.kashubian.entry.impl.query

import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.entry.impl.graph.toGraph
import tk.aizydorczyk.kashubian.entry.out.graph.model.LocalizedTextGraphQL
import tk.aizydorczyk.kashubian.persistence.out.entry.store.WordOfTheDayStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.WordOfTheDayRecord
import java.time.Clock
import java.time.LocalDateTime
import java.time.LocalDateTime.now
import java.util.concurrent.atomic.AtomicReference
import java.util.function.Supplier

@Component
class WordOfTheDayFinder(
    private val kashubianEntryRepository: WordOfTheDayStore,
    clockProvider: Supplier<Clock>) {

    val clock = clockProvider.get()

    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)
    val cache = AtomicReference(CachedWordOfTheDay(0L, WordOfTheDay(-1L, "", 1, 1, emptyList())))

    @Transactional(readOnly = true)
    fun find(): WordOfTheDay {
        val currentDay = now(clock)

        val seed = prepareSeed(currentDay)

        if (cache.seed() == seed) {
            return cache.wordOfTheDay()
        }

        val wordOfTheDay = kashubianEntryRepository.findRandomWordOfTheDay("0.$seed".toDouble())
            .let(::groupDefinitions)

        cache.getAndSet(CachedWordOfTheDay(seed = seed, wordOfTheDay = wordOfTheDay))
        logger.info("Word of day for $currentDay selected and cached")
        return wordOfTheDay
    }

    private fun prepareSeed(currentDay: LocalDateTime): Long = if (currentDay.hour < 12) {
        currentDay.toLocalDate().toEpochDay() * 2
    } else {
        currentDay.toLocalDate().toEpochDay() * 3
    }

    private fun groupDefinitions(wordOfTheDayProjections: List<WordOfTheDayRecord>) =
        wordOfTheDayProjections.groupBy { Pair(it.entryId, it.word) }.map { (word, records) ->
            // one entry, one label: the sense numbers are the same on every row of this group,
            // and the card needs them to name *which* sense of the word it picked (F11)
            WordOfTheDay(
                    entryId = word.first,
                    word = word.second,
                    homographNumber = records.first().homographNumber,
                    homographTotal = records.first().homographTotal,
                    definitions = records.map { record -> record.definition.toGraph() })
        }.ifEmpty { listOf(WordOfTheDay(-1L, "", 1, 1, emptyList())) }.first()


    data class CachedWordOfTheDay(val seed: Long, val wordOfTheDay: WordOfTheDay)
}

fun AtomicReference<WordOfTheDayFinder.CachedWordOfTheDay>.seed() = this.get().seed

fun AtomicReference<WordOfTheDayFinder.CachedWordOfTheDay>.wordOfTheDay() = this.get().wordOfTheDay

/** The day's word and its definitions; the two homograph values are what lets the card say
 *  which article of a spelled-alike word was picked (HOMOGRAPH_PLAN.md F11, D7). */
data class WordOfTheDay(val entryId: Long, val word: String,
    val homographNumber: Int, val homographTotal: Int,
    val definitions: List<LocalizedTextGraphQL>)