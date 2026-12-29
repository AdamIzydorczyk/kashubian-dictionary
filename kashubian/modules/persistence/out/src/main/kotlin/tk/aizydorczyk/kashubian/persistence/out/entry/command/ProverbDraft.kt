package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class ProverbDraft(
    val id: Long,
    val proverb: String,
    val note: LocalizedText?,
    val meaning: Long
)
