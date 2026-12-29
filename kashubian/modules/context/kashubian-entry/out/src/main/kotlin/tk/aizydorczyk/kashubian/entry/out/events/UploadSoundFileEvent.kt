package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

data class UploadSoundFileEvent(
    val entryId: Long,
    val originalFilename: String,
    val contentType: String,
    val encodedFile: String,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    override fun eventType(): String = "UPLOAD_SOUND_FILE"
}
