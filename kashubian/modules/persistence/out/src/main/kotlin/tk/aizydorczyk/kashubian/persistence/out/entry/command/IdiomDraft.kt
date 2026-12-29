package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class IdiomDraft(
    val id: Long,
    val idiom: String,
    val note: LocalizedText?,
    val meaning: Long
)
