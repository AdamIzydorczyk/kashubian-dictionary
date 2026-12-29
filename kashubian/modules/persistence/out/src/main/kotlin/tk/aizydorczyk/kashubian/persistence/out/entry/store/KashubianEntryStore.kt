package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The write model of the kashubian-entry aggregate: the whole graph is written as one unit.
 * The aggregate above it names only this interface and the types next to it — the drafts go
 * in, the generated ids come out, everything below (the jOOQ statements, the reconciliation,
 * the schema) stays inside `persistence.impl`. The other ports beside it carry the rest of
 * the aggregate's store needs (sound file, event log, validator questions, hierarchy,
 * word-of-the-day), each named by its own use case.
 */
interface KashubianEntryStore {

    /** Persists the draft (its derived fields must already be normalized by the caller);
     *  audit stamps the creation. Returns the generated entry and meaning ids. */
    fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds

    /** The same write under ids the caller supplies instead of the sequences: recovery of a
     *  recorded create, which knows the ids that write produced (D5 of EVENT_LOG_PLAN.md).
     *  Every meaning of the draft needs its own id. Returns those same ids. */
    fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>): EntryIds

    /** Reconciles the stored aggregate with the draft (merge/update/insert/remove of the
     *  child lists); audit stamps the modification and keeps the original creation audit.
     *  Returns the entry and meaning ids of the stored result. */
    fun updateEntry(entryId: Long, draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds

    fun deleteEntryById(entryId: Long)

    /** How many aggregates exist — the question the data recreation asks about the
     *  materialized state. */
    fun countAllEntries(): Long

    /** Moves every id sequence of the aggregate past the highest id actually stored. A
     *  recovery writes under recorded ids, so the sequences it did not consume must still be
     *  told where the data ends: the next ordinary write must not collide with a restored id. */
    fun moveIdSequencesPastStoredIds()
}

/**
 * What an aggregate write produced: its id, its meaning ids, and the sense number the store
 * assigned this word (HOMOGRAPH_PLAN.md D4 — the number is the store's, so the record of the
 * write reads it back from here rather than deriving it twice). A REST create/update answers
 * with the ids; the number is for the record of the write, not for the client.
 */
data class EntryIds(val entryId: Long, val meaningIds: List<Long>, val homographNumber: Int)
