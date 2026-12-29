package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The version of the event payloads this build records (D2 of EVENT_LOG_PLAN.md). A payload is
 * a snapshot of the command shapes it was recorded from, so a log written by another version of
 * them is not readable here: the replay accepts only the version this build writes.
 *
 * Version 1 is the log as created by `V1_0_5__event.sql` — no version column, and a
 * `CREATE_ENTRY` payload without the ids the write produced. Version 2 records those ids,
 * which is what lets a replay reproduce them instead of hoping the sequences line up.
 */
const val EVENT_CONTRACT_VERSION: Int = 2

/**
 * An operation on the kashubian-entry aggregate, as the event log records it. The REST adapter
 * publishes it inside the transaction of the write, the event sink appends it.
 */
interface KashubianEntryApplicationEvent {
    val auditingInformation: AuditingInformation
    fun eventType(): String

    /** The contract version of this payload; the sink stamps it into the log. It is the
     *  version of this module's shapes, so no event class states it separately. */
    fun eventVersion(): Int = EVENT_CONTRACT_VERSION
}
