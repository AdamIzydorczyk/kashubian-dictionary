package tk.aizydorczyk.kashubian.persistence.out.entry.command

/**
 * A meaning is a link (P1), and this is the link as the write path states it (D8): a `position`
 * in this entry's order, and its sense addressed one of two ways — `senseId` to link a sense
 * that exists, or `sense` to write one (on a create, or at a position this entry does not link
 * yet, a new sense; at a position it does link, an edit of the linked sense, shared by every
 * entry that links it — D7). `KashubianEntryMapper.toDraft` maps the payload's two forms
 * straight through, and the payload's own `SenseAddressedExactlyOneWay` constraint is what makes
 * one of the two non-null here, so the store never has to guess which act a link asks for.
 *
 * `position` addresses the link on both sides: the store pairs a payload position with the stored
 * link at that position, which is what keeps a reader's "meaning 2" the row it was shown
 * (`meaning_entry_id_position_unique_index`), and why a payload's positions must be dense from 1
 * (`PositionDenseFromOne`). No id is claimed for the link itself: ids are the store's — from its
 * sequences, or the recorded ones a recovery hands in (`KashubianEntryStore.createEntry`).
 */
data class MeaningDraft(
        val position: Int,
        val senseId: Long?,
        val sense: SenseDraft?
)
