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
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SynonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.TranslationDraft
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
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.SYNONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.LOCALIZED_TEXT
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.OTHER
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SYNONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.TRANSLATION
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.WORD_FORM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.records.KashubianEntryRecord
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.records.MeaningRecord
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * The write model, in the project's own query language: jOOQ over the generated
 * `entitysearch` schema (the same vocabulary the GraphQL read model uses). Child lists are
 * reconciled by position, as the aggregate has always meant it: paired rows are updated
 * under their old ids, surplus draft rows are inserted, surplus stored rows are deleted
 * (the schema's `on delete cascade` foreign keys clean up below a removed meaning/entry).
 * Ids come from the schema's sequences by name.
 *
 * A note or a definition is not a column: it is one `localized_text` row per language, owned by
 * (owner table, owner id, field). [writeLocalizedText] is the only way those rows are written —
 * replace the field's rows for the row you just wrote, the same way [writeTranslation] replaces
 * a meaning's translation. Removing an owner row needs nothing here: the
 * `<table>_delete_localized_text_trigger` triggers of `V1_0_8__localized_text.sql` remove its
 * text, including below a cascade.
 *
 * A paradigm is not a jsonb column either: it is one `word_form` row per slot, the headword
 * included as the `word` slot of it (D6) — its `word`/`normalized_word` columns stay the source.
 * [writeWordForms] is the only way those rows are written, and it replaces them whole — unlike the
 * child lists, a form is addressed by its slot, so there is nothing to pair by position. Removing
 * an entry needs nothing here: `fk_word_form_kashubian_entry` of `V1_0_9__word_form.sql` cascades.
 *
 * And a spelled-alike word is not a suffixed string either: the sense number of a new article is
 * taken here, beside the ids, and kept across updates while its word is (D4 of HOMOGRAPH_PLAN.md);
 * the unique index on `(word, homograph_number)` is the guard a race falls into.
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryStoreImpl(private val dsl: DSLContext) : KashubianEntryStore {

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds =
            insertAggregate(draft, auditingInformation,
                    nextIdField(KASHUBIAN_ENTRY_ID_SEQUENCE)) { nextIdField(MEANING_ID_SEQUENCE) }

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation,
        entryId: Long, meaningIds: List<Long>): EntryIds {
        require(meaningIds.size == draft.meanings.size) {
            "restoring entry $entryId needs one id per meaning: ${draft.meanings.size} meanings, " +
                    "got ${meaningIds.size} ids"
        }
        return insertAggregate(draft, auditingInformation, DSL.inline(entryId))
                { index -> DSL.inline(meaningIds[index]) }
    }

    /** One aggregate, one shape of ids: where they come from (the sequences, or a recovery that
     *  knows them) is the only difference between the two creates. */
    private fun insertAggregate(draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation, entryId: Field<Long>,
        meaningIdAt: (Int) -> Field<Long>): EntryIds {
        // the sense number is taken here, beside the ids (HOMOGRAPH_PLAN.md D4): it is a fact
        // about the rows that exist, not a transformation of text. A draft that names none —
        // every REST create — gets the next free one for its word; a recovery hands the recorded
        // number in, because re-deriving would restore the renumbered groups in the wrong order
        // (D5). A race — two concurrent creates of one word — is caught by the unique index on
        // (word, homograph_number), which is the honest guard; the REST path is single-writer.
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

        val createdMeaningIds = draft.meanings.mapIndexed { index, meaningDraft ->
            insertMeaning(createdEntryId, meaningDraft, meaningIdAt(index))
                    .also { insertChildren(it, meaningDraft) }
        }
        return EntryIds(createdEntryId, createdMeaningIds, homographNumber)
    }

    override fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds {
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

        val storedMeaningIds = dsl.childIds(MEANING, MEANING.ID, MEANING.KASHUBIAN_ENTRY_ID, entryId)
        val newMeanings = draft.meanings
        val resultIds = ArrayList<Long>()

        // same positional pairing as the original reconciliation: min(size) pairs update,
        // the surplus of one side is deleted or inserted
        newMeanings.zip(storedMeaningIds).forEach { (meaningDraft, meaningId) ->
            updateMeaning(meaningId, entryId, meaningDraft)
            reconcileMeaningContents(meaningId, meaningDraft)
            resultIds += meaningId
        }
        if (storedMeaningIds.size > newMeanings.size) {
            dsl.deleteFrom(MEANING)
                    .where(MEANING.ID.`in`(storedMeaningIds.subList(newMeanings.size, storedMeaningIds.size)))
                    .execute() // the schema cascades to the meaning's child rows, and their text
        } else {
            newMeanings.drop(storedMeaningIds.size).forEach { meaningDraft ->
                resultIds += insertMeaning(entryId, meaningDraft, nextIdField(MEANING_ID_SEQUENCE))
                        .also { insertChildren(it, meaningDraft) }
            }
        }
        return EntryIds(entryId, resultIds, homographNumber)
    }

    override fun deleteEntryById(entryId: Long) {
        dsl.deleteFrom(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)).execute()
        // the schema's `on delete cascade` removes the meanings, others, sound file below it, and
        // every table's own trigger removes the localized text of the rows it owns
    }

    override fun countAllEntries(): Long = dsl.fetchCount(KASHUBIAN_ENTRY).toLong()

    override fun moveIdSequencesPastStoredIds() {
        // every id this store takes from a sequence: a recovery wrote those ids as data, so the
        // sequences have to be told where the data ends before anything writes again. The
        // translation's id *is* its meaning's, and the sound file's its entry's, so their
        // sequences are not in use here.
        dsl.moveSequencePastStoredIds(KASHUBIAN_ENTRY_ID_SEQUENCE, KASHUBIAN_ENTRY, KASHUBIAN_ENTRY.ID)
        dsl.moveSequencePastStoredIds(MEANING_ID_SEQUENCE, MEANING, MEANING.ID)
        dsl.moveSequencePastStoredIds(OTHER_ID_SEQUENCE, OTHER, OTHER.ID)
        dsl.moveSequencePastStoredIds(IDIOM_ID_SEQUENCE, IDIOM, IDIOM.ID)
        dsl.moveSequencePastStoredIds(PROVERB_ID_SEQUENCE, PROVERB, PROVERB.ID)
        dsl.moveSequencePastStoredIds(QUOTE_ID_SEQUENCE, QUOTE, QUOTE.ID)
        dsl.moveSequencePastStoredIds(EXAMPLE_ID_SEQUENCE, EXAMPLE, EXAMPLE.ID)
        dsl.moveSequencePastStoredIds(SYNONYM_ID_SEQUENCE, SYNONYM, SYNONYM.ID)
        dsl.moveSequencePastStoredIds(ANTONYM_ID_SEQUENCE, ANTONYM, ANTONYM.ID)
        dsl.moveSequencePastStoredIds(LOCALIZED_TEXT_ID_SEQUENCE, LOCALIZED_TEXT, LOCALIZED_TEXT.ID)
    }

    private fun insertMeaning(entryId: Long, draft: MeaningDraft, id: Field<Long>): Long =
            dsl.insertInto(MEANING)
                    .set(MEANING.ID, id)
                    .set(MEANING.KASHUBIAN_ENTRY_ID, entryId)
                    .setMeaningFields(draft)
                    .returning(MEANING.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.MEANING, it, LocalizedTextField.DEFINITION, draft.definition) }

    private fun updateMeaning(meaningId: Long, entryId: Long, draft: MeaningDraft) {
        dsl.update(MEANING)
                .set(MEANING.KASHUBIAN_ENTRY_ID, entryId)
                .setMeaningFields(draft)
                .where(MEANING.ID.eq(meaningId))
                .execute()
        writeLocalizedText(LocalizedTextOwner.MEANING, meaningId, LocalizedTextField.DEFINITION, draft.definition)
    }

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
     * it was stored under (an entry's sense number is stable while its word is). `null` says
     * this is a rename — or a first write — and the caller takes the next free number instead.
     */
    private fun storedHomographNumberIfWordUnchanged(entryId: Long, word: String?): Int? =
            dsl.select(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER)
                    .from(KASHUBIAN_ENTRY)
                    .where(KASHUBIAN_ENTRY.ID.eq(entryId))
                    .and(KASHUBIAN_ENTRY.WORD.isNotDistinctFrom(word))
                    .fetchOne(0, Int::class.java)

    /** One past the highest number this exact word already has (D2: the exact string, never the
     *  normalized form). `exclude` is the entry being renamed — its own number is not the next
     *  free one for the word it is already in. */
    private fun nextFreeHomographNumber(word: String?, exclude: Long?): Int {
        word ?: return 1
        val wordCondition = exclude?.let {
            KASHUBIAN_ENTRY.WORD.eq(word).and(KASHUBIAN_ENTRY.ID.ne(it))
        } ?: KASHUBIAN_ENTRY.WORD.eq(word)
        val highest = dsl.select(DSL.max(KASHUBIAN_ENTRY.HOMOGRAPH_NUMBER))
                .from(KASHUBIAN_ENTRY)
                .where(wordCondition)
                .fetchOne(0, Int::class.java)
        return (highest ?: 0) + 1
    }

    private fun org.jooq.InsertSetMoreStep<MeaningRecord>.setMeaningFields(draft: MeaningDraft) = set(
            MEANING.ORIGIN, draft.origin)
            .set(MEANING.HYPERONYM_ID, draft.hyperonym)

    private fun org.jooq.UpdateSetMoreStep<MeaningRecord>.setMeaningFields(draft: MeaningDraft) = set(
            MEANING.ORIGIN, draft.origin)
            .set(MEANING.HYPERONYM_ID, draft.hyperonym)

    private fun reconcileMeaningContents(meaningId: Long, draft: MeaningDraft) {
        reconcile(draft.quotes,
                oldIds = { dsl.childIds(QUOTE, QUOTE.ID, QUOTE.MEANING_ID, meaningId) },
                insert = { insertQuote(meaningId, it) },
                update = { id, d -> updateQuote(id, d) },
                delete = { ids -> dsl.deleteFrom(QUOTE).where(QUOTE.ID.`in`(ids)).execute() })
        reconcile(draft.antonyms,
                oldIds = { dsl.childIds(ANTONYM, ANTONYM.ID, ANTONYM.MEANING_ID, meaningId) },
                insert = { insertAntonym(meaningId, it) },
                update = { id, d -> updateAntonym(id, d) },
                delete = { ids -> dsl.deleteFrom(ANTONYM).where(ANTONYM.ID.`in`(ids)).execute() })
        reconcile(draft.synonyms,
                oldIds = { dsl.childIds(SYNONYM, SYNONYM.ID, SYNONYM.MEANING_ID, meaningId) },
                insert = { insertSynonym(meaningId, it) },
                update = { id, d -> updateSynonym(id, d) },
                delete = { ids -> dsl.deleteFrom(SYNONYM).where(SYNONYM.ID.`in`(ids)).execute() })
        reconcile(draft.examples,
                oldIds = { dsl.childIds(EXAMPLE, EXAMPLE.ID, EXAMPLE.MEANING_ID, meaningId) },
                insert = { insertExample(meaningId, it) },
                update = { id, d -> updateExample(id, d) },
                delete = { ids -> dsl.deleteFrom(EXAMPLE).where(EXAMPLE.ID.`in`(ids)).execute() })
        reconcile(draft.proverbs,
                oldIds = { dsl.childIds(PROVERB, PROVERB.ID, PROVERB.MEANING_ID, meaningId) },
                insert = { insertProverb(meaningId, it) },
                update = { id, d -> updateProverb(id, d) },
                delete = { ids -> dsl.deleteFrom(PROVERB).where(PROVERB.ID.`in`(ids)).execute() })
        reconcile(draft.idioms,
                oldIds = { dsl.childIds(IDIOM, IDIOM.ID, IDIOM.MEANING_ID, meaningId) },
                insert = { insertIdiom(meaningId, it) },
                update = { id, d -> updateIdiom(id, d) },
                delete = { ids -> dsl.deleteFrom(IDIOM).where(IDIOM.ID.`in`(ids)).execute() })
        writeTranslation(meaningId, draft.translation)
    }

    private fun insertChildren(meaningId: Long, draft: MeaningDraft) {
        draft.proverbs.forEach { insertProverb(meaningId, it) }
        draft.idioms.forEach { insertIdiom(meaningId, it) }
        draft.quotes.forEach { insertQuote(meaningId, it) }
        draft.examples.forEach { insertExample(meaningId, it) }
        draft.synonyms.forEach { insertSynonym(meaningId, it) }
        draft.antonyms.forEach { insertAntonym(meaningId, it) }
        writeTranslation(meaningId, draft.translation)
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

    /** A translation's id *is* its meaning's id (one-to-one by construction). */
    private fun writeTranslation(meaningId: Long, draft: TranslationDraft?) {
        dsl.deleteFrom(TRANSLATION).where(TRANSLATION.ID.eq(meaningId)).execute()
        draft?.let { t ->
            dsl.insertInto(TRANSLATION)
                    .set(TRANSLATION.ID, meaningId)
                    .set(TRANSLATION.MEANING_ID, meaningId)
                    .set(TRANSLATION.POLISH, t.polish)
                    .set(TRANSLATION.NORMALIZED_POLISH, t.normalizedPolish)
                    .set(TRANSLATION.ENGLISH, t.english)
                    .set(TRANSLATION.NORMALIZED_ENGLISH, t.normalizedEnglish)
                    .set(TRANSLATION.GERMAN, t.german)
                    .set(TRANSLATION.NORMALIZED_GERMAN, t.normalizedGerman)
                    .set(TRANSLATION.UKRAINIAN, t.ukrainian)
                    .set(TRANSLATION.NORMALIZED_UKRAINIAN, t.normalizedUkrainian)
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

    private fun insertProverb(meaningId: Long, draft: ProverbDraft): Long =
            dsl.insertInto(PROVERB)
                    .set(PROVERB.ID, nextIdField(PROVERB_ID_SEQUENCE))
                    .set(PROVERB.PROVERB_, draft.proverb)
                    .set(PROVERB.MEANING_ID, meaningId)
                    .returning(PROVERB.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.PROVERB, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateProverb(id: Long, draft: ProverbDraft) {
        dsl.update(PROVERB).set(PROVERB.PROVERB_, draft.proverb).where(PROVERB.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.PROVERB, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertIdiom(meaningId: Long, draft: IdiomDraft): Long =
            dsl.insertInto(IDIOM)
                    .set(IDIOM.ID, nextIdField(IDIOM_ID_SEQUENCE))
                    .set(IDIOM.IDIOM_, draft.idiom)
                    .set(IDIOM.MEANING_ID, meaningId)
                    .returning(IDIOM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.IDIOM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateIdiom(id: Long, draft: IdiomDraft) {
        dsl.update(IDIOM).set(IDIOM.IDIOM_, draft.idiom).where(IDIOM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.IDIOM, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertQuote(meaningId: Long, draft: QuoteDraft): Long =
            dsl.insertInto(QUOTE)
                    .set(QUOTE.ID, nextIdField(QUOTE_ID_SEQUENCE))
                    .set(QUOTE.QUOTE_, draft.quote)
                    .set(QUOTE.MEANING_ID, meaningId)
                    .returning(QUOTE.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.QUOTE, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateQuote(id: Long, draft: QuoteDraft) {
        dsl.update(QUOTE).set(QUOTE.QUOTE_, draft.quote).where(QUOTE.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.QUOTE, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertExample(meaningId: Long, draft: ExampleDraft): Long =
            dsl.insertInto(EXAMPLE)
                    .set(EXAMPLE.ID, nextIdField(EXAMPLE_ID_SEQUENCE))
                    .set(EXAMPLE.EXAMPLE_, draft.example)
                    .set(EXAMPLE.MEANING_ID, meaningId)
                    .returning(EXAMPLE.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.EXAMPLE, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateExample(id: Long, draft: ExampleDraft) {
        dsl.update(EXAMPLE).set(EXAMPLE.EXAMPLE_, draft.example).where(EXAMPLE.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.EXAMPLE, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertSynonym(meaningId: Long, draft: SynonymDraft): Long =
            dsl.insertInto(SYNONYM)
                    .set(SYNONYM.ID, nextIdField(SYNONYM_ID_SEQUENCE))
                    .set(SYNONYM.SYNONYM_ID, draft.synonym)
                    .set(SYNONYM.MEANING_ID, meaningId)
                    .returning(SYNONYM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.SYNONYM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateSynonym(id: Long, draft: SynonymDraft) {
        dsl.update(SYNONYM).set(SYNONYM.SYNONYM_ID, draft.synonym).where(SYNONYM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.SYNONYM, id, LocalizedTextField.NOTE, draft.note)
    }

    private fun insertAntonym(meaningId: Long, draft: AntonymDraft): Long =
            dsl.insertInto(ANTONYM)
                    .set(ANTONYM.ID, nextIdField(ANTONYM_ID_SEQUENCE))
                    .set(ANTONYM.ANTONYM_ID, draft.antonym)
                    .set(ANTONYM.MEANING_ID, meaningId)
                    .returning(ANTONYM.ID)
                    .fetchOne()!!.getId()
                    .also { writeLocalizedText(LocalizedTextOwner.ANTONYM, it, LocalizedTextField.NOTE, draft.note) }

    private fun updateAntonym(id: Long, draft: AntonymDraft) {
        dsl.update(ANTONYM).set(ANTONYM.ANTONYM_ID, draft.antonym).where(ANTONYM.ID.eq(id)).execute()
        writeLocalizedText(LocalizedTextOwner.ANTONYM, id, LocalizedTextField.NOTE, draft.note)
    }
}
