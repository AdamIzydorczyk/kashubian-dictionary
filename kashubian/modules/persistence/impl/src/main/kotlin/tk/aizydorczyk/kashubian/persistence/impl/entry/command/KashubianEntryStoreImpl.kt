package tk.aizydorczyk.kashubian.persistence.impl.entry.command

import tools.jackson.databind.node.ObjectNode
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.Query
import org.jooq.Table
import org.jooq.impl.DSL
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.impl.entry.childIds
import tk.aizydorczyk.kashubian.persistence.impl.entry.jsonb
import tk.aizydorczyk.kashubian.persistence.impl.entry.moveSequencePastStoredIds
import tk.aizydorczyk.kashubian.persistence.impl.entry.nextIdField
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
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.ANTONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.EXAMPLE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.IDIOM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.KASHUBIAN_ENTRY_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.MEANING_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.OTHER_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.PROVERB_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.QUOTE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.SYNONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.OTHER
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SYNONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.TRANSLATION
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
        val createdEntryId = dsl.insertInto(KASHUBIAN_ENTRY)
                .set(KASHUBIAN_ENTRY.ID, entryId)
                .set(KASHUBIAN_ENTRY.CREATED_AT, auditingInformation.executionTime)
                .set(KASHUBIAN_ENTRY.CREATED_BY, auditingInformation.userName)
                .setEntryFields(draft)
                .returning(KASHUBIAN_ENTRY.ID)
                .fetchOne()!!.getId()

        draft.others.forEach { insertOther(createdEntryId, it).execute() }

        val createdMeaningIds = draft.meanings.mapIndexed { index, meaningDraft ->
            insertMeaning(createdEntryId, meaningDraft, meaningIdAt(index))
                    .also { insertChildren(it, meaningDraft) }
        }
        return EntryIds(createdEntryId, createdMeaningIds)
    }

    override fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds {
        dsl.update(KASHUBIAN_ENTRY)
                .set(KASHUBIAN_ENTRY.MODIFIED_AT, auditingInformation.executionTime)
                .set(KASHUBIAN_ENTRY.MODIFIED_BY, auditingInformation.userName)
                .setEntryFields(draft)
                .where(KASHUBIAN_ENTRY.ID.eq(entryId))
                .execute()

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
                    .execute() // the schema cascades to the meaning's child rows
        } else {
            newMeanings.drop(storedMeaningIds.size).forEach { meaningDraft ->
                resultIds += insertMeaning(entryId, meaningDraft, nextIdField(MEANING_ID_SEQUENCE))
                        .also { insertChildren(it, meaningDraft) }
            }
        }
        return EntryIds(entryId, resultIds)
    }

    override fun deleteEntryById(entryId: Long) {
        dsl.deleteFrom(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)).execute()
        // the schema's `on delete cascade` removes the meanings, others, sound file below it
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
    }

    private fun insertMeaning(entryId: Long, draft: MeaningDraft, id: Field<Long>): Long =
            dsl.insertInto(MEANING)
                    .set(MEANING.ID, id)
                    .set(MEANING.KASHUBIAN_ENTRY_ID, entryId)
                    .setMeaningFields(draft)
                    .returning(MEANING.ID)
                    .fetchOne()!!.getId()

    private fun updateMeaning(meaningId: Long, entryId: Long, draft: MeaningDraft) {
        dsl.update(MEANING)
                .set(MEANING.KASHUBIAN_ENTRY_ID, entryId)
                .setMeaningFields(draft)
                .where(MEANING.ID.eq(meaningId))
                .execute()
    }

    private fun org.jooq.InsertSetMoreStep<KashubianEntryRecord>.setEntryFields(draft: KashubianEntryDraft) = set(
            KASHUBIAN_ENTRY.WORD, draft.word)
            .set(KASHUBIAN_ENTRY.NORMALIZED_WORD, draft.normalizedWord)
            .set(KASHUBIAN_ENTRY.NOTE, draft.note)
            .set(KASHUBIAN_ENTRY.PRIORITY, draft.priority)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH, draft.partOfSpeech?.name)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH_SUB_TYPE, draft.partOfSpeechSubType?.name)
            .set(KASHUBIAN_ENTRY.VARIATION, jsonb(draft.variation))
            .set(KASHUBIAN_ENTRY.BASE_ID, draft.base)

    private fun org.jooq.UpdateSetMoreStep<KashubianEntryRecord>.setEntryFields(draft: KashubianEntryDraft) = set(
            KASHUBIAN_ENTRY.WORD, draft.word)
            .set(KASHUBIAN_ENTRY.NORMALIZED_WORD, draft.normalizedWord)
            .set(KASHUBIAN_ENTRY.NOTE, draft.note)
            .set(KASHUBIAN_ENTRY.PRIORITY, draft.priority)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH, draft.partOfSpeech?.name)
            .set(KASHUBIAN_ENTRY.PART_OF_SPEECH_SUB_TYPE, draft.partOfSpeechSubType?.name)
            .set(KASHUBIAN_ENTRY.VARIATION, jsonb(draft.variation))
            .set(KASHUBIAN_ENTRY.BASE_ID, draft.base)

    private fun org.jooq.InsertSetMoreStep<MeaningRecord>.setMeaningFields(draft: MeaningDraft) = set(
            MEANING.DEFINITION, draft.definition)
            .set(MEANING.ORIGIN, draft.origin)
            .set(MEANING.HYPERONYM_ID, draft.hyperonym)

    private fun org.jooq.UpdateSetMoreStep<MeaningRecord>.setMeaningFields(draft: MeaningDraft) = set(
            MEANING.DEFINITION, draft.definition)
            .set(MEANING.ORIGIN, draft.origin)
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
        draft.proverbs.forEach { insertProverb(meaningId, it).execute() }
        draft.idioms.forEach { insertIdiom(meaningId, it).execute() }
        draft.quotes.forEach { insertQuote(meaningId, it).execute() }
        draft.examples.forEach { insertExample(meaningId, it).execute() }
        draft.synonyms.forEach { insertSynonym(meaningId, it).execute() }
        draft.antonyms.forEach { insertAntonym(meaningId, it).execute() }
        writeTranslation(meaningId, draft.translation)
    }

    /**
     * Reconciliation of one child list, the exact meaning of the original
     * `merge/persist/remove` algorithm: stored ids ascending, positionally zipped with the
     * draft; pairs update under the stored id, surplus draft rows insert, surplus stored
     * rows delete.
     */
    private fun <D> reconcile(news: List<D>,
        oldIds: () -> List<Long>,
        insert: (d: D) -> Query,
        update: (id: Long, d: D) -> Query,
        delete: (List<Long>) -> Unit) {
        val old = oldIds()
        news.zip(old).forEach { (d, id) -> update(id, d).execute() }
        if (old.size > news.size) {
            delete(old.subList(news.size, old.size))
        } else {
            news.drop(old.size).forEach { insert(it).execute() }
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

    private fun insertOther(entryId: Long, draft: OtherDraft) =
            dsl.insertInto(OTHER)
                    .set(OTHER.ID, nextIdField(OTHER_ID_SEQUENCE))
                    .set(OTHER.NOTE, draft.note)
                    .set(OTHER.OTHER_ID, draft.other)
                    .set(OTHER.KASHUBIAN_ENTRY_ID, entryId)

    private fun updateOther(id: Long, draft: OtherDraft) =
            dsl.update(OTHER)
                    .set(OTHER.NOTE, draft.note)
                    .set(OTHER.OTHER_ID, draft.other)
                    .where(OTHER.ID.eq(id))

    private fun insertProverb(meaningId: Long, draft: ProverbDraft) =
            dsl.insertInto(PROVERB).set(PROVERB.ID, nextIdField(PROVERB_ID_SEQUENCE)).set(PROVERB.NOTE, draft.note)
                    .set(PROVERB.PROVERB_, draft.proverb).set(PROVERB.MEANING_ID, meaningId)

    private fun updateProverb(id: Long, draft: ProverbDraft) =
            dsl.update(PROVERB).set(PROVERB.NOTE, draft.note).set(PROVERB.PROVERB_, draft.proverb)
                    .where(PROVERB.ID.eq(id))

    private fun insertIdiom(meaningId: Long, draft: IdiomDraft) =
            dsl.insertInto(IDIOM).set(IDIOM.ID, nextIdField(IDIOM_ID_SEQUENCE)).set(IDIOM.NOTE, draft.note)
                    .set(IDIOM.IDIOM_, draft.idiom).set(IDIOM.MEANING_ID, meaningId)

    private fun updateIdiom(id: Long, draft: IdiomDraft) =
            dsl.update(IDIOM).set(IDIOM.NOTE, draft.note).set(IDIOM.IDIOM_, draft.idiom)
                    .where(IDIOM.ID.eq(id))

    private fun insertQuote(meaningId: Long, draft: QuoteDraft) =
            dsl.insertInto(QUOTE).set(QUOTE.ID, nextIdField(QUOTE_ID_SEQUENCE)).set(QUOTE.NOTE, draft.note)
                    .set(QUOTE.QUOTE_, draft.quote).set(QUOTE.MEANING_ID, meaningId)

    private fun updateQuote(id: Long, draft: QuoteDraft) =
            dsl.update(QUOTE).set(QUOTE.NOTE, draft.note).set(QUOTE.QUOTE_, draft.quote)
                    .where(QUOTE.ID.eq(id))

    private fun insertExample(meaningId: Long, draft: ExampleDraft) =
            dsl.insertInto(EXAMPLE).set(EXAMPLE.ID, nextIdField(EXAMPLE_ID_SEQUENCE)).set(EXAMPLE.NOTE, draft.note)
                    .set(EXAMPLE.EXAMPLE_, draft.example).set(EXAMPLE.MEANING_ID, meaningId)

    private fun updateExample(id: Long, draft: ExampleDraft) =
            dsl.update(EXAMPLE).set(EXAMPLE.NOTE, draft.note).set(EXAMPLE.EXAMPLE_, draft.example)
                    .where(EXAMPLE.ID.eq(id))

    private fun insertSynonym(meaningId: Long, draft: SynonymDraft) =
            dsl.insertInto(SYNONYM).set(SYNONYM.ID, nextIdField(SYNONYM_ID_SEQUENCE)).set(SYNONYM.NOTE, draft.note)
                    .set(SYNONYM.SYNONYM_ID, draft.synonym).set(SYNONYM.MEANING_ID, meaningId)

    private fun updateSynonym(id: Long, draft: SynonymDraft) =
            dsl.update(SYNONYM).set(SYNONYM.NOTE, draft.note).set(SYNONYM.SYNONYM_ID, draft.synonym)
                    .where(SYNONYM.ID.eq(id))

    private fun insertAntonym(meaningId: Long, draft: AntonymDraft) =
            dsl.insertInto(ANTONYM).set(ANTONYM.ID, nextIdField(ANTONYM_ID_SEQUENCE)).set(ANTONYM.NOTE, draft.note)
                    .set(ANTONYM.ANTONYM_ID, draft.antonym).set(ANTONYM.MEANING_ID, meaningId)

    private fun updateAntonym(id: Long, draft: AntonymDraft) =
            dsl.update(ANTONYM).set(ANTONYM.NOTE, draft.note).set(ANTONYM.ANTONYM_ID, draft.antonym)
                    .where(ANTONYM.ID.eq(id))
}
