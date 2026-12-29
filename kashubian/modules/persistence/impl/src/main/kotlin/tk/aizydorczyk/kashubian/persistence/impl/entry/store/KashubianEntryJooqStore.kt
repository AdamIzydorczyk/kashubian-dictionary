package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import tools.jackson.core.type.TypeReference
import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.JSONB
import org.jooq.Query
import org.jooq.Sequence
import org.jooq.Table
import org.jooq.impl.DSL
import org.springframework.jdbc.datasource.DataSourceUtils
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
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
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EntryHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EventRecord
import tk.aizydorczyk.kashubian.persistence.out.entry.view.MeaningHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord
import tk.aizydorczyk.kashubian.persistence.out.entry.view.WordOfTheDayRecord
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.ANTONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.EVENT_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.EXAMPLE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.IDIOM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.KASHUBIAN_ENTRY_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.MEANING_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.OTHER_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.PROVERB_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.QUOTE_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.SYNONYM_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EVENT
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.OTHER
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SOUND_FILE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SYNONYM
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.TRANSLATION
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.records.KashubianEntryRecord
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.records.MeaningRecord
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import java.time.LocalDateTime
import javax.sql.DataSource

/**
 * The store, in the project's own query language: jOOQ over the generated `entitysearch`
 * schema (the same vocabulary the GraphQL read model uses). What the JPA/Hibernate adapter
 * before it actually used was `nextval` plus insert/update/delete with manually assigned
 * foreign keys — this class says exactly that, with no second technology. Child lists are
 * reconciled by position, as the aggregate has always meant it: paired rows are updated
 * under their old ids, surplus draft rows are inserted, surplus stored rows are deleted
 * (the schema's `on delete cascade` foreign keys clean up below a removed meaning/entry).
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryJooqStore(private val dsl: DSLContext,
    private val dataSource: DataSource,
    private val objectMapper: ObjectMapper) : KashubianEntryStore {

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds {
        val entryId = dsl.insertInto(KASHUBIAN_ENTRY)
                .set(KASHUBIAN_ENTRY.ID, nextId(KASHUBIAN_ENTRY_ID_SEQUENCE))
                .set(KASHUBIAN_ENTRY.CREATED_AT, auditingInformation.executionTime)
                .set(KASHUBIAN_ENTRY.CREATED_BY, auditingInformation.userName)
                .setEntryFields(draft)
                .returning(KASHUBIAN_ENTRY.ID)
                .fetchOne()!!.getId()

        draft.others.forEach { insertOther(entryId, it).execute() }

        val meaningIds = draft.meanings.map { meaningDraft ->
            insertMeaning(entryId, meaningDraft).also { insertChildren(it, meaningDraft) }
        }
        return EntryIds(entryId, meaningIds)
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
                oldIds = { childIds(OTHER, OTHER.ID, OTHER.KASHUBIAN_ENTRY_ID, entryId) },
                insert = { insertOther(entryId, it) },
                update = { id, d -> updateOther(id, d) },
                delete = { ids -> dsl.deleteFrom(OTHER).where(OTHER.ID.`in`(ids)).execute() })

        val storedMeaningIds = childIds(MEANING, MEANING.ID, MEANING.KASHUBIAN_ENTRY_ID, entryId)
        val newMeanings = draft.meanings
        val resultIds = ArrayList<Long>()

        // same positional pairing as the old reconciliation: min(size) pairs update, the
        // surplus of one side is deleted or inserted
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
                resultIds += insertMeaning(entryId, meaningDraft).also { insertChildren(it, meaningDraft) }
            }
        }
        return EntryIds(entryId, resultIds)
    }

    private fun insertMeaning(entryId: Long, draft: MeaningDraft): Long =
            dsl.insertInto(MEANING)
                    .set(MEANING.ID, nextId(MEANING_ID_SEQUENCE))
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
                oldIds = { childIds(QUOTE, QUOTE.ID, QUOTE.MEANING_ID, meaningId) },
                insert = { insertQuote(meaningId, it) },
                update = { id, d -> updateQuote(id, d) },
                delete = { ids -> dsl.deleteFrom(QUOTE).where(QUOTE.ID.`in`(ids)).execute() })
        reconcile(draft.antonyms,
                oldIds = { childIds(ANTONYM, ANTONYM.ID, ANTONYM.MEANING_ID, meaningId) },
                insert = { insertAntonym(meaningId, it) },
                update = { id, d -> updateAntonym(id, d) },
                delete = { ids -> dsl.deleteFrom(ANTONYM).where(ANTONYM.ID.`in`(ids)).execute() })
        reconcile(draft.synonyms,
                oldIds = { childIds(SYNONYM, SYNONYM.ID, SYNONYM.MEANING_ID, meaningId) },
                insert = { insertSynonym(meaningId, it) },
                update = { id, d -> updateSynonym(id, d) },
                delete = { ids -> dsl.deleteFrom(SYNONYM).where(SYNONYM.ID.`in`(ids)).execute() })
        reconcile(draft.examples,
                oldIds = { childIds(EXAMPLE, EXAMPLE.ID, EXAMPLE.MEANING_ID, meaningId) },
                insert = { insertExample(meaningId, it) },
                update = { id, d -> updateExample(id, d) },
                delete = { ids -> dsl.deleteFrom(EXAMPLE).where(EXAMPLE.ID.`in`(ids)).execute() })
        reconcile(draft.proverbs,
                oldIds = { childIds(PROVERB, PROVERB.ID, PROVERB.MEANING_ID, meaningId) },
                insert = { insertProverb(meaningId, it) },
                update = { id, d -> updateProverb(id, d) },
                delete = { ids -> dsl.deleteFrom(PROVERB).where(PROVERB.ID.`in`(ids)).execute() })
        reconcile(draft.idioms,
                oldIds = { childIds(IDIOM, IDIOM.ID, IDIOM.MEANING_ID, meaningId) },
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
     * Reconciliation of one child list, the exact meaning of the old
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

    private fun childIds(table: Table<*>, id: Field<Long>, parent: Field<Long>, parentId: Long): List<Long> =
            dsl.select(id).from(table).where(parent.eq(parentId)).orderBy(id).fetch(id)

    // rendered inline: `nextval('..._id_sequence')` inside the INSERT (one statement per row;
    // jOOQ 3.21's DSLContext.nextval would fetch eagerly instead)
    private fun nextId(sequence: Sequence<Long>): Field<Long> =
            DSL.field(DSL.sql("nextval({0})", DSL.inline(sequence.getName())),
                    Long::class.javaObjectType)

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
                    .set(OTHER.ID, nextId(OTHER_ID_SEQUENCE))
                    .set(OTHER.NOTE, draft.note)
                    .set(OTHER.OTHER_ID, draft.other)
                    .set(OTHER.KASHUBIAN_ENTRY_ID, entryId)

    private fun updateOther(id: Long, draft: OtherDraft) =
            dsl.update(OTHER)
                    .set(OTHER.NOTE, draft.note)
                    .set(OTHER.OTHER_ID, draft.other)
                    .where(OTHER.ID.eq(id))

    private fun insertProverb(meaningId: Long, draft: ProverbDraft) =
            dsl.insertInto(PROVERB).set(PROVERB.ID, nextId(PROVERB_ID_SEQUENCE)).set(PROVERB.NOTE, draft.note)
                    .set(PROVERB.PROVERB_, draft.proverb).set(PROVERB.MEANING_ID, meaningId)

    private fun updateProverb(id: Long, draft: ProverbDraft) =
            dsl.update(PROVERB).set(PROVERB.NOTE, draft.note).set(PROVERB.PROVERB_, draft.proverb)
                    .where(PROVERB.ID.eq(id))

    private fun insertIdiom(meaningId: Long, draft: IdiomDraft) =
            dsl.insertInto(IDIOM).set(IDIOM.ID, nextId(IDIOM_ID_SEQUENCE)).set(IDIOM.NOTE, draft.note)
                    .set(IDIOM.IDIOM_, draft.idiom).set(IDIOM.MEANING_ID, meaningId)

    private fun updateIdiom(id: Long, draft: IdiomDraft) =
            dsl.update(IDIOM).set(IDIOM.NOTE, draft.note).set(IDIOM.IDIOM_, draft.idiom)
                    .where(IDIOM.ID.eq(id))

    private fun insertQuote(meaningId: Long, draft: QuoteDraft) =
            dsl.insertInto(QUOTE).set(QUOTE.ID, nextId(QUOTE_ID_SEQUENCE)).set(QUOTE.NOTE, draft.note)
                    .set(QUOTE.QUOTE_, draft.quote).set(QUOTE.MEANING_ID, meaningId)

    private fun updateQuote(id: Long, draft: QuoteDraft) =
            dsl.update(QUOTE).set(QUOTE.NOTE, draft.note).set(QUOTE.QUOTE_, draft.quote)
                    .where(QUOTE.ID.eq(id))

    private fun insertExample(meaningId: Long, draft: ExampleDraft) =
            dsl.insertInto(EXAMPLE).set(EXAMPLE.ID, nextId(EXAMPLE_ID_SEQUENCE)).set(EXAMPLE.NOTE, draft.note)
                    .set(EXAMPLE.EXAMPLE_, draft.example).set(EXAMPLE.MEANING_ID, meaningId)

    private fun updateExample(id: Long, draft: ExampleDraft) =
            dsl.update(EXAMPLE).set(EXAMPLE.NOTE, draft.note).set(EXAMPLE.EXAMPLE_, draft.example)
                    .where(EXAMPLE.ID.eq(id))

    private fun insertSynonym(meaningId: Long, draft: SynonymDraft) =
            dsl.insertInto(SYNONYM).set(SYNONYM.ID, nextId(SYNONYM_ID_SEQUENCE)).set(SYNONYM.NOTE, draft.note)
                    .set(SYNONYM.SYNONYM_ID, draft.synonym).set(SYNONYM.MEANING_ID, meaningId)

    private fun updateSynonym(id: Long, draft: SynonymDraft) =
            dsl.update(SYNONYM).set(SYNONYM.NOTE, draft.note).set(SYNONYM.SYNONYM_ID, draft.synonym)
                    .where(SYNONYM.ID.eq(id))

    private fun insertAntonym(meaningId: Long, draft: AntonymDraft) =
            dsl.insertInto(ANTONYM).set(ANTONYM.ID, nextId(ANTONYM_ID_SEQUENCE)).set(ANTONYM.NOTE, draft.note)
                    .set(ANTONYM.ANTONYM_ID, draft.antonym).set(ANTONYM.MEANING_ID, meaningId)

    private fun updateAntonym(id: Long, draft: AntonymDraft) =
            dsl.update(ANTONYM).set(ANTONYM.NOTE, draft.note).set(ANTONYM.ANTONYM_ID, draft.antonym)
                    .where(ANTONYM.ID.eq(id))

    // --- the questions of the write path ---

    override fun deleteEntryById(entryId: Long) {
        dsl.deleteFrom(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)).execute()
        // the schema's `on delete cascade` removes the meanings, others, sound file below it
    }

    override fun findSoundFileByEntryId(entryId: Long): SoundFileRecord =
            dsl.select(SOUND_FILE.KASHUBIAN_ENTRY_ID, SOUND_FILE.FILE_NAME, SOUND_FILE.TYPE, SOUND_FILE.FILE)
                    .from(SOUND_FILE)
                    .where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId))
                    .fetchOne {
                        SoundFileRecord(entryId = it.get(SOUND_FILE.KASHUBIAN_ENTRY_ID),
                                fileName = it.get(SOUND_FILE.FILE_NAME),
                                type = it.get(SOUND_FILE.TYPE),
                                file = it.get(SOUND_FILE.FILE))
                    }
                    ?: throw IllegalStateException("no sound file for entry $entryId")

    override fun removeSoundFileByEntryId(entryId: Long) {
        dsl.deleteFrom(SOUND_FILE).where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId)).execute()
    }

    override fun saveSoundFile(entryId: Long, fileName: String, type: String, file: ByteArray,
        auditingInformation: AuditingInformation) {
        dsl.insertInto(SOUND_FILE)
                .set(SOUND_FILE.ID, entryId)
                .set(SOUND_FILE.CREATED_AT, auditingInformation.executionTime)
                .set(SOUND_FILE.CREATED_BY, auditingInformation.userName)
                .set(SOUND_FILE.FILE_NAME, fileName)
                .set(SOUND_FILE.TYPE, type)
                .set(SOUND_FILE.FILE, file)
                .set(SOUND_FILE.KASHUBIAN_ENTRY_ID, entryId)
                .onConflict(SOUND_FILE.ID)
                .doUpdate()
                .set(SOUND_FILE.CREATED_AT, auditingInformation.executionTime)
                .set(SOUND_FILE.CREATED_BY, auditingInformation.userName)
                .set(SOUND_FILE.FILE_NAME, fileName)
                .set(SOUND_FILE.TYPE, type)
                .set(SOUND_FILE.FILE, file)
                .set(SOUND_FILE.KASHUBIAN_ENTRY_ID, entryId)
                .execute()
    }

    override fun recordEvent(eventType: String, invokedAt: LocalDateTime, invokedBy: String,
        payload: ObjectNode?) {
        dsl.insertInto(EVENT)
                .set(EVENT.ID, nextId(EVENT_ID_SEQUENCE))
                .set(EVENT.INVOKED_BY, invokedBy)
                .set(EVENT.INVOKED_AT, invokedAt)
                .set(EVENT.EVENT_TYPE, eventType)
                .set(EVENT.EVENT_, jsonb(payload))
                .execute()
    }

    override fun existsEntryById(entryId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)))

    override fun existsMeaningById(meaningId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(MEANING).where(MEANING.ID.eq(meaningId)))

    override fun existsFileByEntryId(entryId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(SOUND_FILE).where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId)))

    override fun notExistsEntriesByWord(word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.WORD.eq(word)))

    override fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY)
                    .where(KASHUBIAN_ENTRY.WORD.eq(word).and(KASHUBIAN_ENTRY.ID.ne(entryId))))

    override fun notExistsMeaningByEntryIdAndMeaningId(entryId: Long, meaningId: Long): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(MEANING)
                    .where(MEANING.ID.eq(meaningId).and(MEANING.KASHUBIAN_ENTRY_ID.eq(entryId))))

    override fun findMeaningIdsByEntryId(entryId: Long): List<Long> =
            childIds(MEANING, MEANING.ID, MEANING.KASHUBIAN_ENTRY_ID, entryId)

    override fun findHyponyms(meaningId: Long): List<MeaningHierarchyElement> =
            readJsonProcedure(meaningId, "find_hyponyms", object : TypeReference<List<MeaningHierarchyElement>>() {})

    override fun findHyperonyms(meaningId: Long): List<MeaningHierarchyElement> =
            readJsonProcedure(meaningId, "find_hyperonyms", object : TypeReference<List<MeaningHierarchyElement>>() {})

    override fun findBases(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_bases", object : TypeReference<List<EntryHierarchyElement>>() {})

    override fun findDerivatives(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_derivatives", object : TypeReference<List<EntryHierarchyElement>>() {})

    private fun <T> readJsonProcedure(id: Long, procedureName: String, type: TypeReference<T>): T =
            // the same read the previous adapter used: the function's json result as text,
            // deserialized into the view records
            dsl.fetch("select CAST(j AS text) as j from $procedureName(?) as j", id)
                    .firstOrNull()?.get("j", String::class.java)
                    ?.let { objectMapper.readValue(it, type) }
                    ?: emptySequenceAny()

    @Suppress("UNCHECKED_CAST")
    private fun <T> emptySequenceAny(): T = emptyList<Any>() as T

    override fun countAllEntries(): Long = dsl.fetchCount(KASHUBIAN_ENTRY).toLong()

    override fun countEvents(): Long = dsl.fetchCount(EVENT).toLong()

    override fun findAllEvents(): List<EventRecord> =
            dsl.select(EVENT.EVENT_TYPE, EVENT.INVOKED_AT, EVENT.INVOKED_BY, EVENT.EVENT_)
                    .from(EVENT)
                    .orderBy(EVENT.ID)
                    .fetch {
                        EventRecord(eventType = it.get(EVENT.EVENT_TYPE),
                                invokedAt = it.get(EVENT.INVOKED_AT),
                                invokedBy = it.get(EVENT.INVOKED_BY),
                                payload = objectNode(it.get(EVENT.EVENT_)))
                    }

    override fun findRandomWordOfTheDay(seed: Double): List<WordOfTheDayRecord> =
            // The SQL function returns a refcursor; it lives only in the current transaction,
            // so this must run on the transaction's own connection (DataSourceUtils), not a
            // fresh one. pgjdbc then hands the cursor back as a java.sql ResultSet object in
            // the single column of `select * from fn()`.
            transactionalConnection { connection ->
                connection.prepareStatement("select * from find_word_of_the_day(?)").use { statement ->
                    statement.setDouble(1, seed)
                    statement.executeQuery().use { outer ->
                        if (!outer.next()) return@transactionalConnection emptyList()
                        (outer.getObject(1) as? java.sql.ResultSet)?.use { cursor ->
                            buildList {
                                while (cursor.next()) {
                                    add(WordOfTheDayRecord(
                                            entryId = cursor.getLong("id"),
                                            word = cursor.getString("word"),
                                            definition = cursor.getString("definition")))
                                }
                            }
                        } ?: emptyList()
                    }
                }
            }

    private fun <T> transactionalConnection(block: (java.sql.Connection) -> T): T {
        val connection = DataSourceUtils.getConnection(dataSource)
        try {
            return block(connection)
        } finally {
            DataSourceUtils.releaseConnection(connection, dataSource)
        }
    }

    private fun jsonb(node: ObjectNode?): JSONB? = node?.let { JSONB.valueOf(it.toString()) }

    private fun objectNode(jsonb: JSONB?): ObjectNode? =
        jsonb?.let { objectMapper.readTree(it.data()) as? ObjectNode }
}
