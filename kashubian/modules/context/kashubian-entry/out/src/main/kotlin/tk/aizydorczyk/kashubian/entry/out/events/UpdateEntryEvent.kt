package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * An update, as the log records it. The payload is the payload the contract was given: links with
 * their positions and their senses (an existing sense's id, or the content of one to write), so a
 * replay re-runs the same edit — including D7's two different ones, the shared edit and the fork,
 * which the payload distinguishes exactly as the contract does.
 *
 * `senseIds` (version 5, D8) records what the write left the entry's links pointing at, one per
 * link in the payload's order. It is not a no-op copy of the payload: a sense an update *made* is
 * named here, and since D8 a later payload can address that sense by id — a second entry linking
 * it, another entry making it its hypernym. Those ids are what let the replay hand them back to
 * the store (`KashubianEntryStore.updateEntry`'s recovery form); a link that only moved to a
 * sense that already existed names it in the payload as well, and the two agree.
 */
data class UpdateEntryEvent(
    val entryId: Long,
    val entryDto: KashubianEntryDto,
    val senseIds: List<Long>,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val UPDATE_ENTRY = "UPDATE_ENTRY"
    }

    override fun eventType(): String = UPDATE_ENTRY
}