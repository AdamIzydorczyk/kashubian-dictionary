package tk.aizydorczyk.kashubian.crud.model.graphql.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria

data class KashubianEntryCriteriaExpressionSimplified(
    val id: NumericCriteria?,
    val word: StringCriteria?,
    val normalizedWord: NormalizedCriteria?)