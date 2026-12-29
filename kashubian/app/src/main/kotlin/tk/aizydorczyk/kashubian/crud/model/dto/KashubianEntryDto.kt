package tk.aizydorczyk.kashubian.crud.model.dto

import tools.jackson.databind.node.ObjectNode
import io.swagger.v3.oas.annotations.media.Schema
import tk.aizydorczyk.kashubian.crud.model.value.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.crud.model.value.PartOfSpeechType
import tk.aizydorczyk.kashubian.crud.model.value.ValidationMessages.Companion.IS_BLANK
import tk.aizydorczyk.kashubian.crud.model.value.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.crud.model.value.ValidationMessages.Companion.LENGTH_100_EXCEED
import tk.aizydorczyk.kashubian.crud.model.value.ValidationMessages.Companion.NOT_CONTAINS_AT_LEAST_ONE_MEANING
import tk.aizydorczyk.kashubian.crud.validator.CorrectVariationJsonFormatByPartOfSpeechSubType
import tk.aizydorczyk.kashubian.crud.validator.EntryExists
import tk.aizydorczyk.kashubian.crud.validator.HyperonimIdNotInUpdatedEntryMeaningsHyperonims
import tk.aizydorczyk.kashubian.crud.validator.HyperonimIdsCannotRepeatedInMeanings
import tk.aizydorczyk.kashubian.crud.validator.NotInUpdatedEntryBases
import tk.aizydorczyk.kashubian.crud.validator.NotInUpdatedEntryDerivatives
import tk.aizydorczyk.kashubian.crud.validator.NotUpdatedEntry
import tk.aizydorczyk.kashubian.crud.validator.OnCreate
import tk.aizydorczyk.kashubian.crud.validator.OnUpdate
import tk.aizydorczyk.kashubian.crud.validator.PartOfSpeechAndSubTypeConsistent
import tk.aizydorczyk.kashubian.crud.validator.UnchangedWordToNonUnique
import tk.aizydorczyk.kashubian.crud.validator.UniqueWord
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotEmpty
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size

@CorrectVariationJsonFormatByPartOfSpeechSubType(groups = [OnCreate::class, OnUpdate::class])
@PartOfSpeechAndSubTypeConsistent(groups = [OnCreate::class, OnUpdate::class])
data class KashubianEntryDto(
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:UniqueWord(groups = [OnCreate::class])
    @field:UnchangedWordToNonUnique(groups = [OnUpdate::class])
    @field:NotBlank(message = IS_BLANK, groups = [OnCreate::class, OnUpdate::class])
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val word: String?,
    val note: String?,
    // Jackson 3's kotlin module treats non-null params without defaults as required
    // creator properties; the old Jackson 2 leniency for absent primitives was false/0.
    val priority: Boolean = false,
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @Schema(example = "NOUN")
    val partOfSpeech: PartOfSpeechType?,
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @Schema(example = "MASCULINE")
    val partOfSpeechSubType: PartOfSpeechSubType?,
    val variation: ObjectNode?,
    @field:EntryExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotUpdatedEntry(groups = [OnUpdate::class])
    @field:NotInUpdatedEntryBases(groups = [OnUpdate::class])
    @field:NotInUpdatedEntryDerivatives(groups = [OnUpdate::class])
    var base: Long?,
    @field:Valid
    @field:NotEmpty(message = NOT_CONTAINS_AT_LEAST_ONE_MEANING, groups = [OnCreate::class, OnUpdate::class])
    @field:HyperonimIdNotInUpdatedEntryMeaningsHyperonims(groups = [OnUpdate::class])
    @field:HyperonimIdsCannotRepeatedInMeanings(groups = [OnCreate::class, OnUpdate::class])
    val meanings: List<MeaningDto> = emptyList(),
    @field:Valid
    val others: List<OtherDto> = emptyList()
)