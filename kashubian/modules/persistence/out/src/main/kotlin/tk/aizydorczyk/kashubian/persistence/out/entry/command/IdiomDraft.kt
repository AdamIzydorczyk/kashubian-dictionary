package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/** One idiom of a sense — see ProverbDraft for why no row id or parent appears here. */
data class IdiomDraft(
        val idiom: String,
        val note: LocalizedText?
)
