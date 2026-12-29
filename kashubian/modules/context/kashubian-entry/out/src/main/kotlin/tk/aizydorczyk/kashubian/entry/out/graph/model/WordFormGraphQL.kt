package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * One form of an entry: the text held at one slot of its paradigm (`word_form`,
 * VARIATION_PLAN.md P1). It is addressed by that slot and by nothing else — which is what the rows
 * mean: `nounVariation.genitivePlural` is the genitive plural of this entry, whatever text sits in
 * it, and the same slot means the same thing in every entry.
 */
data class WordFormGraphQL(
    val slot: String?,
    val form: String?,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is WordFormGraphQL) return false
        if (slot != other.slot) return false
        return true
    }

    override fun hashCode(): Int {
        return slot?.hashCode() ?: 0
    }
}
