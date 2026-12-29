package tk.aizydorczyk.kashubian.persistence.impl.entry.query

import tools.jackson.core.type.TypeReference
import tools.jackson.databind.ObjectMapper
import org.jooq.DSLContext
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.impl.entry.childIds
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryHierarchyStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EntryHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.MeaningHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING

/** The hierarchy relations, as the schema's `find_*` SQL functions answer them (their json
 *  result read as text, as the previous adapter did). */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryHierarchyStoreImpl(private val dsl: DSLContext,
    private val objectMapper: ObjectMapper) : KashubianEntryHierarchyStore {

    override fun findMeaningIdsByEntryId(entryId: Long): List<Long> =
            dsl.childIds(MEANING, MEANING.ID, MEANING.ENTRY_ID, entryId)

    // the hierarchy walks senses now (V1_0_18): a recorded meaning id is resolved to the sense
    // its link points at before the walk starts — the function answers for the meaning the
    // client holds, whichever id that pair carries
    override fun findHyponyms(meaningId: Long): List<MeaningHierarchyElement> =
            readJsonProcedure(meaningId, "find_hyponyms", object : TypeReference<List<MeaningHierarchyElement>>() {})

    override fun findHyperonyms(meaningId: Long): List<MeaningHierarchyElement> =
            readJsonProcedure(meaningId, "find_hyperonyms", object : TypeReference<List<MeaningHierarchyElement>>() {})

    override fun findBases(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_bases", object : TypeReference<List<EntryHierarchyElement>>() {})

    override fun findDerivatives(entryId: Long): List<EntryHierarchyElement> =
            readJsonProcedure(entryId, "find_derivatives", object : TypeReference<List<EntryHierarchyElement>>() {})

    private fun <T> readJsonProcedure(meaningId: Long, procedureName: String, type: TypeReference<T>): T =
            dsl.fetch("select CAST(j AS text) as j from $procedureName(" +
                            "(select sense_id from public.meaning where id = ?)) as j", meaningId)
                    .firstOrNull()?.get("j", String::class.java)
                    ?.let { objectMapper.readValue(it, type) }
                    ?: emptyListAny()

    @Suppress("UNCHECKED_CAST")
    private fun <T> emptyListAny(): T = emptyList<Any>() as T
}
