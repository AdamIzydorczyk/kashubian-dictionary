package tk.aizydorczyk.kashubian.entry.impl.graph

import tools.jackson.databind.node.ArrayNode
import tools.jackson.module.kotlin.jacksonObjectMapper
import org.jooq.Record
import tk.aizydorczyk.kashubian.entry.out.graph.model.AntonymGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.ExampleGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntrySimplifiedGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.PhrasalVerbGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.ProverbGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.QuoteGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseSimplifiedGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SynonymGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.TranslationGraphQL

/**
 * The nodes one page of senses is assembled from, kept together so the two read models can hand the
 * same subtree to the same reader. A page of entries and a page of senses ask for the same sense;
 * only what the sense is attached to differs.
 */
internal class SenseNodes(
        val senses: MutableMap<Long, SenseGraphQL> = linkedMapOf(),
        val translations: MutableMap<Long, TranslationGraphQL> = mutableMapOf(),
        val simplifiedSenses: MutableMap<Long, SenseSimplifiedGraphQL> = mutableMapOf(),
        val simplifiedEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL> = mutableMapOf(),
        val synonyms: MutableMap<Long, SynonymGraphQL> = mutableMapOf(),
        val antonyms: MutableMap<Long, AntonymGraphQL> = mutableMapOf(),
        val proverbs: MutableMap<Long, ProverbGraphQL> = mutableMapOf(),
        val quotes: MutableMap<Long, QuoteGraphQL> = mutableMapOf(),
        val examples: MutableMap<Long, ExampleGraphQL> = mutableMapOf(),
        val idioms: MutableMap<Long, PhrasalVerbGraphQL> = mutableMapOf(),
)

/**
 * The sense subtree, read from one joined row: the counterpart of `SenseSubtree`, which declares
 * the columns. Both read models call this, so what a sense exposes cannot differ between the sense
 * query and the entry query.
 *
 * Every value is created once per sense and reused for the rows that repeat it: a sense linked by
 * three entries arrives on three rows, and a reader gets one sense with one list of examples, not
 * three copies of it.
 */
internal object SenseReading {

    /**
     * The sense node of this row — created from the row's sense columns the first time it is seen,
     * found in `nodes` afterwards. Null when the query selected no sense at all, which is what a
     * query that named no sense field asks for.
     *
     * `usedByEntries` is read here rather than attached later because it is a column of the sense
     * row itself: a correlated count over the links (D11), not a list that has to be collected.
     */
    fun senseOf(record: Record, nodes: SenseNodes): SenseGraphQL? =
            record.fetchValueOrNull("sense_id", Long::class.javaObjectType)?.let { id ->
                nodes.senses.computeIfAbsent(id) {
                    SenseGraphQL(
                            id = it,
                            definition = record.localizedText("sense_definition"),
                            origin = record.fetchValueOrNull("sense_origin", String::class.java),
                            hyperonyms = record.fetchValueOrNull("sense_hyperonyms",
                                    ArrayNode::class.java)
                                    ?: jacksonObjectMapper().createArrayNode(),
                            hyponyms = record.fetchValueOrNull("sense_hyponyms",
                                    ArrayNode::class.java)
                                    ?: jacksonObjectMapper().createArrayNode(),
                            usedByEntries = record.fetchValueOrNull("used_by_entries",
                                    Long::class.java))
                }
            }

    /** Everything below the sense: its words, its hierarchy, its relations. */
    fun read(record: Record, nodes: SenseNodes) {
        mapTranslations(record, nodes)
        mapHyperonym(record, nodes)
        mapHyperonymEntry(record, nodes)
        mapQuotes(record, nodes)
        mapProverbs(record, nodes)
        mapIdioms(record, nodes)
        mapExamples(record, nodes)
        mapSynonyms(record, nodes)
        mapAntonyms(record, nodes)
        mapSynonymSenses(record, nodes)
        mapAntonymSenses(record, nodes)
        mapSynonymSenseEntries(record, nodes)
        mapAntonymSenseEntries(record, nodes)
    }

