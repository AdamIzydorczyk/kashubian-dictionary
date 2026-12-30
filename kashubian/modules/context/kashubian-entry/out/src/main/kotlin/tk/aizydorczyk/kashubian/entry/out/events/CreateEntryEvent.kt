package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * A create, as the log records it: the payload the contract was given *and* the ids the write
 * produced. The ids belong in the log because the log is what recovery reads — a replay of this
 * event restores this entry under this id instead of hoping a sequence hands the same one out
 * again (D2/D5 of EVENT_LOG_PLAN.md). The sense number joins them at version 4 (D5 of
 * HOMOGRAPH_PLAN.md): it was the store's to assign, so it is the log's to keep — re-deriving
 * it at replay would put the P1-renumbered groups back in the wrong order.
 *
 * `senseIds` joins them at version 5 (D8): one per link, in the payload's order, the sense that
 * link points at after the write — whether the write made it or found it already. A create that
 * links a sense three entries share, restored with a freshly made sense, would quietly stop being
 * the same dictionary: the definition would split in two, which is the fact P2 spent a migration
 * putting back together.
 */
data class CreateEntryEvent(
    val entryDto: KashubianEntryDto,
    val entryId: Long,
    val meaningIds: List<Long>,
    val senseIds: List<Long>,
    val homographNumber: Int,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val CREATE_ENTRY = "CREATE_ENTRY"
    }

    override fun eventType(): String = CREATE_ENTRY
}
