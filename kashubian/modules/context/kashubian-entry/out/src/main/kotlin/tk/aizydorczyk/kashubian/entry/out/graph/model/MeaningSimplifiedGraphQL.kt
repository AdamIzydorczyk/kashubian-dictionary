package tk.aizydorczyk.kashubian.entry.out.graph.model

data class MeaningSimplifiedGraphQL(
    val id: Long,
    val definition: LocalizedTextGraphQL?,
    var kashubianEntry: KashubianEntrySimplifiedGraphQL? = null
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is MeaningSimplifiedGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}