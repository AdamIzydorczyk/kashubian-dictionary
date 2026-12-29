package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntryCreator(private val store: KashubianEntryStore) {
    fun create(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds =
        store.createEntry(draft.withNormalizedFields(), auditingInformation)
}
