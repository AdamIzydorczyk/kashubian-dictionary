package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One proverb of a sense. No id for the row and no field naming its sense: the store knows which
 * sense it is writing under, and pairs these rows by position against the rows already stored
 ('reconcile') — the way every child list of this aggregate is written. What is here is only what
 * a payload states, in the order ProverbDto states it.
 */
data class ProverbDraft(
        val proverb: String,
        val note: LocalizedText?
)
