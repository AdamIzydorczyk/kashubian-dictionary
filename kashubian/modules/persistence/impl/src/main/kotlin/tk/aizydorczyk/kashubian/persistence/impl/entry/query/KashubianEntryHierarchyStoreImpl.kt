package tk.aizydorczyk.kashubian.persistence.impl.entry.query

import tools.jackson.core.type.TypeReference
import tools.jackson.databind.ObjectMapper
import org.jooq.DSLContext
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryHierarchyStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EntryHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SenseHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING

/**
 * The hierarchy relations, as the schema's `find_*` SQL functions answer them (their json result
 * read as text, as the previous adapter did).
 *
 * Each function is called with the id *it* names: `find_bases`/`find_derivatives` take an entry
 * id, `find_hyponyms`/`find_hyperonyms` take a sense id (since `V1_0_18__sense.sql`). This used
 * to pass every id through one `(select sense_id from meaning where id = ?)` wrapper, which was
 * right for neither pair on its own: it happened to answer for the entry-keyed functions only
 * because a create paired an entry, a meaning and a sense under one id, and D8 ends that pairing
 * — the three ids come from three sequences now, so an id is passed for what it is.
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryHierarchyStoreImpl(private val dsl: DSLContext,
    private val objectMapper: ObjectMapper) : KashubianEntryHierarchyStore {

    override fun findSenseIdsOfEntry(entryId: Long): List<Long> =
            dsl.select(MEANING.SENSE_ID)
                    .from(MEANING)
                    .where(MEANING.ENTRY_ID.eq(entryId))
                    .orderBy(MEANING.POSITION)
                    .fetch(MEANING.SENSE_ID)

    override fun findHyponymSenses(senseId: Long): List<SenseHierarchyElement> =
            readJsonProcedure(senseId, "find_hyponyms",
                    object : TypeReference<List<SenseHierarchyElement>>() {})

    override fun findHyperonymSenses(senseId: Long): List<SenseHierarchyElement> =
            readJsonProcedure(senseId, "find_hyperonyms",
                    object : TypeReference<List<SenseHierarchyElement>>() {})

    override fun findBases(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_bases",
                    object : TypeReference<List<EntryHierarchyElement>>() {})

    override fun findDerivatives(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_derivatives",
                    object : TypeReference<List<EntryHierarchyElement>>() {})

    private fun <T> readJsonProcedure(id: Long, procedureName: String,
        type: TypeReference<T>): T =
            dsl.fetch("select CAST(j AS text) as j from $procedureName(?) as j", id)
                    .firstOrNull()?.get("j", String::class.java)
                    ?.let { objectMapper.readValue(it, type) }
                    ?: emptyListAny()

    @Suppress("UNCHECKED_CAST")
    private fun <T> emptyListAny(): T = emptyList<Any>() as T
}
