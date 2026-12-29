package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.view.WordOfTheDayRecord

/**
 * The day's words, chosen by the schema's `find_word_of_the_day` function for the given
 * seed. Named by its only consumer, the word-of-the-day finder.
 */
interface WordOfTheDayStore {

    fun findRandomWordOfTheDay(seed: Double): List<WordOfTheDayRecord>
}
