package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.entry.out.graph.criteria.SenseCriteriaExpressionSimplified
import tk.aizydorczyk.kashubian.shared.graph.CriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.JsonCriteria

/**
 * Searching what words mean (SENSE_PLAN.md D9). The rows this matches are senses; the entries that
 * mean them are reached through the links, so `kashubianEntry` means "linked by an entry matching
 * this" — a sense a noun and a verb both mean matches either search, which is the truth about it.
 *
 * This is also D11's assignment picker: `definition` and `translation` in one call, paged, each
 * candidate carrying its reach.
 */
data class SensesCriteriaExpression(
    val id: NumericCriteria?,
    val origin: StringCriteria?,
    val definition: LocalizedTextCriteriaExpression?,
    val translation: TranslationCriteriaExpression?,
    val hyperonym: SenseCriteriaExpressionSimplified?,
    val hyperonyms: JsonCriteria?,
    val hyponyms: JsonCriteria?,
    val synonyms: SynonymsCriteriaExpression?,
    val proverbs: ProverbsCriteriaExpression?,
    val quotes: QuotesCriteriaExpression?,
    val antonyms: AntonymsCriteriaExpression?,
    val examples: ExamplesCriteriaExpression?,
    val idioms: IdiomsCriteriaExpression?,
    val kashubianEntry: KashubianEntryCriteriaExpressionSimplified?) : CriteriaExpression
