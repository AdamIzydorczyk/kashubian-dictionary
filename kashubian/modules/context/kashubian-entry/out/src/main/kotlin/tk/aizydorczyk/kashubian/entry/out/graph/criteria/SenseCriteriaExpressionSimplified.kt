package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria

/** A sense addressed where the query is about something else: a synonym's or an antonym's target, a
 *  hypernym. Stopping here is what keeps a criteria expression finite — a sense that reaches an
 *  entry that reaches a sense would otherwise never end. */
data class SenseCriteriaExpressionSimplified(
    val id: NumericCriteria?,
    val definition: LocalizedTextCriteriaExpression?,
    val kashubianEntry: KashubianEntryCriteriaExpressionSimplified?)
