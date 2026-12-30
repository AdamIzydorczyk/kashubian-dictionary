package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria

/**
 * An entry named just enough to search by — what the assignment picker's POS pre-filter (§5)
 * names, and what the `senses`/`kashubianEntry` criteria reach through the links.
 * `partOfSpeech` is the enum name as stored; a shared sense means nothing by itself, so the
 * filter says which of the entries linking it must match (SENSE_PLAN.md D1).
 */
data class KashubianEntryCriteriaExpressionSimplified(
    val id: NumericCriteria?,
    val word: StringCriteria?,
    val normalizedWord: NormalizedCriteria?,
    val partOfSpeech: StringCriteria?)