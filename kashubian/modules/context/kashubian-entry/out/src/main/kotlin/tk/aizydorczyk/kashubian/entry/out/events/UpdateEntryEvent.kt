package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.shared.AuditingInformation

data class UpdateEntryEvent(
    val entryId: Long,
    val entryDto: KashubianEntryDto,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val UPDATE_ENTRY = "UPDATE_ENTRY"
    }

    override fun eventType(): String = UPDATE_ENTRY
}