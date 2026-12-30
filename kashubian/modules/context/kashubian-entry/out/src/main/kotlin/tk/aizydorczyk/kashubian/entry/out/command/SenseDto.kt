package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.AnyLanguageFilled
import tk.aizydorczyk.kashubian.entry.out.validators.HyperonymSenseNotInUpdatedEntrySensesHyponyms
import tk.aizydorczyk.kashubian.entry.out.validators.NotSenseOfUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.SenseExists
import jakarta.validation.Valid
import jakarta.validation.constraints.NotNull

/**
 * A sense as the write path describes it (D8): the content a `meaning` link points at —
 * definition, translations as rows per language, etymology, the hypernym edge, and the sense's
 * examples, idioms, quotes, proverbs and synonym/antonym edges. This is the half of the P1
 * split that is *shared*: a sense may be linked by N entries, and naming it inline here either
 * creates it (a create, or an update at a position with no link yet) or edits it for all N at
 * once — D7's “shared means shared”; detaching one entry is a link edit, `senseId` to an
 * existing sense, not a copy of this content.
 *
 * `hyperonym`, `synonyms` and `antonyms` address senses by id (D8): edges between meanings were
 * edges between senses all along (P1 measured it), and D11 is the editor picking those ids by
 * *finding*, never retyping — the search that serves the picking is P5's `findAllSenses`.
 */
data class SenseDto(
    @field:Valid
    val translations: List<TranslationDto> = emptyList(),
    // the one text a sense may not lack: an entry says it has this meaning, and nothing about
    // it says what it means — the schema's own trigger asks it at commit
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:AnyLanguageFilled(groups = [OnCreate::class, OnUpdate::class])
    val definition: LocalizedTextDto?,
    val origin: String?,
    @field:SenseExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotSenseOfUpdatedEntry(groups = [OnUpdate::class])
    @field:HyperonymSenseNotInUpdatedEntrySensesHyponyms(groups = [OnUpdate::class])
    var hyperonym: Long?,
    @field:Valid
    val proverbs: List<ProverbDto> = emptyList(),
    @field:Valid
    val idioms: List<IdiomDto> = emptyList(),
    @field:Valid
    val quotes: List<QuoteDto> = emptyList(),
    @field:Valid
    val examples: List<ExampleDto> = emptyList(),
    @field:Valid
    val synonyms: List<SynonymDto> = emptyList(),
    @field:Valid
    val antonyms: List<AntonymDto> = emptyList()
)
