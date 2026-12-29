package tk.aizydorczyk.kashubian.entry.out.graph.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

data class ExamplesCriteriaExpression(
    val id: NumericCriteria?,
    val note: LocalizedTextCriteriaExpression?,
    val example: StringCriteria?)