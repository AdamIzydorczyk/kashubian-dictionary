package tk.aizydorczyk.kashubian.crud.model.graphql.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

data class QuotesCriteriaExpression(
    val id: NumericCriteria?,
    val note: NumericCriteria?,
    val quote: StringCriteria?)