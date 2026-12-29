package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.impl.entry.store.SoundFile
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntrySoundFileUploader(private val mergeFunction: (SoundFile) -> SoundFile) {
    fun upload(entryId: Long,
        originalFilename: String,
        contentType: String,
        fileBytes: ByteArray,
        auditingInformation: AuditingInformation) {
        SoundFile(
                id = entryId,
                createdBy = auditingInformation.userName,
                createdAt = auditingInformation.executionTime,
                fileName = originalFilename,
                type = contentType,
                file = fileBytes,
                kashubianEntry = entryId).let {
            mergeFunction.invoke(it)
        }
    }
}