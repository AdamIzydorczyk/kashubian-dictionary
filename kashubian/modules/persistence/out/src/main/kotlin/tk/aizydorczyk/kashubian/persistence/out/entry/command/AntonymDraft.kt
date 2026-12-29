package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class AntonymDraft(
    val id: Long,
    val note: LocalizedText?,
    val antonym: Long,
    val meaning: Long
)
