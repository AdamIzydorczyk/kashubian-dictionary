package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.view.EntryHierarchyElement
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SenseHierarchyElement

/**
 * The hierarchy between entries and between senses, as the schema's `find_*` SQL functions answer
 * it. Their consumers are the cycle-preventing validators (a patch may not point an entry at its
 * own derivative, a sense at its own grandparent…), so this is a validator's port, not the write
 * model's.
 *
 * The walk is sense-keyed (`V1_0_18__sense.sql` moved the `hyperonym_id` edge from `meaning` to
 * `sense`, and the functions take a sense id): what is asked about is a *sense*, which since D8
 * is also what the payload names. The senses of an entry are read through its links — the link
 * says which senses an entry has, the sense says what is above and below it, and one sense may
 * reach the same parent for several entries at once.
 */
interface KashubianEntryHierarchyStore {

    /** The senses this entry links, through its meaning rows (the links are what say what an
     *  entry has; D1). */
    fun findSenseIdsOfEntry(entryId: Long): List<Long>

    /** The senses below this one, and the senses above it, as the recursive walk produces them:
     *  for `findHyperonymSenses` the direct parent is the first element — the only order any
     *  consumer reads, and the one the function's own recursion gives it. */
    fun findHyponymSenses(senseId: Long): List<SenseHierarchyElement>

    fun findHyperonymSenses(senseId: Long): List<SenseHierarchyElement>

    fun findBases(entryId: Long): List<EntryHierarchyElement>

    fun findDerivatives(entryId: Long): List<EntryHierarchyElement>
}
