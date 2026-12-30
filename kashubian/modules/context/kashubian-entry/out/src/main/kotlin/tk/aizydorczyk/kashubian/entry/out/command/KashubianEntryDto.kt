package tk.aizydorczyk.kashubian.entry.out.command

import tools.jackson.databind.node.ObjectNode
import io.swagger.v3.oas.annotations.media.Schema
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_BLANK
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.LENGTH_100_EXCEED
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.NOT_CONTAINS_AT_LEAST_ONE_MEANING
import tk.aizydorczyk.kashubian.entry.out.validators.CorrectVariationJsonFormatByPartOfSpeechSubType
import tk.aizydorczyk.kashubian.entry.out.validators.EntryExists
import tk.aizydorczyk.kashubian.entry.out.validators.HyperonymSenseNotSkippingUpdatedEntryChain
import tk.aizydorczyk.kashubian.entry.out.validators.HyperonymSensesCannotBeRepeatedInMeanings
import tk.aizydorczyk.kashubian.entry.out.validators.NotInUpdatedEntryBases
import tk.aizydorczyk.kashubian.entry.out.validators.NotInUpdatedEntryDerivatives
import tk.aizydorczyk.kashubian.entry.out.validators.NotUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.PartOfSpeechAndSubTypeConsistent
import tk.aizydorczyk.kashubian.entry.out.validators.PositionDenseFromOne
import tk.aizydorczyk.kashubian.entry.out.validators.SameSenseNotLinkedTwiceToEntry
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotEmpty
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size

@CorrectVariationJsonFormatByPartOfSpeechSubType(groups = [OnCreate::class, OnUpdate::class])
@PartOfSpeechAndSubTypeConsistent(groups = [OnCreate::class, OnUpdate::class])
data class KashubianEntryDto(
    // no uniqueness validator on the word: a word may name several articles (homographs), and the
    // store assigns the sense number that makes (word, number) unique (HOMOGRAPH_PLAN.md D1, D4)
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:NotBlank(message = IS_BLANK, groups = [OnCreate::class, OnUpdate::class])
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val word: String?,
    val note: LocalizedTextDto?,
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
    // the three rules a *list* of links can break, and no single link can: an order with a hole
    // in it, one sense linked twice by one entry, one class stated twice (D8)
    @field:PositionDenseFromOne(groups = [OnCreate::class, OnUpdate::class])
    @field:SameSenseNotLinkedTwiceToEntry(groups = [OnCreate::class, OnUpdate::class])
    @field:HyperonymSensesCannotBeRepeatedInMeanings(groups = [OnCreate::class, OnUpdate::class])
    @field:HyperonymSenseNotSkippingUpdatedEntryChain(groups = [OnUpdate::class])
    val meanings: List<MeaningDto> = emptyList(),
    @field:Valid
    val others: List<OtherDto> = emptyList()
)