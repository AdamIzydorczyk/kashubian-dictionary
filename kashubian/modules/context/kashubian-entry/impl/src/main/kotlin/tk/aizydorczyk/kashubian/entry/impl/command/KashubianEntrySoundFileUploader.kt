package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntrySoundFileUploader(private val store: KashubianEntryStore) {
    fun upload(entryId: Long, originalFilename: String, contentType: String, fileBytes: ByteArray,
        auditingInformation: AuditingInformation) =
        store.saveSoundFile(entryId, originalFilename, contentType, fileBytes, auditingInformation)
}
