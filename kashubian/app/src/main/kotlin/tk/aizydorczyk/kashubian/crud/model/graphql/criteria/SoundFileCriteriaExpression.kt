package tk.aizydorczyk.kashubian.crud.model.graphql.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

data class SoundFileCriteriaExpression(
    val id: NumericCriteria?,
    val type: StringCriteria?,
    val fileName: StringCriteria?)