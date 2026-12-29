package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria

data class MeaningsCriteriaExpressionSimplified(
    val id: NumericCriteria?,
    val definition: LocalizedTextCriteriaExpression?,
    val kashubianEntry: KashubianEntryCriteriaExpressionSimplified?)