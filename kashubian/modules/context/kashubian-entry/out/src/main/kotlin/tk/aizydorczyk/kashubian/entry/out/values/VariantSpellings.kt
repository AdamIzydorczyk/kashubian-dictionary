package tk.aizydorczyk.kashubian.entry.out.values

/**
 * The other spellings this word is written by (SENSE_PLAN.md D5).
 *
 * A spelling variant is not a see-also and never was: the corpus says so, because 16 of its
 * `other` rows point at an article whose word normalizes to exactly the same thing as the row's
 * own (`bląbòtac` → `blãbòtac`), and the note of such a row is the target headword written out as
 * prose. Facts travel as fields in this dictionary (HOMOGRAPH_PLAN did it for the numeral), so this
 * is that field: a form of the word, named `variant.spelling`, whose `normalized_form` makes the
 * variant resolve to the article through the index the inflected-form search already uses — one hop,
 * no new mechanism.
 *
 * The three fields are the family, not a limit anyone chose for its own sake: `word_form` addresses
 * a form by its slot (`pk_word_form (kashubian_entry_id, slot)`), so a second spelling is a second
 * name, and the vocabulary is generated from this class in both directions. Measured over
 * `kas_p3`, no pair of articles states more than one variant of another, so two of these three
 * fields are empty everywhere in the corpus; the third is headroom for the editor, and adding a
 * fourth spelling anyone needs means adding a field here and regenerating the vocabulary.
 *
 * Every part of speech has this family — a preposition can be spelled two ways as easily as a noun
 * can. That is not the same as it being part of inflection, and the vocabulary says the
 * difference: like `word` it belongs to the `lemma` paradigm, the one paradigm every part of
 * speech is described by (VARIATION_PLAN.md D6), so the family reaches every entry exactly once —
 * attached to the inflection paradigms too, `applicable_form_slot` would answer every inflected
 * part of speech twice.
 */
data class VariantSpellings(
    val spelling: String?,
    val spellingSecond: String?,
    val spellingThird: String?,
)
