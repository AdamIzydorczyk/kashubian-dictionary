package tk.aizydorczyk.kashubian.entry.out.graph.model

import tools.jackson.databind.JsonNode
import tk.aizydorczyk.kashubian.shared.graph.GraphQLModel

/**
 * One distinct meaning (SENSE_PLAN.md D1): what its definition says, the words that stand for it,
 * what it is a kind of, what is a kind of it, and how many entries mean it.
 *
 * Nothing here belongs to one entry — an entry reaches this node through a `MeaningLink`, and every
 * entry linking it reads the same text. That is what D7's shared edit means in a read model: an
 * edit here is seen by every word that links it, which is why the reach is part of the node
 * (`usedByEntries`) rather than something a client counts up from a page.
 */
data class SenseGraphQL(
    val id: Long,
    val definition: LocalizedTextGraphQL?,
    val origin: String?,
    val translations: MutableSet<TranslationGraphQL> = mutableSetOf(),
    var hyperonym: SenseSimplifiedGraphQL? = null,
    val hyperonyms: JsonNode?,
    val hyponyms: JsonNode?,
    val synonyms: MutableSet<SynonymGraphQL> = mutableSetOf(),
    val antonyms: MutableSet<AntonymGraphQL> = mutableSetOf(),
    val proverbs: MutableSet<ProverbGraphQL> = mutableSetOf(),
    val quotes: MutableSet<QuoteGraphQL> = mutableSetOf(),
    val examples: MutableSet<ExampleGraphQL> = mutableSetOf(),
    val idioms: MutableSet<PhrasalVerbGraphQL> = mutableSetOf(),
    val usedByEntries: Long? = 0L
) : GraphQLModel {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is SenseGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}
