package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntryUpdater(private val store: KashubianEntryStore) {
    fun update(entryId: Long, updatedDraft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds =
        store.updateEntry(entryId, updatedDraft.withNormalizedFields(), auditingInformation)

    /** Recovery of a recorded update: the same edit, but a sense that this update made keeps the
     *  id that write gave it. Since D8 that matters in a way it did not before: a later payload
     *  addresses senses by id — another entry linking this one, another making it its hypernym —
     *  and a replay handing back other ids would link those payloads to the wrong senses. */
    fun restore(entryId: Long, updatedDraft: KashubianEntryDraft,
        auditingInformation: AuditingInformation, senseIds: List<Long>): EntryIds =
        store.updateEntry(entryId, updatedDraft.withNormalizedFields(), auditingInformation,
                senseIds)
}
