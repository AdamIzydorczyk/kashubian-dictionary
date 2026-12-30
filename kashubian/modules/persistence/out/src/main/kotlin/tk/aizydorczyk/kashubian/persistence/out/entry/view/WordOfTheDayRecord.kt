package tk.aizydorczyk.kashubian.persistence.out.entry.view

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One sense of the day's word, as `find_word_of_the_day` answers it: the entry's homograph facts
 * (F11 of HOMOGRAPH_PLAN.md) say *which* `czë` today's pick was, and `position` says which of its
 * senses this row is — the number the reader counts by, and the order the rows come in
 * (SENSE_PLAN.md D1). The client composes the label; these are only the numbers.
 */
data class WordOfTheDayRecord(val entryId: Long, val word: String,
    val homographNumber: Int, val homographTotal: Int, val position: Int,
    val definition: LocalizedText)
