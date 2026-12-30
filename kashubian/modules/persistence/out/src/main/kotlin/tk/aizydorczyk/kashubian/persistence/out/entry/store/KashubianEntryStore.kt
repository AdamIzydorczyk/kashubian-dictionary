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
     *  audit stamps the creation. A link that describes a sense makes that sense a row of its
     *  own here; a link that names an existing sense points at it and writes no content.
     *  Returns the generated entry, meaning and sense ids. */
    fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds

    /** The same write under ids the caller supplies instead of the sequences: recovery of a
     *  recorded create, which knows the ids that write produced (D5 of EVENT_LOG_PLAN.md).
     *  One link, one meaning id, and one sense id — the sense that link points at, whether that
     *  write made it or found it. A link naming a sense that does not exist yet in this
     *  database is a log out of order, not a create the store can make. */
    fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>, senseIds: List<Long>): EntryIds

    /** Reconciles the stored aggregate with the draft. A meaning link is paired with the stored
     *  link *at its position* — that is what the payload addresses, and what the unique index on
     *  (entry_id, position) makes well-defined — and the sense it points at is then edited,
     *  relinked, made, or removed with the link (D7). The child lists below a sense are
     *  reconciled as they always were. Returns the ids of the stored result. */
    fun updateEntry(entryId: Long, draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds

    /** Recovery of a recorded update: the same write, except that a link making a new sense takes
     *  that sense's id from the list instead of from its sequence — one id per link, in the
     *  payload's order, the sense that link points at afterwards. A replay needs this because
     *  since D8 a *later* payload can address such a sense by id (link it, make it a hypernym);
     *  a link that only moved to a sense that already exists carries that id in its payload. */
    fun updateEntry(entryId: Long, draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        senseIds: List<Long>): EntryIds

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
 * What an aggregate write produced: its id, its meaning ids, the sense ids those links point at
 * (in the same order — a write that made a sense and a write that linked one both answer with
 * the id the link now carries, which is what the editor needs to keep editing a sense it just
 * created, and what the v5 record of the write keeps so a replay restores the same senses, not
 * new ones), and the sense number the store assigned this word (HOMOGRAPH_PLAN.md D4 — the
 * number is the store's, so the record of the write reads it back from here rather than
 * deriving it twice). A REST create/update answers with the ids; the number is for the record of
 * the write, not for the client.
 */
data class EntryIds(
        val entryId: Long,
        val meaningIds: List<Long>,
        val senseIds: List<Long>,
        val homographNumber: Int
)
