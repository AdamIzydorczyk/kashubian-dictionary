package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * A create, as the log records it: the payload the contract was given *and* the ids the write
 * produced. The ids belong in the log because the log is what recovery reads — a replay of this
 * event restores this entry under this id instead of hoping a sequence hands the same one out
 * again (D2/D5 of EVENT_LOG_PLAN.md).
 */
data class CreateEntryEvent(
    val entryDto: KashubianEntryDto,
    val entryId: Long,
    val meaningIds: List<Long>,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    override fun eventType(): String = "CREATE_ENTRY"
}
