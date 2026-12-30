package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.SenseAddressedExactlyOneWay
import tk.aizydorczyk.kashubian.entry.out.validators.SenseExists
import jakarta.validation.Valid
import jakarta.validation.constraints.NotNull

/**
 * A meaning is a link (P1), and this is the link as the write path states it (D8): a
 * `position` in this entry's order of meanings, and the sense it points at addressed **one of
 * two ways** — `senseId` names an existing sense to link, or the inline `sense` describes a new
 * one (on an update, at a position this entry already links, an inline sense *edits the linked
 * sense* — D7's shared edit; the `senseId` form is the fork, moving this entry's link to
 * another sense and leaving the old one to its other entries). Never both, never neither: the
 * `SenseAddressedExactlyOneWay` class constraint says so, because a payload holding both could
 * be read as “link that sense” or “write this content into another one”, and a payload holding
 * neither has no meaning to make.
 *
 * `position` is the client's and must be dense from 1 (the entry-level `PositionsDenseFromOne`
 * asks it): the schema's unique index on `(entry_id, position)` is what makes an answer's
 * “meaning 2” well-defined, and numbers a reader sees are never re-derived behind their back.
 */
@SenseAddressedExactlyOneWay(groups = [OnCreate::class, OnUpdate::class])
data class MeaningDto(
    @field:SenseExists(groups = [OnCreate::class, OnUpdate::class])
    val senseId: Long? = null,
    @field:Valid
    val sense: SenseDto? = null,
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    val position: Int? = null,
)
