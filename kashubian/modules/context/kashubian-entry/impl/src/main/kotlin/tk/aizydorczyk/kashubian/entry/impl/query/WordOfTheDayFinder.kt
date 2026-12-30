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
            .let(::groupSenses)

        cache.getAndSet(CachedWordOfTheDay(seed = seed, wordOfTheDay = wordOfTheDay))
        logger.info("Word of day for $currentDay selected and cached")
        return wordOfTheDay
    }

    private fun prepareSeed(currentDay: LocalDateTime): Long = if (currentDay.hour < 12) {
        currentDay.toLocalDate().toEpochDay() * 2
    } else {
        currentDay.toLocalDate().toEpochDay() * 3
    }

    /**
     * One entry, one label, its senses in the order the entry's own page lists them. The homograph
     * facts are the same on every row of such a group; each row is one sense of that entry and
     * carries the number a reader counts by (D1, F11 of HOMOGRAPH_PLAN.md). The function already
     * orders its rows by that number — ordering here is what makes it a property of this answer
     * rather than of a query plan.
     */
    private fun groupSenses(wordOfTheDayProjections: List<WordOfTheDayRecord>) =
        wordOfTheDayProjections.groupBy { Pair(it.entryId, it.word) }.map { (word, records) ->
            WordOfTheDay(
                    entryId = word.first,
                    word = word.second,
                    homographNumber = records.first().homographNumber,
                    homographTotal = records.first().homographTotal,
                    senses = records.sortedBy { it.position }
                            .map { record ->
                                SenseOfTheDay(position = record.position,
                                        definition = record.definition.toGraph())
                            })
        }.ifEmpty { listOf(WordOfTheDay(-1L, "", 1, 1, emptyList())) }.first()


    data class CachedWordOfTheDay(val seed: Long, val wordOfTheDay: WordOfTheDay)
}

fun AtomicReference<WordOfTheDayFinder.CachedWordOfTheDay>.seed() = this.get().seed

fun AtomicReference<WordOfTheDayFinder.CachedWordOfTheDay>.wordOfTheDay() = this.get().wordOfTheDay

/**
 * The day's word, the senses it was picked for, and the two homograph values that let the card say
 * which article of a spelled-alike word it is (HOMOGRAPH_PLAN.md F11, D7).
 *
 * Senses, not a list of definitions: since `V1_0_18__sense.sql` what a word means is a shared node
 * the entry links, and a card that quotes it quotes a numbered sense of that entry — `position` is
 * the same number the entry page numbers its senses with.
 */
data class WordOfTheDay(val entryId: Long, val word: String,
    val homographNumber: Int, val homographTotal: Int,
    val senses: List<SenseOfTheDay>)

/** One sense of the day's word: its number in the entry's list, and what it means. */
data class SenseOfTheDay(val position: Int, val definition: LocalizedTextGraphQL)
