package tk.aizydorczyk.kashubian.persistence.out.entry.view

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One word of the day, as `find_word_of_the_day` answers it. The homograph facts ride along
 * (F11 of HOMOGRAPH_PLAN.md): the card names one entry, and without the sense number and the
 * count of senses a reader cannot tell *which* `czë` today's pick was. The client composes the
 * label; this is only the numbers.
 */
data class WordOfTheDayRecord(val entryId: Long, val word: String,
    val homographNumber: Int, val homographTotal: Int, val definition: LocalizedText)
