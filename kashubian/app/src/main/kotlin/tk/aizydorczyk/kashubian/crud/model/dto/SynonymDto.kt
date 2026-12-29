package tk.aizydorczyk.kashubian.crud.model.dto

import tk.aizydorczyk.kashubian.crud.model.value.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.crud.validator.MeaningExists
import tk.aizydorczyk.kashubian.crud.validator.NotMeaningOfUpdatedEntry
import tk.aizydorczyk.kashubian.crud.validator.OnCreate
import tk.aizydorczyk.kashubian.crud.validator.OnUpdate
import jakarta.validation.constraints.NotNull

data class SynonymDto(
    @field:MeaningExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:NotMeaningOfUpdatedEntry(groups = [OnUpdate::class])
    val meaningId: Long = 0,
    val note: String?
)