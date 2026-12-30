package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria

/**
 * Searching a translation as the rows are (SENSE_PLAN.md D4): one language, one word.
 *
 * `language` is the code the row speaks (`pl`, `en`, `de`, `uk`) — the same value the write path
 * sends and the composite index is keyed on, so naming it is what makes a word search read that
 * index instead of the whole table. `normalizedText` with `BY_NORMALIZED` is the prefix match the
 * reverse dictionary is made of.
 */
data class TranslationCriteriaExpression(
    val id: NumericCriteria?,
    val language: StringCriteria?,
    val text: StringCriteria?,
    val normalizedText: NormalizedCriteria?)
