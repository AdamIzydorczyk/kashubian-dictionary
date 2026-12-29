package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.view.EntryHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.MeaningHierarchyElement

/**
 * The hierarchy relations between entries and between meanings, as the schema's `find_*`
 * SQL functions answer them. Their consumers are the cycle-preventing validators (a patch
 * may not point an entry at its own derivative, a meaning at its own hyponym…).
 */
interface KashubianEntryHierarchyStore {

    fun findMeaningIdsByEntryId(entryId: Long): List<Long>

    fun findHyponyms(meaningId: Long): List<MeaningHierarchyElement>

    fun findHyperonyms(meaningId: Long): List<MeaningHierarchyElement>

    fun findBases(entryId: Long): List<EntryHierarchyElement>

    fun findDerivatives(entryId: Long): List<EntryHierarchyElement>
}
