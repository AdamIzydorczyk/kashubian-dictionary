package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.NotSenseOfUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.SenseExists
import jakarta.validation.constraints.NotNull

/** The antonym edge of a sense, addressed by target sense id (D8) — see `SynonymDto`. */
data class AntonymDto(
    @field:SenseExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotSenseOfUpdatedEntry(groups = [OnUpdate::class])
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    val senseId: Long = 0,
    val note: LocalizedTextDto?
)
