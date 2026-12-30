package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * One translation of one sense: a single word in one language (SENSE_PLAN.md D4).
 *
 * The four language columns this used to be are gone — each cell of them packed several target
 * words into one string, and the column the search asks about had no index. A row is one word, so
 * a sense answers with as many of these as it has words, and `normalizedText` is the form the
 * prefix search matches. `language` is the code the row, the index and the write path all speak.
 */
data class TranslationGraphQL(
    val id: Long,
    val language: String?,
    val text: String?,
    val normalizedText: String?,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is TranslationGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}
