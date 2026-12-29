package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class SynonymDraft(
    val id: Long,
    val note: LocalizedText?,
    val synonym: Long,
    val meaning: Long
)
