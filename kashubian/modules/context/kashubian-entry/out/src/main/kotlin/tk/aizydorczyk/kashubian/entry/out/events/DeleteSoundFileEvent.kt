package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

data class DeleteSoundFileEvent(
    val entryId: Long,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val DELETE_SOUND_FILE = "DELETE_SOUND_FILE"
    }

    override fun eventType(): String = DELETE_SOUND_FILE
}
