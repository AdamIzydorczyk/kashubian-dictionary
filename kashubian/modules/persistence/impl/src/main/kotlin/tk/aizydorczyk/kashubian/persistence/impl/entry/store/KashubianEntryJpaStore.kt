package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import tools.jackson.core.type.TypeReference
import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.command.ExampleDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.AntonymDraft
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
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.MEANING_ID
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import java.time.LocalDateTime
import jakarta.persistence.EntityManager

/**
 * The JPA adapter behind [KashubianEntryStore]: here, and only here, live the entities, the
 * JPQL, the reconciliation of the aggregate's child lists and the `find_*` SQL functions.
 * The drafts it receives must already carry their normalized fields — deriving those is the
 * aggregate's business, this class only stores what it is given.
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryJpaStore(val entityManager: EntityManager,
    val objectMapper: ObjectMapper) : KashubianEntryStore {

    override fun createEntry(draft: KashubianEntryDraft, auditingInformation: AuditingInformation): EntryIds {
        val entry = toEntity(draft)
        entry.createdAt = auditingInformation.executionTime
        entry.createdBy = auditingInformation.userName

        entityManager.persist(entry)

        entry.others.assignParentToAllAndPersist(entry.id)

        entry.meanings.forEach { meaning ->
            with(meaning) {
                apply { kashubianEntry = entry.id }

                entityManager.persist(this)

                proverbs.assignParentToAllAndPersist(this.id)
                idioms.assignParentToAllAndPersist(this.id)
                quotes.assignParentToAllAndPersist(this.id)
                examples.assignParentToAllAndPersist(this.id)
                antonyms.assignParentToAllAndPersist(this.id)
                synonyms.assignParentToAllAndPersist(this.id)

                translation?.let {
                    entityManager.persist(it.withAssignedMeaningId(this.id))
                }
            }
        }
        return EntryIds(entry.id, entry.meanings.map { it.id })
    }

    override fun updateEntry(entryId: Long, draft: KashubianEntryDraft,
        auditingInformation: AuditingInformation): EntryIds {
        val updatedEntry = toEntity(draft)

        updatedEntry.modifiedAt = auditingInformation.executionTime
        updatedEntry.modifiedBy = auditingInformation.userName

        val oldEntry = entityManager.find(KashubianEntry::class.java, entryId)
        updatedEntry.createdBy = oldEntry.createdBy
        updatedEntry.createdAt = oldEntry.createdAt

        addOrMergeElements(entryId, oldEntry.others, updatedEntry.others)
        addOrMergeElements(entryId, oldEntry.meanings, updatedEntry.meanings, ::processMeanings)

        updatedEntry.id = entryId
        entityManager.merge(updatedEntry)
        return EntryIds(entryId, updatedEntry.meanings.map { it.id })
    }

    private fun processMeanings(oldMeaning: Meaning,
        newMeaning: Meaning) {
        if (oldMeaning.translation == null) {
            entityManager.find(Translation::class.java, newMeaning.id)?.let { entityManager.remove(it) }
            newMeaning.translation?.let {
                newMeaning.translation = entityManager.merge(it.withAssignedMeaningId(newMeaning.id))
            }
        } else {
            newMeaning.translation?.let {
                newMeaning.translation = entityManager.merge(it.withAssignedMeaningId(newMeaning.id))
            }
        }

        addOrMergeElements(oldMeaning.id, oldMeaning.quotes, newMeaning.quotes)
        addOrMergeElements(oldMeaning.id, oldMeaning.antonyms, newMeaning.antonyms)
        addOrMergeElements(oldMeaning.id, oldMeaning.synonyms, newMeaning.synonyms)
        addOrMergeElements(oldMeaning.id, oldMeaning.examples, newMeaning.examples)
        addOrMergeElements(oldMeaning.id, oldMeaning.proverbs, newMeaning.proverbs)
        addOrMergeElements(oldMeaning.id, oldMeaning.idioms, newMeaning.idioms)
    }

    private fun <EntityType : ChildEntity> addOrMergeElements(parentId: Long,
        old: MutableList<EntityType>,
        new: MutableList<EntityType>,
        customFieldsFunction: (EntityType, EntityType) -> Unit = { _: EntityType, _: EntityType -> }) {
        old.sortBy { it.id }
        if (old.size > new.size) {
            mergeWithOldAndRemoveRedundant(old, new, parentId, customFieldsFunction)
        } else if (old.size == new.size) {
            mergeAll(old, new, parentId, customFieldsFunction)
        } else {
            mergeWithOldAndAddNew(old, new, parentId, customFieldsFunction)
        }
        entityManager.flush()
    }

    private fun <EntityType : ChildEntity> mergeWithOldAndAddNew(old: MutableList<EntityType>,
        new: MutableList<EntityType>,
        parentId: Long,
        customFieldsFunction: (EntityType, EntityType) -> Unit) {
        old.zip(new.subList(0, old.size)).onEach { oldAndNew ->
            oldAndNew.second.id = oldAndNew.first.id
            oldAndNew.second.setParentId(parentId)
            customFieldsFunction.invoke(oldAndNew.first, oldAndNew.second)
            entityManager.merge(oldAndNew.second)
        }
        new.subList(old.size, new.size).onEach { entity ->
            entity.setParentId(parentId)
        }.onEach(entityManager::persist)
            .forEach { entity ->
                customFieldsFunction.invoke(entity, entity)
            }
    }

    private fun <EntityType : ChildEntity> mergeAll(old: MutableList<EntityType>,
        new: MutableList<EntityType>,
        parentId: Long,
        customFieldsFunction: (EntityType, EntityType) -> Unit) {
        old.zip(new).onEach {
            it.second.id = it.first.id
            it.second.setParentId(parentId)
            customFieldsFunction.invoke(it.first, it.second)
            entityManager.merge(it.second)
        }
    }

    private fun <EntityType : ChildEntity> mergeWithOldAndRemoveRedundant(old: MutableList<EntityType>,
        new: MutableList<EntityType>,
        parentId: Long,
        customFieldsFunction: (EntityType, EntityType) -> Unit) {
        old.subList(0, new.size).zip(new).onEach { oldAndNew ->
            oldAndNew.second.id = oldAndNew.first.id
            oldAndNew.second.setParentId(parentId)
            customFieldsFunction.invoke(oldAndNew.first, oldAndNew.second)
            entityManager.merge(oldAndNew.second)
        }
        old.subList(new.size, old.size)
            .onEach(entityManager::remove)
            .let(old::removeAll)
    }

    private fun <EntityType : ChildEntity> List<EntityType>.assignParentToAllAndPersist(parentId: Long) {
        this.onEach { it.setParentId(parentId) }.forEach(entityManager::persist)
    }

    // --- drafts are the store's write model; the entity graph below it stays private ---

    private fun toEntity(draft: KashubianEntryDraft) = KashubianEntry(
            id = draft.id,
            createdAt = draft.createdAt,
            modifiedAt = draft.modifiedAt,
            createdBy = draft.createdBy,
            modifiedBy = draft.modifiedBy,
            word = draft.word,
            normalizedWord = draft.normalizedWord,
            note = draft.note,
            priority = draft.priority,
            partOfSpeech = draft.partOfSpeech,
            partOfSpeechSubType = draft.partOfSpeechSubType,
            variation = draft.variation,
            base = draft.base,
            meanings = draft.meanings.map { toEntity(it) }.toMutableList(),
            others = draft.others.map { toEntity(it) }.toMutableList()
    )

    private fun toEntity(draft: MeaningDraft) = Meaning(
            id = draft.id,
            translation = draft.translation?.let { toEntity(it) },
            definition = draft.definition,
            origin = draft.origin,
            hyperonym = draft.hyperonym,
            proverbs = draft.proverbs.map { toEntity(it) }.toMutableList(),
            idioms = draft.idioms.map { toEntity(it) }.toMutableList(),
            quotes = draft.quotes.map { toEntity(it) }.toMutableList(),
            examples = draft.examples.map { toEntity(it) }.toMutableList(),
            synonyms = draft.synonyms.map { toEntity(it) }.toMutableList(),
            antonyms = draft.antonyms.map { toEntity(it) }.toMutableList(),
            kashubianEntry = draft.kashubianEntry
    )

    private fun toEntity(draft: TranslationDraft) = Translation(
            id = draft.id,
            polish = draft.polish,
            normalizedPolish = draft.normalizedPolish,
            english = draft.english,
            normalizedEnglish = draft.normalizedEnglish,
            german = draft.german,
            normalizedGerman = draft.normalizedGerman,
            ukrainian = draft.ukrainian,
            normalizedUkrainian = draft.normalizedUkrainian,
            meaning = draft.meaning
    )

    private fun toEntity(draft: ExampleDraft) = Example(draft.id, draft.example, draft.note, draft.meaning)

    private fun toEntity(draft: ProverbDraft) = Proverb(draft.id, draft.proverb, draft.note, draft.meaning)

    private fun toEntity(draft: IdiomDraft) = Idiom(draft.id, draft.idiom, draft.note, draft.meaning)

    private fun toEntity(draft: QuoteDraft) = Quote(draft.id, draft.quote, draft.note, draft.meaning)

    private fun toEntity(draft: SynonymDraft) = Synonym(draft.id, draft.note, draft.synonym, draft.meaning)

    private fun toEntity(draft: AntonymDraft) = Antonym(draft.id, draft.note, draft.antonym, draft.meaning)

    private fun toEntity(draft: OtherDraft) = Other(draft.id, draft.note, draft.other, draft.kashubianEntry)

    override fun deleteEntryById(entryId: Long) {
        entityManager.createQuery("delete from KashubianEntry where id = :$ENTRY_ID")
                .setParameter(ENTRY_ID, entryId)
                .executeUpdate()
    }

    override fun findSoundFileByEntryId(entryId: Long): SoundFileRecord =
            entityManager.createQuery("select f from SoundFile f where f.kashubianEntry = :$ENTRY_ID",
                    SoundFile::class.java)
                    .setParameter(ENTRY_ID, entryId)
                    .singleResult
                    .let { SoundFileRecord(entryId = it.kashubianEntry, fileName = it.fileName,
                            type = it.type, file = it.file) }

    override fun removeSoundFileByEntryId(entryId: Long) {
        entityManager.createQuery("delete from SoundFile where kashubianEntry = :$ENTRY_ID")
                .setParameter(ENTRY_ID, entryId)
                .executeUpdate()
    }

    override fun saveSoundFile(entryId: Long, fileName: String, type: String, file: ByteArray,
        auditingInformation: AuditingInformation) {
        SoundFile(
                id = entryId,
                createdBy = auditingInformation.userName,
                createdAt = auditingInformation.executionTime,
                fileName = fileName,
                type = type,
                file = file,
                kashubianEntry = entryId).let(entityManager::merge)
    }

    override fun recordEvent(eventType: String, invokedAt: LocalDateTime, invokedBy: String,
        payload: ObjectNode?) {
        entityManager.persist(Event(event = payload, eventType = eventType,
                invokedAt = invokedAt, invokedBy = invokedBy))
    }

    override fun findMeaningIdsByEntryId(entryId: Long): List<Long> =
            entityManager.createQuery("select m.id from Meaning m where m.kashubianEntry = :$ENTRY_ID",
                    Long::class.javaObjectType)
                    .setParameter(ENTRY_ID, entryId)
                    .resultList

    override fun findHyponyms(meaningId: Long): List<MeaningHierarchyElement> =
            findMeaningHierarchyElementByProcedure(meaningId, "find_hyponyms")

    override fun findHyperonyms(meaningId: Long): List<MeaningHierarchyElement> =
            findMeaningHierarchyElementByProcedure(meaningId, "find_hyperonyms")

    override fun findBases(entryId: Long): List<EntryHierarchyElement> =
            findEntryHierarchyElementByProcedure(entryId, "find_bases")

    override fun findDerivatives(entryId: Long): List<EntryHierarchyElement> =
            findEntryHierarchyElementByProcedure(entryId, "find_derivatives")

    override fun existsEntryById(entryId: Long): Boolean =
            entityManager.createQuery("select 1 from KashubianEntry e where e.id = :$ENTRY_ID")
                    .setParameter(ENTRY_ID, entryId)
                    .setMaxResults(1)
                    .resultList
                    .isNotEmpty()

    override fun existsMeaningById(meaningId: Long): Boolean =
            entityManager.createQuery("select 1 from Meaning m where m.id = :$MEANING_ID")
                    .setParameter(MEANING_ID, meaningId)
                    .setMaxResults(1)
                    .resultList
                    .isNotEmpty()

    override fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean =
            entityManager.createQuery("select 1 from KashubianEntry e where e.word = :word and e.id != :$ENTRY_ID")
                    .setParameter("word", word)
                    .setParameter(ENTRY_ID, entryId)
                    .setMaxResults(1)
                    .resultList
                    .isEmpty()

    override fun notExistsEntriesByWord(word: String): Boolean =
            entityManager.createQuery("select 1 from KashubianEntry e where e.word = :word")
                    .setParameter("word", word)
                    .setMaxResults(1)
                    .resultList
                    .isEmpty()

    override fun notExistsMeaningByEntryIdAndMeaningId(entryId: Long, meaningId: Long): Boolean =
            entityManager.createQuery("select 1 from Meaning m where m.id = :$MEANING_ID and m.kashubianEntry = :$ENTRY_ID")
                    .setParameter(MEANING_ID, meaningId)
                    .setParameter(ENTRY_ID, entryId)
                    .setMaxResults(1)
                    .resultList
                    .isEmpty()

    override fun existsFileByEntryId(entryId: Long): Boolean =
            entityManager.createQuery("select 1 from SoundFile f where f.kashubianEntry = :$ENTRY_ID")
                    .setParameter(ENTRY_ID, entryId)
                    .setMaxResults(1)
                    .resultList
                    .isNotEmpty()

    override fun countAllEntries(): Long = entityManager.createQuery("select count(e) from KashubianEntry e",
            Long::class.javaObjectType)
            .singleResult

    override fun countEvents(): Long = entityManager.createQuery("select count(e) from Event e",
            Long::class.javaObjectType)
            .singleResult

    override fun findAllEvents(): List<EventRecord> =
            entityManager.createQuery("select e from Event e order by e.id",
                    Event::class.java)
                    .resultList
                    .map { EventRecord(eventType = it.eventType, invokedAt = it.invokedAt,
                            invokedBy = it.invokedBy, payload = it.event) }

    private fun findMeaningHierarchyElementByProcedure(meaningId: Long,
                                                       procedureName: String): List<MeaningHierarchyElement> =
            executeProcedure(meaningId, procedureName)?.let {
                objectMapper.readValue(it,
                        object : TypeReference<List<MeaningHierarchyElement>>() {})
            } ?: emptyList()

    private fun findEntryHierarchyElementByProcedure(entryId: Long,
                                                     procedureName: String): List<EntryHierarchyElement> = executeProcedure(entryId, procedureName)
            ?.let {
                objectMapper.readValue(it,
                        object : TypeReference<List<EntryHierarchyElement>>() {})
            } ?: emptyList()

    private fun executeProcedure(id: Long, procedureName: String): String? =
            entityManager.createNativeQuery("select CAST(j AS text) from $procedureName($id) as j").singleResult as String?

    override fun findRandomWordOfTheDay(seed: Double): List<WordOfTheDayRecord> =
            // Hibernate 7 no longer elides the leading REF_CURSOR registration when calling a
            // PG refcursor-returning function via StoredProcedureQuery (it renders an extra
            // NULL argument: "procedure find_word_of_the_day(unknown, double precision) does
            // not exist"). A plain SELECT ... FROM fn() is the equivalent; pgjdbc hands the
            // cursor back as a java.sql.ResultSet (a single-column native query returns the
            // column value itself), so cast and read it directly.
            entityManager.createNativeQuery("select * from find_word_of_the_day(:seed)")
                    .setParameter("seed", seed)
                    .singleResult
                    .let { it as java.sql.ResultSet }
                    .let { rs ->
                        buildList {
                            while (rs.next()) {
                                add(WordOfTheDayRecord(
                                        entryId = rs.getLong("id"),
                                        word = rs.getString("word"),
                                        definition = rs.getString("definition")))
                            }
                        }
                    }
}
