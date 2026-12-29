package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntryCreator(private val store: KashubianEntryStore) {
    fun create(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds =
        store.createEntry(draft.withNormalizedFields(), auditingInformation)

    /** Recovery of a recorded create: the same aggregate, written under the ids that create
     *  produced, so restoring it does not depend on how sequences were consumed around it. */
    fun restore(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>): EntryIds =
        store.createEntry(draft.withNormalizedFields(), auditingInformation, entryId, meaningIds)
}
