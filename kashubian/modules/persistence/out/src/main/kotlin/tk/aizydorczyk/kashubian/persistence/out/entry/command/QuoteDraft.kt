package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class QuoteDraft(
    val id: Long,
    val quote: String,
    val note: LocalizedText?,
    val meaning: Long
)
