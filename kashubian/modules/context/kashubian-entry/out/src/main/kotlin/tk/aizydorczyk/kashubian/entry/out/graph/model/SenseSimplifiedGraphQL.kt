package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * A sense named just far enough to be chosen or labelled: a hypernym, the target of a synonym or
 * of an antonym, the sense an editor's chip points at.
 *
 * `kashubianEntry` is one entry that means it — the first linked one, which is what a label needs
 * and what `find_hyperonyms` has always answered with. How many entries mean it is the sense's own
 * number (`Sense.usedByEntries`), never a count of this one.
 */
data class SenseSimplifiedGraphQL(
    val id: Long,
    val definition: LocalizedTextGraphQL?,
    var kashubianEntry: KashubianEntrySimplifiedGraphQL? = null
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is SenseSimplifiedGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}
