package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * The "see also" edge of an entry: 'other' is another entry's id — an assignment, so an id, in
 * the same shape as a synonym target or a hypernym (D11: found by search, never retyped). No row
 * id and no field naming the entry this belongs to; the store knows it. See ProverbDraft.
 */
data class OtherDraft(
    val other: Long,
    val note: LocalizedText?
)
