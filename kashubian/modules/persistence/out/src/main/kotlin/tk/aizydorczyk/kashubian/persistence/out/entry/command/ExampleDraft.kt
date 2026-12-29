package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class ExampleDraft(
    val id: Long,
    val example: String?,
    val note: LocalizedText?,
    val meaning: Long
)
