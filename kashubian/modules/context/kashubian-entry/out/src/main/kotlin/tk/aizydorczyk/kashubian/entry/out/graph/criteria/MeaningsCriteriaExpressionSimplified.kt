package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

data class MeaningsCriteriaExpressionSimplified(
    val id: NumericCriteria?,
    val definition: StringCriteria?,
    val kashubianEntry: KashubianEntryCriteriaExpressionSimplified?)