package tk.aizydorczyk.kashubian.persistence.out.entry.view

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class WordOfTheDayRecord(val entryId: Long, val word: String, val definition: LocalizedText)
