package tk.aizydorczyk.kashubian.entry.out.graph.criteria

import tk.aizydorczyk.kashubian.shared.graph.CriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.NumericCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.JsonCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.BooleanCriteria

data class KashubianEntryCriteriaExpression(
    val id: NumericCriteria?,
    val note: LocalizedTextCriteriaExpression?,
    val word: StringCriteria?,
    val bases: JsonCriteria?,
    val derivatives: JsonCriteria?,
    val normalizedWord: NormalizedCriteria?,
    val wordForms: WordFormsCriteriaExpression?,
    val priority: BooleanCriteria?,
    val soundFile: SoundFileCriteriaExpression?,
    val others: OthersCriteriaExpression?,
    // what the entry means: the criterion is about a sense, the row it matches is one of the
    // entry's links (SENSE_PLAN.md D9)
    val senses: SensesCriteriaExpression?) : CriteriaExpression
