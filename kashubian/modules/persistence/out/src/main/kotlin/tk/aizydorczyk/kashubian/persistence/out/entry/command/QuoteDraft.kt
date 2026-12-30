package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/** One quote of a sense — see ProverbDraft for why no row id or parent appears here. */
data class QuoteDraft(
        val quote: String,
        val note: LocalizedText?
)
