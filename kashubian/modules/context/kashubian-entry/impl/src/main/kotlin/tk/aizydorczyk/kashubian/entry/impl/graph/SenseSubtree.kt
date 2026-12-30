package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Field
import org.jooq.impl.DSL.field
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymSenseTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleExample
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.firstLinkedEntryIdOf
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomPhrasalVerb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextCriteriaRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.normalizedWordOfFirstLinkedEntry
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbProverb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteQuote
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyponyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyponymsForCriteria
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseHyperonymsForCriteria
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseOrigin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseUsedByEntries
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymSenseTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationLanguage
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedText
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationOfSenseJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationText
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordOfFirstLinkedEntry
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.DEFINITION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.NOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.SENSE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.SYNONYM
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.DEFINITION_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_NUMBER_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_TOTAL_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ID_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.LANGUAGE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_TEXT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ORIGIN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERBS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSE_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TEXT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATIONS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.USED_BY_ENTRIES_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FIELD
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition
import tk.aizydorczyk.kashubian.shared.graph.NodeJoin
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.on

/**
 * The sense subtree: every field of a `Sense` node — its text, its translations, its hierarchy, its
 * relations, the number of entries that mean it — written once and keyed by the path the node sits
 * at.
 *
 * Two queries read this subtree and must read the same thing: the sense query, which is rooted at
 * the sense, and the entry query, which reaches it through one of the entry's links
 * (`meanings/MeaningLink.sense`). What differs between them is only how the sense is reached —
 * nothing, or the link — so that is the one argument, and the aliases below the sense are the same
 * in both. That is deliberate: the generated SQL for one entry's senses and for a page of senses
 * reads alike, and a change to what a sense exposes cannot land in one query and not the other.
 *
 * A sense's facts are read from the sense itself, not through the link that reaches it: since
 * `V1_0_18__sense.sql` the definition, the origin and the hypernym edge live on the sense, so what
 * used to be a correlated subquery per fact (`originOfMeaning`, `meaningHyperonymIdOfMeaning`,
 * `hyperonymSenseJoinCondition`) is a plain column or a plain join now.
 */
internal object SenseSubtree {

    /**
     * The joins below a sense node, keyed by the field path that asks for each collection — the
     * same fully-qualified path a selected field is recognized by, ending at the field name: a
     * join is looked up by the selection that needs it, exactly as a column is. `sensePath` is
     * the path the sense node itself occupies, ending with its type name (`select/Sense`, or
     * `…​KashubianEntry.meanings/MeaningLink.sense/Sense`).
     */
    fun joinRelations(sensePath: String): Map<String, NodeJoin> = mapOf(
            // one row per target word and language (D4): joined, because that is what it is — a list
            // of rows. The paging is unaffected: `AllFinderBase` pages ids and reads these for them.
            "$sensePath$TRANSLATIONS_NODE" to
                    NodeJoin(translationTable(), translationOfSenseJoin().joinCondition,
                            translationId()),
            "$sensePath$HYPERONYM_NODE" to
                    NodeJoin(senseHyperonymTable(),
                            senseTable().HYPERONYM_ID.eq(senseHyperonymTable().ID),
                            senseHyperonymId()),
            // a sense is labelled by one entry: the one that lists it first (the label a chip points
            // at), reached through its links as one predicate, never as a join of every link
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    NodeJoin(senseHyperonymEntryTable(), senseHyperonymEntryJoinCondition(),
                            senseHyperonymEntryId()),
            "$sensePath$PROVERBS_NODE" to
                    NodeJoin(proverbTable(), proverbTable().SENSE_ID.eq(senseTable().ID), proverbId()),
            "$sensePath$QUOTES_NODE" to
                    NodeJoin(quoteTable(), quoteTable().SENSE_ID.eq(senseTable().ID), quoteId()),
            "$sensePath$EXAMPLES_NODE" to
                    NodeJoin(exampleTable(), exampleTable().SENSE_ID.eq(senseTable().ID), exampleId()),
            "$sensePath$IDIOMS_NODE" to
                    NodeJoin(idiomTable(), idiomTable().SENSE_ID.eq(senseTable().ID), idiomId()),
            "$sensePath$SYNONYMS_NODE" to
                    NodeJoin(synonymTable(), synonymTable().SENSE_ID.eq(senseTable().ID), synonymId()),
            "$sensePath$ANTONYMS_NODE" to
                    NodeJoin(antonymTable(), antonymTable().SENSE_ID.eq(senseTable().ID), antonymId()),
            // a synonym or an antonym is an edge between two senses; its far end is a sense too
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE" to
                    NodeJoin(synonymSenseTable(), synonymTable().SYNONYM_ID.eq(synonymSenseTable().ID),
                            synonymSenseId()),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE" to
                    NodeJoin(antonymSenseTable(), antonymTable().ANTONYM_ID.eq(antonymSenseTable().ID),
                            antonymSenseId()),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    NodeJoin(synonymSenseEntryTable(), synonymSenseEntryJoinCondition(),
                            synonymSenseEntryId()),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    NodeJoin(antonymSenseEntryTable(), antonymSenseEntryJoinCondition(),
                            antonymSenseEntryId()),
    )

