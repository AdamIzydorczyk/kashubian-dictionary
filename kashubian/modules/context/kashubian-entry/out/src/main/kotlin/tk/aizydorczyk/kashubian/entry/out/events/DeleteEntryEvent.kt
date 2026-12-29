package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

data class DeleteEntryEvent(
    val entryId: Long,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val DELETE_ENTRY = "DELETE_ENTRY"
    }

    override fun eventType(): String = DELETE_ENTRY
}