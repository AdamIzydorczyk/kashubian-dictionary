package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.MeaningExists
import tk.aizydorczyk.kashubian.entry.out.validators.NotMeaningOfUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import jakarta.validation.constraints.NotNull

data class SynonymDto(
    @field:MeaningExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:NotMeaningOfUpdatedEntry(groups = [OnUpdate::class])
    val meaningId: Long = 0,
    val note: LocalizedTextDto?
)