package tk.aizydorczyk.kashubian.crud.model.graphql.criteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria

data class TranslationCriteriaExpression(
    val id: NumericCriteria?,
    val polish: StringCriteria?,
    val normalizedPolish: NormalizedCriteria?,
    val english: StringCriteria?,
    val normalizedEnglish: NormalizedCriteria?,
    val german: StringCriteria?,
    val normalizedGerman: NormalizedCriteria?,
    val ukrainian: StringCriteria?,
    val normalizedUkrainian: NormalizedCriteria?)