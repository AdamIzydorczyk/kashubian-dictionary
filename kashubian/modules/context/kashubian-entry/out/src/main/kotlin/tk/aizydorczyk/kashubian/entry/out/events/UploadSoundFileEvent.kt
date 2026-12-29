package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * A sound-file upload, as the log records it: the file itself, base64-encoded, inside the
 * payload. That is an accepted trade-off (R10 of EVENT_LOG_PLAN.md): the upload contract caps
 * a file at 512 KB (`spring.servlet.multipart.max-file-size`), the log stores it as jsonb and
 * a replay restores the bytes exactly, and at that size the log staying one self-contained
 * table is worth more than a second place the files could live.
 */
data class UploadSoundFileEvent(
    val entryId: Long,
    val originalFilename: String,
    val contentType: String,
    val encodedFile: String,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val UPLOAD_SOUND_FILE = "UPLOAD_SOUND_FILE"
    }

    override fun eventType(): String = UPLOAD_SOUND_FILE
}
