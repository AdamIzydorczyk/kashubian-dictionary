package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntryUpdater(private val store: KashubianEntryStore) {
    fun update(entryId: Long, updatedDraft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds =
        store.updateEntry(entryId, updatedDraft.withNormalizedFields(), auditingInformation)
}
