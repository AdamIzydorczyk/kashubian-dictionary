package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

/**
 * Searching a text that exists in several languages searches one language at a time: `note` and
 * `definition` in the criteria expressions are this, so a search says both what text it looks for
 * and which language's text of it. An entry whose definition exists only in Kashubian-to-Polish
 * prose is not found by an English definition search — which is the honest answer, not a gap.
 */
data class LocalizedTextCriteriaExpression(
    val polish: StringCriteria?,
    val english: StringCriteria?,
    val german: StringCriteria?,
    val ukrainian: StringCriteria?,
    val kashubian: StringCriteria?)
