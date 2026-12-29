package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria

data class AntonymsCriteriaExpression(
    val id: NumericCriteria?,
    val note: LocalizedTextCriteriaExpression?,
    val antonym: MeaningsCriteriaExpressionSimplified?)