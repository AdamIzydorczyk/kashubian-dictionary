package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.AnyLanguageFilled
import tk.aizydorczyk.kashubian.entry.out.validators.MeaningExists
import tk.aizydorczyk.kashubian.entry.out.validators.NotInUpdatedEntryMeaningsHyponims
import tk.aizydorczyk.kashubian.entry.out.validators.NotMeaningOfUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import jakarta.validation.Valid
import jakarta.validation.constraints.NotNull

data class MeaningDto(
    @field:Valid
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    val translation: TranslationDto?,
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:AnyLanguageFilled(groups = [OnCreate::class, OnUpdate::class])
    val definition: LocalizedTextDto?,
    val origin: String?,
    @field:MeaningExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotMeaningOfUpdatedEntry(groups = [OnUpdate::class])
    @field:NotInUpdatedEntryMeaningsHyponims(groups = [OnUpdate::class])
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
