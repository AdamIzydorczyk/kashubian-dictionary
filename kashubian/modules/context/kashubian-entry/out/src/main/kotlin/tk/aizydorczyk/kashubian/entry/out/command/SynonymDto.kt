package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.NotSenseOfUpdatedEntry
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.SenseExists
import jakarta.validation.constraints.NotNull

/**
 * A synonym edge between senses (D8): `senseId` addresses the target sense, the note says why.
 * The edge belongs to the sense this `SenseDto` describes, so two entries sharing a sense share
 * its edges too — the shape P1's measurement said the corpus already had.
 */
data class SynonymDto(
    @field:SenseExists(groups = [OnCreate::class, OnUpdate::class])
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:NotSenseOfUpdatedEntry(groups = [OnUpdate::class])
    val senseId: Long = 0,
    val note: LocalizedTextDto?
)
