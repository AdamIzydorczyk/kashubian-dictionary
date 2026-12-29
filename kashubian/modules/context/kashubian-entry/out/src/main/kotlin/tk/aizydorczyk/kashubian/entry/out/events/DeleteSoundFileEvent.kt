package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

data class DeleteSoundFileEvent(
    val entryId: Long,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    override fun eventType(): String = "DELETE_SOUND_FILE"
}
