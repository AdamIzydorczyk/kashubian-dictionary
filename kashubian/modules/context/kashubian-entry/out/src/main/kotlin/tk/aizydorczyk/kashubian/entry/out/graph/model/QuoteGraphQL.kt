package tk.aizydorczyk.kashubian.entry.out.graph.model


data class QuoteGraphQL(
    val id: Long,
    val note: LocalizedTextGraphQL?,
    val quote: String?
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is QuoteGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}