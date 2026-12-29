package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class OtherDraft(
    val id: Long,
    val note: LocalizedText?,
    val other: Long,
    val kashubianEntry: Long
)
