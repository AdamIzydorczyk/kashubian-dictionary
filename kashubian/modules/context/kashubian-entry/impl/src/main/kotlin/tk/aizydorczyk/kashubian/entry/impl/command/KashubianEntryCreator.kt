package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation

internal class KashubianEntryCreator(private val store: KashubianEntryStore) {
    fun create(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds =
        store.createEntry(draft.withNormalizedFields(), auditingInformation)

    /** Recovery of a recorded create: the same aggregate, written under the ids that create
     *  produced, so restoring it does not depend on how sequences were consumed around it. The
     *  draft carries the recorded sense number; a draft without one would take the next free
     *  one, which is not what recovery means (D5 of HOMOGRAPH_PLAN.md). Since v5 the record also
     *  carries the sense ids those links point at: restoring an entry with freshly made senses
     *  would hand the same definition a new identity for every restored entry that shared it. */
    fun restore(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>, senseIds: List<Long>): EntryIds =
        store.createEntry(draft.withNormalizedFields(), auditingInformation, entryId, meaningIds,
                senseIds)
}
