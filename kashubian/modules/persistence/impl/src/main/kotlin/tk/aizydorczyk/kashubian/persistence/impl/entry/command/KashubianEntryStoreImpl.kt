package tk.aizydorczyk.kashubian.persistence.impl.entry.command

import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.Table
import org.jooq.impl.DSL
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.impl.entry.childIds
import tk.aizydorczyk.kashubian.persistence.impl.entry.moveSequencePastStoredIds
import tk.aizydorczyk.kashubian.persistence.impl.entry.lemmaRow
import tk.aizydorczyk.kashubian.persistence.impl.entry.nextIdField
import tk.aizydorczyk.kashubian.persistence.impl.entry.wordFormRows
import tk.aizydorczyk.kashubian.persistence.out.entry.command.AntonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.ExampleDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.IdiomDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.MeaningDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.OtherDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.ProverbDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.QuoteDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SenseDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SynonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.TranslationRowDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.store.EntryIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.ANTONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.EXAMPLE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.IDIOM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.KASHUBIAN_ENTRY_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.LOCALIZED_TEXT_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.MEANING_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.OTHER_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.PROVERB_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.QUOTE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.SENSE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.SYNONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.TRANSLATION_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.LOCALIZED_TEXT
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.OTHER
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SENSE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SYNONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.TRANSLATION
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.WORD_FORM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.records.KashubianEntryRecord
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The write model, in the project's own query language: jOOQ over the generated
 * `entitysearch` schema (the same vocabulary the GraphQL read model uses). Child lists are
 * reconciled by position, as the aggregate has always meant it: paired rows are updated
 * under their old ids, surplus draft rows are inserted, surplus stored rows are deleted
 * (the schema's `on delete cascade` foreign keys clean up below a removed meaning/entry).
 * Ids come from the schema's sequences by name.
 *
 * Since `V1_0_18__sense.sql` a meaning is two rows: the `sense` (the meaning itself — its
 * definition, origin, hypernym, and everything that hangs off it) and the `meaning` link
 * ("this entry has this sense, at this position"). Since D8 the draft says the same thing, and
 * this store writes each half from the half that owns it:
 *
 *  * a link naming a sense (`MeaningDraft.senseId`) moves that link's `sense_id` and writes no
 *    content — D7's fork, and the shape of every assignment this project makes (a synonym
 *    target, a hypernym, an "other" entry: an id, because the thing already exists);
 *  * a link describing a sense (`MeaningDraft.sense`) writes that content — into a new sense row
 *    where the link has none yet, and into the sense the link *already points at* where it does.
 *    That second reading is D7's shared edit: the definition changes for every entry that links
 *    the sense, because it is one row, and this store does not silently copy-on-write;
 *  * the two ids come from their own sequences now. They used to be one id serving both rows,
 *    which is what let recorded ids keep addressing a meaning through P1; a sense that two entries
 *    link makes that pairing false, so nothing here relies on it — a sense is reached through its
 *    link, which is the only truth once a sense is shared.
 *
 * A link is addressed by its `position`, on both sides: the payload's positions pair with the
 * stored links at those positions (`meaning_entry_id_position_unique_index` is what makes that
 * address well-defined, and `PositionDenseFromOne` is what makes a payload's set of them
 * complete), so a write never has to move a position a reader was shown, and a link the payload
 * leaves out is removed — first, before anything else of the write is done, so that a payload
 * moving a link onto a sense the entry made at another position never passes through a state where
 * one entry links one sense twice (the index refuses that, and it is a state of the write, not of
 * the result). A sense loses its row when its last link goes, which is the deferred
 * `meaning_after_delete_unlink_sense` trigger's rule, asked of the state at commit — not a decision
 * made here, and not one this transaction's order can affect.
 *
 * A meaning link left without a sense to show needs nothing here: the deferred
 * `meaning_after_delete_unlink_sense` trigger removes the sense when its last link goes, and
 * the schema cascades and deletes everything below the sense (D7's "may be deleted with the
 * link" rule, stated where it must be).
 *
 * A note or a definition is not a column: it is one `localized_text` row per language, owned by
 * (owner table, owner id, field). [writeLocalizedText] is the only way those rows are written —
 * replace the field's rows for the row you just wrote, the same way [writeTranslations] replaces
 * a sense's translation. Removing an owner row needs nothing here: the
 * `<table>_delete_localized_text_trigger` triggers of `V1_0_8__localized_text.sql` (and its
 * `sense` successor trigger, added by `V1_0_18`) remove its text, including below a cascade.
 *
 * A paradigm is not a jsonb column either: it is one `word_form` row per slot, the headword
 * included as the `word` slot of it (D6) — its `word`/`normalized_word` columns stay the source.
 * [writeWordForms] is the only way those rows are written, and it replaces them whole — unlike the
 * child lists, a form is addressed by its slot, so there is nothing to pair by position. Removing
 * an entry needs nothing here: `fk_word_form_kashubian_entry` of `V1_0_9__word_form.sql` cascades.
 *
 * And a spelled-alike word is not a suffixed string either: the sense number of a new article is
 * taken here, beside the ids, and kept across updates while its word is (D4 of HOMOGRAPH_PLAN.md);
 * the unique index on `(lower(word), homograph_number)` — the case-folded word, D10 — is the guard
 * a race falls into.
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryStoreImpl(private val dsl: DSLContext) : KashubianEntryStore {

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds =
            insertAggregate(draft, auditingInformation,
                    nextIdField(KASHUBIAN_ENTRY_ID_SEQUENCE),
                    { nextIdField(MEANING_ID_SEQUENCE) },
                    { nextIdField(SENSE_ID_SEQUENCE) })

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>, senseIds: List<Long>): EntryIds {
        require(meaningIds.size == draft.meanings.size && senseIds.size == draft.meanings.size) {
            "restoring entry $entryId needs one id per link: ${draft.meanings.size} links, got " +
                    "${meaningIds.size} meaning ids and ${senseIds.size} sense ids"
        }
        return insertAggregate(draft, auditingInformation, DSL.inline(entryId),
                { index -> DSL.inline(meaningIds[index]) },
                { index -> DSL.inline(senseIds[index]) })
    }

    /** One aggregate, one shape of ids: where they come from (the sequences, or a recovery that
     *  knows them) is the only difference between the two creates. */
    private fun insertAggregate(draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation, entryId: Field<Long>,
        meaningIdAt: (Int) -> Field<Long>, senseIdAt: (Int) -> Field<Long>): EntryIds {
        // the sense number is taken here, beside the ids (HOMOGRAPH_PLAN.md D4): it is a fact
        // about the rows that exist, not a transformation of text. A draft that names none —
        // every REST create — gets the next free one for its word, the word folded by case (D10);
        // a recovery hands the recorded number in, because re-deriving would restore the
        // renumbered groups in the wrong order (D5). A race — two concurrent creates of one
        // word — is caught by the unique index on (lower(word), homograph_number), which is the
        // honest guard; the REST path is single-writer.
        val homographNumber = draft.homographNumber ?: nextFreeHomographNumber(draft.word, null)
        val createdEntryId = dsl.insertInto(KASHUBIAN_ENTRY)
                .set(KASHUBIAN_ENTRY.ID, entryId)
                .set(KASHUBIAN_ENTRY.CREATED_AT, auditingInformation.executionTime)
                .set(KASHUBIAN_ENTRY.CREATED_BY, auditingInformation.userName)
                .setEntryFields(draft, homographNumber)
                .returning(KASHUBIAN_ENTRY.ID)
                .fetchOne()!!.getId()
                .also { writeWordForms(it, draft) }
                .also { writeLocalizedText(LocalizedTextOwner.KASHUBIAN_ENTRY, it, LocalizedTextField.NOTE, draft.note) }

        draft.others.forEach { insertOther(createdEntryId, it) }

        val writtenLinks = draft.meanings.mapIndexed { index, link ->
            // the sense first, always: its definition rows belong to it and the deferred
            // `validate_sense_definition_exists` asks about them at commit, and the link's foreign
            // key wants the sense to exist before it points at it
            val senseId = writeSense(link, senseIdAt(index))
            insertLink(createdEntryId, link.position, meaningIdAt(index), senseId) to senseId
        }
        return EntryIds(createdEntryId, writtenLinks.map { it.first },
                writtenLinks.map { it.second }, homographNumber)
    }

    override fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds =
            updateEntry(entryId, draft, auditingInformation) { nextIdField(SENSE_ID_SEQUENCE) }

    override fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation, senseIds: List<Long>): EntryIds {
        require(senseIds.size == draft.meanings.size) {
            "restoring the update of entry $entryId needs one sense id per link: " +
                    "${draft.meanings.size} links, got ${senseIds.size} ids"
        }
        return updateEntry(entryId, draft, auditingInformation) { index -> DSL.inline(senseIds[index]) }
    }

    /** One update, one shape of ids: where the id of a sense being made comes from (the sequence,
     *  or a recovery that knows it) is the only difference. */
    private fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation, senseIdAt: (Int) -> Field<Long>): EntryIds {
        // an entry's sense number is stable while its word is: it is the label the reader of that
        // article sees, and only a rename moves it — into the next free number of the word it
        // moved to (D6: nothing links by the number, so that is safe, and it is why D4 is safe)
        val homographNumber = storedHomographNumberIfWordUnchanged(entryId, draft.word)
                ?: draft.homographNumber
                ?: nextFreeHomographNumber(draft.word, entryId)
        dsl.update(KASHUBIAN_ENTRY)
                .set(KASHUBIAN_ENTRY.MODIFIED_AT, auditingInformation.executionTime)
                .set(KASHUBIAN_ENTRY.MODIFIED_BY, auditingInformation.userName)
                .setEntryFields(draft, homographNumber)
                .where(KASHUBIAN_ENTRY.ID.eq(entryId))
                .execute()
        writeLocalizedText(LocalizedTextOwner.KASHUBIAN_ENTRY, entryId, LocalizedTextField.NOTE, draft.note)
        writeWordForms(entryId, draft)

        reconcile(draft.others,
                oldIds = { dsl.childIds(OTHER, OTHER.ID, OTHER.KASHUBIAN_ENTRY_ID, entryId) },
                insert = { insertOther(entryId, it) },
                update = { id, d -> updateOther(id, d) },
                delete = { ids -> dsl.deleteFrom(OTHER).where(OTHER.ID.`in`(ids)).execute() })

        val storedLinks = storedMeaningLinks(entryId)

        // a payload's position pairs with the stored link *at that position*: that is the address
        // the client was given and the one the unique index on (entry_id, position) makes
        // unambiguous, so a write never moves a position a reader counted. A position with no
        // stored link makes one; a stored link the payload leaves out is removed.
        //
        // Dropped links go *first*, before anything is written. That order is what lets an entry
        // re-author the sense at a position it holds: the save that moves a link onto a sense the
        // entry made at another position would otherwise pass through a state where one entry
        // links one sense twice, which `meaning_entry_id_sense_id_unique_index` refuses. Nothing
        // else depends on the order: a sense left without its last link is removed by the
        // `meaning_after_delete_unlink_sense` trigger at commit, when the final state is the one
        // that is asked about, not by any step of this transaction (and the same is true of
        // `validate_sense_definition_exists`).
        val askedPositions = draft.meanings.map { it.position }.toSet()
        val droppedLinkIds = storedLinks.filter { it.position !in askedPositions }.map { it.meaningId }
        if (droppedLinkIds.isNotEmpty()) {
            dsl.deleteFrom(MEANING).where(MEANING.ID.`in`(droppedLinkIds)).execute()
            // the schema cascades to the link's own rows, and the trigger unlinks a sense left
            // with no link at commit, taking the sense's texts with it
        }

        val storedByPosition = storedLinks.filter { it.position in askedPositions }.associateBy { it.position }
        val writtenLinks = draft.meanings.mapIndexed { index, link ->
            val stored = storedByPosition[link.position]
            if (stored == null) {
                val senseId = writeSense(link, senseIdAt(index))
                insertLink(entryId, link.position, nextIdField(MEANING_ID_SEQUENCE), senseId) to senseId
            } else {
                writeLinkedSense(stored, link)
            }
        }
        return EntryIds(entryId, writtenLinks.map { it.first },
                writtenLinks.map { it.second }, homographNumber)
    }

    override fun deleteEntryById(entryId: Long) {
        dsl.deleteFrom(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)).execute()
        // the schema's `on delete cascade` removes the meanings, others, sound file below it, and
        // every table's own trigger removes the localized text of the rows it owns
    }

    override fun countAllEntries(): Long = dsl.fetchCount(KASHUBIAN_ENTRY).toLong()

    override fun moveIdSequencesPastStoredIds() {
        // every id this store takes from a sequence: a recovery wrote those ids as data, so the
        // sequences have to be told where the data ends before anything writes again. The sound
        // file's id is its entry's, so its sequence is not in use here. A sense and the link to
        // it take their ids from their own sequences (D8 ends the one-id pairing), so both of
        // those sequences are moved past the data. The translation's ids are its own rows' now
        // (`V1_0_20__translation_rows.sql` gave a sense one row per target word), so its
        // sequence belongs in this list too.
        dsl.moveSequencePastStoredIds(KASHUBIAN_ENTRY_ID_SEQUENCE, KASHUBIAN_ENTRY, KASHUBIAN_ENTRY.ID)
        dsl.moveSequencePastStoredIds(MEANING_ID_SEQUENCE, MEANING, MEANING.ID)
        dsl.moveSequencePastStoredIds(SENSE_ID_SEQUENCE, SENSE, SENSE.ID)
        dsl.moveSequencePastStoredIds(TRANSLATION_ID_SEQUENCE, TRANSLATION, TRANSLATION.ID)
        dsl.moveSequencePastStoredIds(OTHER_ID_SEQUENCE, OTHER, OTHER.ID)
        dsl.moveSequencePastStoredIds(IDIOM_ID_SEQUENCE, IDIOM, IDIOM.ID)
        dsl.moveSequencePastStoredIds(PROVERB_ID_SEQUENCE, PROVERB, PROVERB.ID)
        dsl.moveSequencePastStoredIds(QUOTE_ID_SEQUENCE, QUOTE, QUOTE.ID)
        dsl.moveSequencePastStoredIds(EXAMPLE_ID_SEQUENCE, EXAMPLE, EXAMPLE.ID)
        dsl.moveSequencePastStoredIds(SYNONYM_ID_SEQUENCE, SYNONYM, SYNONYM.ID)
        dsl.moveSequencePastStoredIds(ANTONYM_ID_SEQUENCE, ANTONYM, ANTONYM.ID)
        dsl.moveSequencePastStoredIds(LOCALIZED_TEXT_ID_SEQUENCE, LOCALIZED_TEXT, LOCALIZED_TEXT.ID)
    }

    /**
     * The links this entry has, with the sense each points at and the position each was given:
     * all a payload's meanings are matched against.
     */
    private fun storedMeaningLinks(entryId: Long): List<StoredLink> =
            dsl.select(MEANING.ID, MEANING.SENSE_ID, MEANING.POSITION)
                    .from(MEANING)
                    .where(MEANING.ENTRY_ID.eq(entryId))
                    .orderBy(MEANING.POSITION)
                    .fetch { row -> StoredLink(row.value1(), row.value2(), row.value3().toInt()) }

    /**
     * The sense a link asks for, for a link the entry does not have yet: a link describing a
     * sense makes one under the id handed here; a link naming a sense returns that id and writes
     * no content. A link doing neither is a payload the contract's own
     * `SenseAddressedExactlyOneWay` refuses — named here too because a silent id of `0` would
     * link the entry to whatever row happens to own that id.
     */
    private fun writeSense(link: MeaningDraft, newSenseId: Field<Long>): Long {
        val content = link.sense
                ?: return link.senseId ?: error("the meaning at position ${link.position} neither " +
                        "names a sense nor describes one")
        return insertSense(newSenseId).also { writeSenseContent(it, content) }
    }

    /**
     * A position this entry already links, written against the link stored there — the two acts D7
     * distinguishes, told apart by which half of the payload is filled:
     *
     *  * naming a sense moves this entry's link to it and leaves the sense it was pointing at to
     *    the entries that still point at it (the fork); naming the one it already links writes
     *    nothing, which is what a save that changed nothing means;
     *  * describing a sense writes that content into the sense this link points at, for every
     *    entry that points at it — it is one row, and this store does not quietly copy-on-write.
     *    An editor wanting a sense of their own forks first.
     *
     * The sense is reached through the stored link, never through an id the two rows once shared:
     * that equality stops holding the moment a sense is shared (D1).
     */
    private fun writeLinkedSense(stored: StoredLink, link: MeaningDraft): Pair<Long, Long> {
        val content = link.sense
                ?: return stored.meaningId to movedLink(stored, link.senseId ?: stored.senseId)
        writeSenseContent(stored.senseId, content)
        return stored.meaningId to stored.senseId
    }

    /** D7's fork: this entry's link points at another sense now; the one it left keeps its other
     *  links. Naming the sense already linked is the no-op a save with no change means. */
    private fun movedLink(stored: StoredLink, senseId: Long): Long {
        if (senseId != stored.senseId) {
            dsl.update(MEANING)
                    .set(MEANING.SENSE_ID, senseId)
                    .where(MEANING.ID.eq(stored.meaningId))
                    .execute()
        }
        return senseId
    }

    /** The row of a sense that is being made: its id and nothing else. Its text, its translations
     *  and everything below them belong to [writeSenseContent], which is the same path an update
     *  takes — the two differ in where the id comes from, not in what is written. (The definition
     *  is not missing here: the schema asks for it at commit, deferred, and that path writes it.) */
    private fun insertSense(id: Field<Long>): Long =
            dsl.insertInto(SENSE)
                    .set(SENSE.ID, id)
                    .returning(SENSE.ID)
                    .fetchOne()!!.getId()

    /**
     * What a described sense holds, written under a sense that exists: its columns, its
     * definition, its translation rows, and the examples, idioms, quotes, proverbs and synonym
     * and antonym edges below it. Child lists are reconciled against what is stored under this
     * sense — which for a sense just made is nothing, so every draft row inserts: creating and
     * editing a sense are one path, as they should be now the sense, not the link, owns them.
     *
     * Replacing the definition and the translations whole is the point: a language an editor
     * cleared loses its rows, and an empty translation list means the sense translates nothing —
     * which is why "do not touch this sense" is a link naming one, not a description with empty
     * fields.
     */
    private fun writeSenseContent(senseId: Long, content: SenseDraft) {
        dsl.update(SENSE)
                .set(SENSE.ORIGIN, content.origin)
                .set(SENSE.HYPERONYM_ID, content.hyperonym)
                .where(SENSE.ID.eq(senseId))
                .execute()
        writeLocalizedText(LocalizedTextOwner.SENSE, senseId,
                LocalizedTextField.DEFINITION, content.definition)
        writeTranslations(senseId, content.translations)
        reconcile(content.quotes,
                oldIds = { dsl.childIds(QUOTE, QUOTE.ID, QUOTE.SENSE_ID, senseId) },
                insert = { insertQuote(senseId, it) },
                update = { id, d -> updateQuote(id, d) },
                delete = { ids -> dsl.deleteFrom(QUOTE).where(QUOTE.ID.`in`(ids)).execute() })
        reconcile(content.antonyms,
                oldIds = { dsl.childIds(ANTONYM, ANTONYM.ID, ANTONYM.SENSE_ID, senseId) },
                insert = { insertAntonym(senseId, it) },
                update = { id, d -> updateAntonym(id, d) },
                delete = { ids -> dsl.deleteFrom(ANTONYM).where(ANTONYM.ID.`in`(ids)).execute() })
        reconcile(content.synonyms,
                oldIds = { dsl.childIds(SYNONYM, SYNONYM.ID, SYNONYM.SENSE_ID, senseId) },
                insert = { insertSynonym(senseId, it) },
                update = { id, d -> updateSynonym(id, d) },
                delete = { ids -> dsl.deleteFrom(SYNONYM).where(SYNONYM.ID.`in`(ids)).execute() })
        reconcile(content.examples,
                oldIds = { dsl.childIds(EXAMPLE, EXAMPLE.ID, EXAMPLE.SENSE_ID, senseId) },
                insert = { insertExample(senseId, it) },
                update = { id, d -> updateExample(id, d) },
                delete = { ids -> dsl.deleteFrom(EXAMPLE).where(EXAMPLE.ID.`in`(ids)).execute() })
        reconcile(content.proverbs,
                oldIds = { dsl.childIds(PROVERB, PROVERB.ID, PROVERB.SENSE_ID, senseId) },
                insert = { insertProverb(senseId, it) },
                update = { id, d -> updateProverb(id, d) },
                delete = { ids -> dsl.deleteFrom(PROVERB).where(PROVERB.ID.`in`(ids)).execute() })
        reconcile(content.idioms,
                oldIds = { dsl.childIds(IDIOM, IDIOM.ID, IDIOM.SENSE_ID, senseId) },
                insert = { insertIdiom(senseId, it) },
                update = { id, d -> updateIdiom(id, d) },
                delete = { ids -> dsl.deleteFrom(IDIOM).where(IDIOM.ID.`in`(ids)).execute() })
    }

    /** The link row: this entry has this sense, at the position the payload gave it (the unique
     *  index on (entry_id, position) is what makes that address mean one thing, and
     *  `PositionDenseFromOne` is what makes a payload's positions a complete order). */
    private fun insertLink(entryId: Long, position: Int, id: Field<Long>, senseId: Long): Long =
            dsl.insertInto(MEANING)
                    .set(MEANING.ID, id)
                    .set(MEANING.ENTRY_ID, entryId)
                    .set(MEANING.SENSE_ID, senseId)
                    .set(MEANING.POSITION, position.toShort())
                    .returning(MEANING.ID)
                    .fetchOne()!!.getId()

    private fun org.jooq.InsertSetMoreStep<KashubianEntryRecord>.setEntryFields(
        draft: KashubianEntryDraft, homographNumber: Int) = set(
            KASHUBIAN_ENTRY.WORD, draft.word)
            .set(KASHUBIAN_ENTRY.NORMALIZED_WORD, draft.normalizedWord)
            .set(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER, homographNumber.toShort())
            .set(KASHUBIAN_ENTRY.PRIORITY, draft.priority)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH, draft.partOfSpeech?.name)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH_SUB_TYPE, draft.partOfSpeechSubType?.name)
            .set(KASHUBIAN_ENTRY.BASE_ID, draft.base)

    private fun org.jooq.UpdateSetMoreStep<KashubianEntryRecord>.setEntryFields(
        draft: KashubianEntryDraft, homographNumber: Int) = set(
            KASHUBIAN_ENTRY.WORD, draft.word)
            .set(KASHUBIAN_ENTRY.NORMALIZED_WORD, draft.normalizedWord)
            .set(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER, homographNumber.toShort())
            .set(KASHUBIAN_ENTRY.PRIORITY, draft.priority)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH, draft.partOfSpeech?.name)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH_SUB_TYPE, draft.partOfSpeechSubType?.name)
            .set(KASHUBIAN_ENTRY.BASE_ID, draft.base)

    /**
     * The number this entry keeps: its stored one, as long as the draft carries the same word
     * it was stored under (an entry's sense number is stable while its word is). The word is
     * that string ignoring case (D10): editing `A` to `a` edits the spelling of one word, it
     * does not move the article to another group. `null` says this is a rename — or a first
     * write — and the caller takes the next free number instead.
     */
    private fun storedHomographNumberIfWordUnchanged(entryId: Long, word: String?): Int? =
            dsl.select(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER)
                    .from(KASHUBIAN_ENTRY)
                    .where(KASHUBIAN_ENTRY.ID.eq(entryId))
                    .and(KASHUBIAN_ENTRY.WORD.lower().isNotDistinctFrom(word?.lowercase()))
                    .fetchOne(0, Int::class.java)

    /** One past the highest number this word already has — the word compared ignoring case
     *  (D10 of HOMOGRAPH_PLAN.md, the owner ruling of 2027-01-02): the sense number a reader is
     *  shown is a fact about the word they searched, and `a` the conjunction and `A` the note are
     *  one such word. Never the normalized form: that erases diacritics and folds distinct words
     *  (`czë`/`cze`) together. `exclude` is the entry being renamed — its own number is not the
     *  next free one for the word it is already in. */
    private fun nextFreeHomographNumber(word: String?, exclude: Long?): Int {
        word ?: return 1
        val wordCondition = exclude?.let {
            KASHUBIAN_ENTRY.WORD.lower().eq(word.lowercase()).and(KASHUBIAN_ENTRY.ID.ne(it))
        } ?: KASHUBIAN_ENTRY.WORD.lower().eq(word.lowercase())
        val highest = dsl.select(DSL.max(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER))
                .from(KASHUBIAN_ENTRY)
                .where(wordCondition)
                .fetchOne(0, Int::class.java)
        return (highest ?: 0) + 1
    }

    /**
     * Reconciliation of one child list, the exact meaning of the original
     * `merge/persist/remove` algorithm: stored ids ascending, positionally zipped with the
     * draft; pairs update under the stored id, surplus draft rows insert, surplus stored
     * rows delete.
     *
     * Insert and update run their own statements: writing one child row now means writing its
     * localized text under the id that row just got, which a deferred `Query` could not.
     */
    private fun <D> reconcile(news: List<D>,
        oldIds: () -> List<Long>,
        insert: (d: D) -> Unit,
        update: (id: Long, d: D) -> Unit,
        delete: (List<Long>) -> Unit) {
        val old = oldIds()
        news.zip(old).forEach { (d, id) -> update(id, d) }
        if (old.size > news.size) {
            delete(old.subList(news.size, old.size))
        } else {
            news.drop(old.size).forEach { insert(it) }
        }
    }

    /**
     * The sense's translations, one row per target word in one language
     * (`V1_0_20__translation_rows.sql`): what the draft names becomes a row carrying the search
     * key the read model matches a reader's term against. A word that is blank produces no row,
     * and a sense whose list is empty has no rows at all — the same absence an empty column used
     * to read as, and what makes "this sense translates nothing" expressible.
     *
     * The rows are written in the order the draft lists them, and their ids come from
     * `translation_id_sequence` in that order, which is what the read model's `string_agg(...
     * order by id)` reads back: a reader sees the words in the order the author typed them, the
     * same order the migration kept when it split a packed cell. A word this sense already states
     * in this language is written once — the rule the migration applied to the 12 repeats it
     * found in the corpus, and `translation_sense_id_language_text_unique` is the guard.
     *
     * The ids used to be the sense's id, which is the one thing the row-per-word shape cannot
     * keep; the graph still answers `translation.id` with the sense's id, reading it through the
     * rows.
     */
    private fun writeTranslations(senseId: Long, rows: List<TranslationRowDraft>) {
        dsl.deleteFrom(TRANSLATION).where(TRANSLATION.SENSE_ID.eq(senseId)).execute()
        rows.filter { it.text.isNotBlank() }
                .distinctBy { it.language to it.text }
                .forEach { row ->
                    dsl.insertInto(TRANSLATION)
                            .set(TRANSLATION.ID, nextIdField(TRANSLATION_ID_SEQUENCE))
                            .set(TRANSLATION.SENSE_ID, senseId)
                            .set(TRANSLATION.LANGUAGE, row.language.code)
                            .set(TRANSLATION.TEXT, row.text)
                            .set(TRANSLATION.NORMALIZED_TEXT, row.normalizedText)
                            .execute()
                }
    }

    /**
     * One text field of one row, replaced whole: the languages its draft names are deleted and
     * written again, so a note or definition the editor cleared loses its rows and one they
     * extended gains only the new language. A text with no language left leaves no rows at all —
     * that absence is what reads back as “this text is not written”.
     *
     * It is always called with an id the row in question *has*: for inserts, an id their
     * `returning` just handed back.
     */
    private fun writeLocalizedText(owner: LocalizedTextOwner, ownerId: Long,
        field: LocalizedTextField, text: LocalizedText?) {
        dsl.deleteFrom(LOCALIZED_TEXT)
                .where(LOCALIZED_TEXT.OWNER_TABLE.eq(owner.table))
                .and(LOCALIZED_TEXT.OWNER_ID.eq(ownerId))
                .and(LOCALIZED_TEXT.FIELD.eq(field.column))
                .execute()
        text?.let { written ->
            DictionaryTextLanguage.entries.forEach { language ->
                written.text(language)?.let { content ->
                    dsl.insertInto(LOCALIZED_TEXT)
                            .set(LOCALIZED_TEXT.ID, nextIdField(LOCALIZED_TEXT_ID_SEQUENCE))
                            .set(LOCALIZED_TEXT.OWNER_TABLE, owner.table)
                            .set(LOCALIZED_TEXT.OWNER_ID, ownerId)
                            .set(LOCALIZED_TEXT.FIELD, field.column)
                            .set(LOCALIZED_TEXT.LANGUAGE, language.code)
                            .set(LOCALIZED_TEXT.CONTENT, content)
                            .execute()
                }
            }
        }
    }

    /**
     * The forms of one entry, replaced whole: the tree the draft carries becomes (slot, form)
     * rows, and those rows are written again under the entry's id. Nothing is reconciled by
     * position — a form is addressed by its slot, so clearing one form removes exactly its row and
     * adding one writes exactly one. A draft with no paradigm leaves no rows, which is what reads
     * back as “this entry has no forms”.
     *
     * The headword is written as a form row too (`slot = 'word'`, VARIATION_PLAN.md D6): its
     * columns stay the source and the row is what makes “find the entry a reader typed” one
     * indexed predicate instead of an OR across two tables. Writing it from the same draft is what
     * keeps the two in step — an entry whose word changed gets the row of its new word, because
     * these rows are replaced whole.
     *
     * `normalized_form` is written with the same rule the search criteria apply to the term a reader
     * typed (`shared.normalize`): these rows are what a lookup is matched against, so that rule
     * stays a single one, in Kotlin (VARIATION_PLAN.md D4).
     */
    private fun writeWordForms(entryId: Long, draft: KashubianEntryDraft) {
        dsl.deleteFrom(WORD_FORM)
                .where(WORD_FORM.KASHUBIAN_ENTRY_ID.eq(entryId))
                .execute()
        (listOfNotNull(lemmaRow(draft.word)) + wordFormRows(draft.variation)).forEach { form ->
            dsl.insertInto(WORD_FORM)
                    .set(WORD_FORM.KASHUBIAN_ENTRY_ID, entryId)
                    .set(WORD_FORM.SLOT, form.slot)
                    .set(WORD_FORM.FORM, form.form)
                    .set(WORD_FORM.NORMALIZED_FORM, form.normalizedForm)
                    .execute()
        }
    }

    private fun insertOther(entryId: Long, draft: OtherDraft): Long =
            dsl.insertInto(OTHER)
                    .set(OTHER.ID, nextIdField(OTHER_ID_SEQUENCE))
                    .set(OTHER.OTHER_ID, draft.other)
                    .set(OTHER.KASHUBIAN_ENTRY_ID, entryId)
                    .returning(OTHER.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.OTHER, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateOther(id: Long, draft: OtherDraft) {
        dsl.update(OTHER)
                .set(OTHER.OTHER_ID, draft.other)
                .where(OTHER.ID.eq(id))
                .execute()
        writeLocalizedText(LocalizedTextOwner.OTHER, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertProverb(senseId: Long, draft: ProverbDraft): Long =
            dsl.insertInto(PROVERB)
                    .set(PROVERB.ID, nextIdField(PROVERB_ID_SEQUENCE))
                    .set(PROVERB.PROVERB_, draft.proverb)
                    .set(PROVERB.SENSE_ID, senseId)
                    .returning(PROVERB.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.PROVERB, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateProverb(id: Long, draft: ProverbDraft) {
        dsl.update(PROVERB).set(PROVERB.PROVERB_, draft.proverb).where(PROVERB.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.PROVERB, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertIdiom(senseId: Long, draft: IdiomDraft): Long =
            dsl.insertInto(IDIOM)
                    .set(IDIOM.ID, nextIdField(IDIOM_ID_SEQUENCE))
                    .set(IDIOM.IDIOM_, draft.idiom)
                    .set(IDIOM.SENSE_ID, senseId)
                    .returning(IDIOM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.IDIOM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateIdiom(id: Long, draft: IdiomDraft) {
        dsl.update(IDIOM).set(IDIOM.IDIOM_, draft.idiom).where(IDIOM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.IDIOM, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertQuote(senseId: Long, draft: QuoteDraft): Long =
            dsl.insertInto(QUOTE)
                    .set(QUOTE.ID, nextIdField(QUOTE_ID_SEQUENCE))
                    .set(QUOTE.QUOTE_, draft.quote)
                    .set(QUOTE.SENSE_ID, senseId)
                    .returning(QUOTE.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.QUOTE, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateQuote(id: Long, draft: QuoteDraft) {
        dsl.update(QUOTE).set(QUOTE.QUOTE_, draft.quote).where(QUOTE.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.QUOTE, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertExample(senseId: Long, draft: ExampleDraft): Long =
            dsl.insertInto(EXAMPLE)
                    .set(EXAMPLE.ID, nextIdField(EXAMPLE_ID_SEQUENCE))
                    .set(EXAMPLE.EXAMPLE_, draft.example)
                    .set(EXAMPLE.SENSE_ID, senseId)
                    .returning(EXAMPLE.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.EXAMPLE, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateExample(id: Long, draft: ExampleDraft) {
        dsl.update(EXAMPLE).set(EXAMPLE.EXAMPLE_, draft.example).where(EXAMPLE.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.EXAMPLE, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertSynonym(senseId: Long, draft: SynonymDraft): Long =
            dsl.insertInto(SYNONYM)
                    .set(SYNONYM.ID, nextIdField(SYNONYM_ID_SEQUENCE))
                    .set(SYNONYM.SYNONYM_ID, draft.synonym)
                    .set(SYNONYM.SENSE_ID, senseId)
                    .returning(SYNONYM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.SYNONYM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateSynonym(id: Long, draft: SynonymDraft) {
        dsl.update(SYNONYM).set(SYNONYM.SYNONYM_ID, draft.synonym).where(SYNONYM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.SYNONYM, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertAntonym(senseId: Long, draft: AntonymDraft): Long =
            dsl.insertInto(ANTONYM)
                    .set(ANTONYM.ID, nextIdField(ANTONYM_ID_SEQUENCE))
                    .set(ANTONYM.ANTONYM_ID, draft.antonym)
                    .set(ANTONYM.SENSE_ID, senseId)
                    .returning(ANTONYM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.ANTONYM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateAntonym(id: Long, draft: AntonymDraft) {
        dsl.update(ANTONYM).set(ANTONYM.ANTONYM_ID, draft.antonym).where(ANTONYM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.ANTONYM, id, LocalizedTextField.NOTE, draft.note)
    }
}

/**
 * One meaning link as it is stored: its row id, the sense it points at, the position it was
 * given. Everything a payload's meaning is matched against — and notably *not* a sense id shared
 * with the link's row, the equality that stops holding the moment a sense is shared (D1).
 */
private data class StoredLink(val meaningId: Long, val senseId: Long, val position: Int)
