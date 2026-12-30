package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * The link between one entry and one sense (SENSE_PLAN.md D1), which is all an entry has to say
 * about a meaning: that it means it, and at what position of its list.
 *
 * `position` is the sense number a reader is shown, and the order `KashubianEntry.meanings` is
 * answered in. A link is not a meaning: everything a reader reads about the meaning is on `sense`,
 * which other entries link too.
 */
data class MeaningLinkGraphQL(
    val id: Long,
    val position: Int?,
    var sense: SenseGraphQL? = null
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is MeaningLinkGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}
