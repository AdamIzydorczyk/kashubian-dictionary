package tk.aizydorczyk.kashubian.crud.model.graphql.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

data class SynonymsCriteriaExpression(
    val id: NumericCriteria?,
    val note: StringCriteria?,
    val synonym: MeaningsCriteriaExpressionSimplified?)