    /**
     * One row per target word (D4): a sense with several words is several rows of the join, and they
     * collect into its list — the same way a sense's examples do. There is no single translation to
     * compose any more, and no order to guess: the join's order column is the row's id, the order
     * the words were written in.
     */
    private fun mapTranslations(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "translation_id",
                nodes.translations,
                { id ->
                    TranslationGraphQL(
                            id = id,
                            language = record.fetchValueOrNull("translation_language",
                                    String::class.java),
                            text = record.fetchValueOrNull("translation_text",
                                    String::class.java),
                            normalizedText = record.fetchValueOrNull("translation_normalized_text",
                                    String::class.java))
                },
                "sense_id",
                nodes.senses,
                { sense, translation ->
                    sense.translations.add(translation)
                })
    }

    private fun mapHyperonym(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "sense_hyperonym_id",
                nodes.simplifiedSenses,
                { id ->
                    SenseSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("sense_hyperonym_definition"))
                },
                "sense_id",
                nodes.senses,
                { sense, hyperonym ->
                    sense.hyperonym = hyperonym
                })
    }

    private fun mapHyperonymEntry(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "sense_hyperonym_entry_id",
                nodes.simplifiedEntries,
                { id ->
                    entryLabel(record, id, "sense_hyperonym_entry")
                },
                "sense_hyperonym_id",
                nodes.simplifiedSenses,
                { hyperonym, entry ->
                    hyperonym.kashubianEntry = entry
                })
    }

    private fun mapExamples(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "example_id",
                nodes.examples,
                { id ->
                    ExampleGraphQL(
                            id = id,
                            note = record.localizedText("example_note"),
                            example = record.fetchValueOrNull("example_example",
                                    String::class.java))
                },
                "sense_id",
                nodes.senses,
                { sense, example ->
                    sense.examples.add(example)
                })
    }

    private fun mapIdioms(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "idiom_id",
                nodes.idioms,
                { id ->
                    PhrasalVerbGraphQL(
                            id = id,
                            note = record.localizedText("idiom_note"),
                            idiom = record.fetchValueOrNull("idiom_idiom",
                                    String::class.java))
                },
                "sense_id",
                nodes.senses,
                { sense, idiom ->
                    sense.idioms.add(idiom)
                })
    }

    private fun mapProverbs(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "proverb_id",
                nodes.proverbs,
                { id ->
                    ProverbGraphQL(
                            id = id,
                            note = record.localizedText("proverb_note"),
                            proverb = record.fetchValueOrNull("proverb_proverb",
                                    String::class.java))
                },
                "sense_id",
                nodes.senses,
                { sense, proverb ->
                    sense.proverbs.add(proverb)
                })
    }

    private fun mapQuotes(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "quote_id",
                nodes.quotes,
                { id ->
                    QuoteGraphQL(
                            id = id,
                            note = record.localizedText("quote_note"),
                            quote = record.fetchValueOrNull("quote_quote",
                                    String::class.java))
                },
                "sense_id",
                nodes.senses,
                { sense, quote ->
                    sense.quotes.add(quote)
                })
    }

    private fun mapAntonyms(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "antonym_id",
                nodes.antonyms,
                { id ->
                    AntonymGraphQL(
                            id = id,
                            note = record.localizedText("antonym_note"))
                },
                "sense_id",
                nodes.senses,
                { sense, antonym ->
                    sense.antonyms.add(antonym)
                })
    }

    private fun mapSynonyms(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "synonym_id",
                nodes.synonyms,
                { id ->
                    SynonymGraphQL(
                            id = id,
                            note = record.localizedText("synonym_note"))
                },
                "sense_id",
                nodes.senses,
                { sense, synonym ->
                    sense.synonyms.add(synonym)
                })
    }

    /** The far end of a synonym edge is a sense — and it is read as the same kind of node, so the
     *  definition a client sees here is the definition of the sense, not a copy of one entry's. */
    private fun mapSynonymSenses(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "synonym_sense_id",
                nodes.simplifiedSenses,
                { id ->
                    SenseSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("synonym_sense_definition"))
                },
                "synonym_id",
                nodes.synonyms,
                { synonym, synonymSense ->
                    synonym.synonym = synonymSense
                })
    }

    private fun mapAntonymSenses(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "antonym_sense_id",
                nodes.simplifiedSenses,
                { id ->
                    SenseSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("antonym_sense_definition"))
                },
                "antonym_id",
                nodes.antonyms,
                { antonym, antonymSense ->
                    antonym.antonym = antonymSense
                })
    }

    private fun mapSynonymSenseEntries(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "synonym_sense_entry_id",
                nodes.simplifiedEntries,
                { id ->
                    entryLabel(record, id, "synonym_sense_entry")
                },
                "synonym_sense_id",
                nodes.simplifiedSenses,
                { synonymSense, entry ->
                    synonymSense.kashubianEntry = entry
                })
    }

    private fun mapAntonymSenseEntries(record: Record, nodes: SenseNodes) {
        record.mapAndAssignById(
                "antonym_sense_entry_id",
                nodes.simplifiedEntries,
                { id ->
                    entryLabel(record, id, "antonym_sense_entry")
                },
                "antonym_sense_id",
                nodes.simplifiedSenses,
                { antonymSense, entry ->
                    antonymSense.kashubianEntry = entry
                })
    }

    /**
     * A linked headword, labelled the way its own page labels it: the word and the two homograph
     * numbers that say which of the identically spelled entries it is (HOMOGRAPH_PLAN.md D7). The
     * alias prefix is which link this label was reached by, which is all differs between them.
     */
    private fun entryLabel(record: Record, id: Long, aliasPrefix: String) =
            KashubianEntrySimplifiedGraphQL(
                    id = id,
                    word = record.fetchValueOrNull("${aliasPrefix}_word", String::class.java),
                    homographNumber = record.fetchValueOrNull("${aliasPrefix}_homograph_number",
                            Int::class.java),
                    homographTotal = record.fetchValueOrNull("${aliasPrefix}_homograph_total",
                            Int::class.java))
}
