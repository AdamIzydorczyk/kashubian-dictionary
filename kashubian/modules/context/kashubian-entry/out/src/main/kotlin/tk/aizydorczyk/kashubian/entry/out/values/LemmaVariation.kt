package tk.aizydorczyk.kashubian.entry.out.values

/**
 * What an entry of a part of speech that does not inflect holds about its word (SENSE_PLAN.md D5).
 *
 * `lemma` is the paradigm of the word itself (VARIATION_PLAN.md D6): the parts of speech the
 * validator gives no case or person table — pronouns that do not inflect, prepositions,
 * conjunctions, interjections, particles — are described by it, and its one slot is the headword,
 * which is why until now any `variation` for one of them was refused. That refusal said two things
 * at once, and D5 separates them: such an entry has no *inflection*, and it may still be spelled
 * more than one way. This class is the second of those two statements, so the validator has a class
 * to read it as — the same way every other part of speech has one — rather than a branch that
 * decides what is allowed by hand.
 *
 * The headword is not a field here: it is `kashubian_entry.word`, and the store writes the matching
 * `word` row from it (VARIATION_PLAN.md D6). What is left for the payload of such an entry to carry
 * is what the word is also spelled as.
 */
data class LemmaVariation(
    val variant: VariantSpellings?,
)
