package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/** The antonym edge of the sense being written — see SynonymDraft for the id pattern. */
data class AntonymDraft(
        val antonym: Long,
        val note: LocalizedText?
)
