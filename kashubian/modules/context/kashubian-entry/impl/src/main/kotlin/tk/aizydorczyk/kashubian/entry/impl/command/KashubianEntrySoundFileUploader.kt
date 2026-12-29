package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntrySoundFileUploader(private val store: KashubianEntrySoundFileStore) {
    fun upload(entryId: Long, originalFilename: String, contentType: String, fileBytes: ByteArray,
        auditingInformation: AuditingInformation) =
        store.saveSoundFile(entryId, originalFilename, contentType, fileBytes, auditingInformation)
}
