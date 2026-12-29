package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The sound file of an entry (one per entry, replaced as a whole). Named by its use cases:
 * the upload/download/remove commands and the `FileExists` validator.
 */
interface KashubianEntrySoundFileStore {

    /** Stores (replacing any current file of the entry); the audit stamps the new row. */
    fun saveSoundFile(entryId: Long, fileName: String, type: String, file: ByteArray,
        auditingInformation: AuditingInformation)

    fun findSoundFileByEntryId(entryId: Long): SoundFileRecord

    fun removeSoundFileByEntryId(entryId: Long)

    fun existsFileByEntryId(entryId: Long): Boolean
}