    /** The columns of the same node, keyed by the path of each field. */
    fun columnRelations(sensePath: String): Map<String, Field<*>> = mapOf(
            "$sensePath$ID_FIELD" to senseId(),
            "$sensePath$ORIGIN_FIELD" to senseOrigin(),
            "$sensePath$USED_BY_ENTRIES_FIELD" to senseUsedByEntries(),
            "$sensePath$HYPERONYMS_FIELD" to senseHyperonyms(),
            "$sensePath$HYPONYMS_FIELD" to senseHyponyms(),
            "$sensePath$TRANSLATIONS_NODE$TRANSLATION_TYPE_PREFIX$ID_FIELD" to translationId(),
            "$sensePath$TRANSLATIONS_NODE$TRANSLATION_TYPE_PREFIX$LANGUAGE_FIELD" to translationLanguage(),
            "$sensePath$TRANSLATIONS_NODE$TRANSLATION_TYPE_PREFIX$TEXT_FIELD" to translationText(),
            "$sensePath$TRANSLATIONS_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_TEXT_FIELD" to
                    translationNormalizedText(),
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to senseHyperonymId(),
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    senseHyperonymEntryId(),
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    senseHyperonymEntryWord(),
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    senseHyperonymEntryHomographNumber(),
            "$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    senseHyperonymEntryHomographTotal(),
            "$sensePath$PROVERBS_NODE$PROVERB_TYPE_PREFIX$ID_FIELD" to proverbId(),
            "$sensePath$PROVERBS_NODE$PROVERB_TYPE_PREFIX$PROVERB_FIELD" to proverbProverb(),
            "$sensePath$QUOTES_NODE$QUOTE_TYPE_PREFIX$ID_FIELD" to quoteId(),
            "$sensePath$QUOTES_NODE$QUOTE_TYPE_PREFIX$QUOTE_FIELD" to quoteQuote(),
            "$sensePath$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$ID_FIELD" to exampleId(),
            "$sensePath$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$EXAMPLE_FIELD" to exampleExample(),
            "$sensePath$IDIOMS_NODE$IDIOM_TYPE_PREFIX$ID_FIELD" to idiomId(),
            "$sensePath$IDIOMS_NODE$IDIOM_TYPE_PREFIX$IDIOM_FIELD" to idiomPhrasalVerb(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$ID_FIELD" to synonymId(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ID_FIELD" to antonymId(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymSenseId(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymSenseId(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymSenseEntryId(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    synonymSenseEntryWord(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    synonymSenseEntryHomographNumber(),
            "$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    synonymSenseEntryHomographTotal(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymSenseEntryId(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    antonymSenseEntryWord(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    antonymSenseEntryHomographNumber(),
            "$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    antonymSenseEntryHomographTotal(),
    ) + definitionsAndNotes(sensePath)

    /**
     * The criteria of the same node: the paths a `SensesCriteriaExpression` walks, each with the
     * joins that reach it.
     *
     * `criteriaPath` is that expression's own path (`select` for a sense query,
     * `select.senses` under an entry), and `reachingSense` is how the query gets to the sense —
     * nothing for a query rooted at it, the entry's link for the other. A criterion joined below
     * the row being paged is answered as "some row matches": the count is of distinct ids and the
     * page is taken with `selectDistinct`, so a sense linked by three entries is still one sense.
     *
     * What is *not* here is `kashubianEntry` of the addressed sense itself: that means the entry
     * the query came from in one query and any entry linking the sense in the other, and each query
     * says which.
     */
    fun criteriaFields(criteriaPath: String,
        reachingSense: List<JoinTableWithCondition>): List<Pair<String, FieldWithJoins>> {
        val translationJoined = reachingSense + listOf(translationTable() on
                translationTable().SENSE_ID.eq(senseTable().ID))
        val hyperonymJoined = reachingSense + listOf(senseHyperonymJoin())
        val synonymJoined = reachingSense + listOf(synonymOfSenseJoin())
        val antonymJoined = reachingSense + listOf(antonymOfSenseJoin())
        val synonymTargetJoined = synonymJoined + listOf(synonymSenseJoin())
        val antonymTargetJoined = antonymJoined + listOf(antonymSenseJoin())
        return listOf(
                "$criteriaPath$ID_FIELD" to (senseTable().ID joinedBy reachingSense),
                "$criteriaPath$ORIGIN_FIELD" to (senseTable().ORIGIN joinedBy reachingSense),
                "$criteriaPath$HYPERONYMS_FIELD" to (senseHyperonymsForCriteria() joinedBy reachingSense),
                "$criteriaPath$HYPONYMS_FIELD" to (senseHyponymsForCriteria() joinedBy reachingSense),
                "$criteriaPath$TRANSLATION_NODE$ID_FIELD" to (translationTable().ID joinedBy translationJoined),
                "$criteriaPath$TRANSLATION_NODE$LANGUAGE_FIELD" to
                        (translationTable().LANGUAGE joinedBy translationJoined),
                "$criteriaPath$TRANSLATION_NODE$TEXT_FIELD" to (translationTable().TEXT joinedBy translationJoined),
                "$criteriaPath$TRANSLATION_NODE$NORMALIZED_TEXT_FIELD" to
                        (translationTable().NORMALIZED_TEXT joinedBy translationJoined),
                "$criteriaPath$HYPERONYM_NODE$ID_FIELD" to (senseHyperonymTable().ID joinedBy hyperonymJoined),
                "$criteriaPath$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(firstLinkedEntryIdOf(senseHyperonymTable().ID, "sense_hyperonym_link"))
                                joinedBy hyperonymJoined),
                "$criteriaPath$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfFirstLinkedEntry(senseHyperonymTable().ID, "sense_hyperonym_link")
                                joinedBy hyperonymJoined),
                "$criteriaPath$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfFirstLinkedEntry(senseHyperonymTable().ID, "sense_hyperonym_link")
                                joinedBy hyperonymJoined),
                "$criteriaPath$PROVERBS_NODE$ID_FIELD" to (proverbTable().ID joinedBy
                        reachingSense + listOf(proverbOfSenseJoin())),
                "$criteriaPath$PROVERBS_NODE$PROVERB_FIELD" to (proverbTable().PROVERB_ joinedBy
                        reachingSense + listOf(proverbOfSenseJoin())),
                "$criteriaPath$QUOTES_NODE$ID_FIELD" to (quoteTable().ID joinedBy
                        reachingSense + listOf(quoteOfSenseJoin())),
                "$criteriaPath$QUOTES_NODE$QUOTE_FIELD" to (quoteTable().QUOTE_ joinedBy
                        reachingSense + listOf(quoteOfSenseJoin())),
                "$criteriaPath$EXAMPLES_NODE$ID_FIELD" to (exampleTable().ID joinedBy
                        reachingSense + listOf(exampleOfSenseJoin())),
                "$criteriaPath$EXAMPLES_NODE$EXAMPLE_FIELD" to (exampleTable().EXAMPLE_ joinedBy
                        reachingSense + listOf(exampleOfSenseJoin())),
                "$criteriaPath$IDIOMS_NODE$ID_FIELD" to (idiomTable().ID joinedBy
                        reachingSense + listOf(idiomOfSenseJoin())),
                "$criteriaPath$IDIOMS_NODE$IDIOM_FIELD" to (idiomTable().IDIOM_ joinedBy
                        reachingSense + listOf(idiomOfSenseJoin())),
                "$criteriaPath$SYNONYMS_NODE$ID_FIELD" to (synonymTable().ID joinedBy synonymJoined),
                "$criteriaPath$SYNONYMS_NODE$SYNONYM_NODE$ID_FIELD" to
                        (synonymSenseTable().ID joinedBy synonymTargetJoined),
                "$criteriaPath$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(firstLinkedEntryIdOf(synonymSenseTable().ID, "synonym_sense_link"))
                                joinedBy synonymTargetJoined),
                "$criteriaPath$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfFirstLinkedEntry(synonymSenseTable().ID, "synonym_sense_link")
                                joinedBy synonymTargetJoined),
                "$criteriaPath$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfFirstLinkedEntry(synonymSenseTable().ID, "synonym_sense_link")
                                joinedBy synonymTargetJoined),
                "$criteriaPath$ANTONYMS_NODE$ID_FIELD" to (antonymTable().ID joinedBy antonymJoined),
                "$criteriaPath$ANTONYMS_NODE$ANTONYM_NODE$ID_FIELD" to
                        (antonymSenseTable().ID joinedBy antonymTargetJoined),
                "$criteriaPath$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(firstLinkedEntryIdOf(antonymSenseTable().ID, "antonym_sense_link"))
                                joinedBy antonymTargetJoined),
                "$criteriaPath$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfFirstLinkedEntry(antonymSenseTable().ID, "antonym_sense_link")
                                joinedBy antonymTargetJoined),
                "$criteriaPath$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfFirstLinkedEntry(antonymSenseTable().ID, "antonym_sense_link")
                                joinedBy antonymTargetJoined),
        ) + definitionsAndNotesCriteria(criteriaPath, reachingSense)
    }

    /** Every definition and note a sense node can be asked for, as the four language selections of
     *  the `LocalizedText` type: one line per text field, naming the path that reaches it, the
     *  alias its languages are read under, and the row that owns the text. A definition belongs to
     *  a sense; a note belongs to the relation row that carries it. */
    private fun definitionsAndNotes(sensePath: String): Map<String, Field<*>> =
            localizedTextRelations("$sensePath$DEFINITION_FIELD", "sense_definition", SENSE,
                    senseTable().ID, DEFINITION) +
                    localizedTextRelations("$sensePath$HYPERONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD",
                            "sense_hyperonym_definition", SENSE, senseHyperonymTable().ID, DEFINITION) +
                    localizedTextRelations("$sensePath$PROVERBS_NODE$PROVERB_TYPE_PREFIX$NOTE_FIELD",
                            "proverb_note", PROVERB, proverbTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$QUOTES_NODE$QUOTE_TYPE_PREFIX$NOTE_FIELD",
                            "quote_note", QUOTE, quoteTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$NOTE_FIELD",
                            "example_note", EXAMPLE, exampleTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$IDIOMS_NODE$IDIOM_TYPE_PREFIX$NOTE_FIELD",
                            "idiom_note", IDIOM, idiomTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$NOTE_FIELD",
                            "synonym_note", SYNONYM, synonymTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$NOTE_FIELD",
                            "antonym_note", ANTONYM, antonymTable().ID, NOTE) +
                    localizedTextRelations("$sensePath$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD",
                            "synonym_sense_definition", SENSE, synonymSenseTable().ID, DEFINITION) +
                    localizedTextRelations("$sensePath$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$SENSE_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD",
                            "antonym_sense_definition", SENSE, antonymSenseTable().ID, DEFINITION)

    private fun definitionsAndNotesCriteria(criteriaPath: String,
        reachingSense: List<JoinTableWithCondition>): List<Pair<String, FieldWithJoins>> {
        val hyperonymJoined = reachingSense + listOf(senseHyperonymJoin())
        val synonymJoined = reachingSense + listOf(synonymOfSenseJoin())
        val antonymJoined = reachingSense + listOf(antonymOfSenseJoin())
        return localizedTextCriteriaRelations("$criteriaPath$DEFINITION_FIELD", SENSE,
                senseTable().ID, DEFINITION, reachingSense) +
                localizedTextCriteriaRelations("$criteriaPath$HYPERONYM_NODE$DEFINITION_FIELD", SENSE,
                        senseHyperonymTable().ID, DEFINITION, hyperonymJoined) +
                localizedTextCriteriaRelations("$criteriaPath$PROVERBS_NODE$NOTE_FIELD", PROVERB,
                        proverbTable().ID, NOTE, reachingSense + listOf(proverbOfSenseJoin())) +
                localizedTextCriteriaRelations("$criteriaPath$QUOTES_NODE$NOTE_FIELD", QUOTE,
                        quoteTable().ID, NOTE, reachingSense + listOf(quoteOfSenseJoin())) +
                localizedTextCriteriaRelations("$criteriaPath$EXAMPLES_NODE$NOTE_FIELD", EXAMPLE,
                        exampleTable().ID, NOTE, reachingSense + listOf(exampleOfSenseJoin())) +
                localizedTextCriteriaRelations("$criteriaPath$IDIOMS_NODE$NOTE_FIELD", IDIOM,
                        idiomTable().ID, NOTE, reachingSense + listOf(idiomOfSenseJoin())) +
                localizedTextCriteriaRelations("$criteriaPath$SYNONYMS_NODE$NOTE_FIELD", SYNONYM,
                        synonymTable().ID, NOTE, synonymJoined) +
                localizedTextCriteriaRelations("$criteriaPath$ANTONYMS_NODE$NOTE_FIELD", ANTONYM,
                        antonymTable().ID, NOTE, antonymJoined) +
                localizedTextCriteriaRelations("$criteriaPath$SYNONYMS_NODE$SYNONYM_NODE$DEFINITION_FIELD",
                        SENSE, synonymSenseTable().ID, DEFINITION,
                        synonymJoined + listOf(synonymSenseJoin())) +
                localizedTextCriteriaRelations("$criteriaPath$ANTONYMS_NODE$ANTONYM_NODE$DEFINITION_FIELD",
                        SENSE, antonymSenseTable().ID, DEFINITION,
                        antonymJoined + listOf(antonymSenseJoin()))
    }
}
