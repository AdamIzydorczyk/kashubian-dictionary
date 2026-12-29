package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria

/**
 * The forms of an entry as a search criterion (VARIATION_PLAN.md F1): the one thing worth asking
 * about a form is which word it is, so this asks by normalized text and nothing else. It reaches a
 * `word_form` row, which is why an entry is found by an inflected form as well as by its
 * headword - the headword is a form row too (D6).
 */
data class WordFormsCriteriaExpression(
    val normalizedForm: NormalizedCriteria?)
