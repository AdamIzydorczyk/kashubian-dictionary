package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.shared.graph.CriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.JsonCriteria

data class MeaningsCriteriaExpression(
    val id: NumericCriteria?,
    val origin: StringCriteria?,
    val definition: LocalizedTextCriteriaExpression?,
    val hyperonyms: JsonCriteria?,
    val hyponyms: JsonCriteria?,
    val synonyms: SynonymsCriteriaExpression?,
    val proverbs: ProverbsCriteriaExpression?,
    val translation: TranslationCriteriaExpression?,
    val quotes: QuotesCriteriaExpression?,
    val antonyms: AntonymsCriteriaExpression?,
    val examples: ExamplesCriteriaExpression?,
    val idioms: IdiomsCriteriaExpression?,
    val kashubianEntry: KashubianEntryCriteriaExpressionSimplified?) : CriteriaExpression