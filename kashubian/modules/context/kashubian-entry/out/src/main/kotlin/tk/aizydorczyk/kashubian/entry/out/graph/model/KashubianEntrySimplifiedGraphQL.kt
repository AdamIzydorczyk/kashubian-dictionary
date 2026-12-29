package tk.aizydorczyk.kashubian.entry.out.graph.model


data class KashubianEntrySimplifiedGraphQL(
    var id: Long,
    var word: String?,
    // enough to label this headword the way its own page does (D7 of HOMOGRAPH_PLAN.md):
    // the client composes `czë (2)`, never the backend
    var homographNumber: Int? = null,
    var homographTotal: Int? = null
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is KashubianEntrySimplifiedGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}