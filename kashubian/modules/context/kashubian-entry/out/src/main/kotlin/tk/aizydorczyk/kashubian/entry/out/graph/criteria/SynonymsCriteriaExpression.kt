package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria

data class SynonymsCriteriaExpression(
    val id: NumericCriteria?,
    val note: LocalizedTextCriteriaExpression?,
    val synonym: MeaningsCriteriaExpressionSimplified?)