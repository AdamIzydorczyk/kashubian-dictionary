package tk.aizydorczyk.kashubian.entry.impl.graph

import tk.aizydorczyk.kashubian.shared.fieldPath
import tk.aizydorczyk.kashubian.shared.fieldWithJoins
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.on
import org.jooq.Field
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.hyperonymSenseJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextCriteriaRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymIdOfMeaning
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.normalizedWordOfSenseEntry
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.originOfMeaning
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseEntryIdOf
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryJoinCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordOfSenseEntry
import org.jooq.impl.DSL.field
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.DEFINITION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.NOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.SENSE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.SYNONYM
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition
import org.jooq.QueryPart
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleExample
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomPhrasalVerb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymsWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyponyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyponymsWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningOrigin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbProverb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteQuote
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationEnglish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationGerman
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationLanguageJoin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationLanguageTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedEnglish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedGerman
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedUkrainian
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationPolish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationPolishNormalizedWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationUkrainian
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.DEFINITION_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ENGLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.GERMAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ID_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANINGS_PAGED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANING_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANING_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_ENGLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_GERMAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_POLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_UKRAINIAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ORIGIN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.POLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERBS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SELECT_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.UKRAINIAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FIELD

/**
 * The meaning query reads its rows through the pair `V1_0_18__sense.sql` made: the `meaning`
 * link is the row the collection pages by (its id is the meaning id the contract has always
 * answered with), the sense it points at is where its text, origin, hypernym and relations
 * live. Every hop is stated against the link: the relation tables by their `sense_id`, the
 * sense's own columns as one correlated subquery — the no-join shape that keeps a paged list
 * from multiplying — and the two ends that reach another *meaning* (hypernym, synonym,
 * antonym target) through the sense those edges point at.
 */
object MeaningQueryRelations {
    // no `translation` join: one sense has one row per target word now, and the graph still answers
    // one string per language, so the node is read through the correlated subqueries of
    // GraphQLColumnsAndTables - the shape that keeps a page from being named once per word
    internal val FIND_ALL_FIELD_TO_JOIN_RELATIONS = mapOf(
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYM_NODE" to
                    Triple(meaningHyperonymTable(),
                            hyperonymSenseJoinCondition(),
                            meaningHyperonymId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(meaningHyperonymEntryTable(),
                            meaningHyperonymEntryJoinCondition(),
                            meaningHyperonymEntryId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$PROVERBS_NODE" to
                    Triple(proverbTable(),
                            meaningTable().SENSE_ID.eq(proverbTable().SENSE_ID),
                            proverbId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$QUOTES_NODE" to
                    Triple(quoteTable(),
                            meaningTable().SENSE_ID.eq(quoteTable().SENSE_ID),
                            quoteId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$EXAMPLES_NODE" to
                    Triple(exampleTable(),
                            meaningTable().SENSE_ID.eq(exampleTable().SENSE_ID),
                            exampleId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$IDIOMS_NODE" to
                    Triple(idiomTable(),
                            meaningTable().SENSE_ID.eq(idiomTable().SENSE_ID),
                            idiomId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE" to
                    Triple(synonymTable(),
                            meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID),
                            synonymId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE" to
                    Triple(antonymTable(),
                            meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID),
                            antonymId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE" to
                    Triple(synonymMeaningTable(),
                            synonymTable().SYNONYM_ID.eq(synonymMeaningTable().ID),
                            synonymMeaningId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE" to
                    Triple(antonymMeaningTable(),
                            antonymTable().ANTONYM_ID.eq(antonymMeaningTable().ID),
                            antonymMeaningId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(synonymMeaningEntryTable(),
                            synonymMeaningEntryJoinCondition(),
                            synonymMeaningEntryId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(antonymMeaningEntryTable(),
                            antonymMeaningEntryJoinCondition(),
                            antonymMeaningEntryId()),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(meaningEntryTable(),
                            meaningTable().ENTRY_ID.eq(meaningEntryTable().ID),
                            meaningEntryId())
    )

    internal val FIND_ONE_FIELD_TO_JOIN_RELATIONS = FIND_ALL_FIELD_TO_JOIN_RELATIONS.mapKeys {
        it.key.removePrefix("$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    internal val FIND_ALL_FIELD_TO_COLUMN_RELATIONS = mapOf(
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ID_FIELD" to
                    meaningId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ORIGIN_FIELD" to
                    meaningOrigin(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    meaningHyperonymId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYM_NODE$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    meaningHyperonymEntryId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    meaningHyperonymEntryWord(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPERONYMS_FIELD" to
                    meaningHyperonymsWithAlias(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$HYPONYMS_FIELD" to
                    meaningHyponymsWithAlias(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$ID_FIELD" to
                    translationId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$POLISH_FIELD" to
                    translationPolish(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_POLISH_FIELD" to
                    translationPolishNormalizedWord(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$ENGLISH_FIELD" to
                    translationEnglish(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_ENGLISH_FIELD" to
                    translationNormalizedEnglish(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$GERMAN_FIELD" to
                    translationGerman(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_GERMAN_FIELD" to
                    translationNormalizedGerman(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$UKRAINIAN_FIELD" to
                    translationUkrainian(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_UKRAINIAN_FIELD" to
                    translationNormalizedUkrainian(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$PROVERBS_NODE$PROVERB_TYPE_PREFIX$ID_FIELD" to
                    proverbId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$PROVERBS_NODE$PROVERB_TYPE_PREFIX$PROVERB_FIELD" to
                    proverbProverb(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$QUOTES_NODE$QUOTE_TYPE_PREFIX$ID_FIELD" to
                    quoteId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$QUOTES_NODE$QUOTE_TYPE_PREFIX$QUOTE_FIELD" to
                    quoteQuote(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$ID_FIELD" to
                    exampleId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$EXAMPLE_FIELD" to
                    exampleExample(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$IDIOMS_NODE$IDIOM_TYPE_PREFIX$ID_FIELD" to
                    idiomId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$IDIOMS_NODE$IDIOM_TYPE_PREFIX$IDIOM_FIELD" to
                    idiomPhrasalVerb(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$ID_FIELD" to
                    synonymId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ID_FIELD" to
                    antonymId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymMeaningId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymMeaningId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymMeaningEntryId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    synonymMeaningEntryWord(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymMeaningEntryId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    antonymMeaningEntryWord(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    meaningEntryId(),
            "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    meaningEntryWord()
    ) + localizedTextColumns()

    internal val FIND_ONE_FIELD_TO_COLUMN_RELATIONS = FIND_ALL_FIELD_TO_COLUMN_RELATIONS.mapKeys {
        it.key.removePrefix("$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    /**
     * `translation` is the one node read through correlated subqueries rather than a join (see the
     * note above `FIND_ALL_FIELD_TO_JOIN_RELATIONS`), so no join carries its id — and the id is
     * what its mapper recognizes the node by. Keyed by the node's path, so naming any field of the
     * node selects the id too; `FinderBase.nodeIdColumns` says why.
     */
    internal val FIND_ALL_NODE_ID_COLUMNS = mapOf(
            ("$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX$TRANSLATION_NODE" +
                    "$TRANSLATION_TYPE_PREFIX") to translationId()
    )

    internal val FIND_ONE_NODE_ID_COLUMNS = FIND_ALL_NODE_ID_COLUMNS.mapKeys {
        it.key.removePrefix("$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    private val CRITERIA_FIELDS: List<Pair<String, FieldWithJoins>> =
        listOf(
                "$SELECT_PREFIX$ID_FIELD" to (meaningTable().ID joinedBy
                        emptyList()),
                "$SELECT_PREFIX$ORIGIN_FIELD" to (originOfMeaning() joinedBy
                        emptyList()),
                "$SELECT_PREFIX$HYPERONYM_NODE$ID_FIELD" to (meaningHyperonymIdOfMeaning() joinedBy
                        emptyList()),
                "$SELECT_PREFIX$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(senseEntryIdOf(meaningHyperonymIdOfMeaning(), "meaning_hyperonym_link")) joinedBy
                                emptyList()),
                "$SELECT_PREFIX$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfSenseEntry(meaningHyperonymIdOfMeaning(), "meaning_hyperonym_link") joinedBy
                                emptyList()),
                "$SELECT_PREFIX$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfSenseEntry(meaningHyperonymIdOfMeaning(), "meaning_hyperonym_link") joinedBy
                                emptyList()),
                "$SELECT_PREFIX$HYPERONYMS_FIELD" to (meaningHyperonyms() joinedBy emptyList()),
                "$SELECT_PREFIX$HYPONYMS_FIELD" to (meaningHyponyms() joinedBy emptyList()),
                "$SELECT_PREFIX$SYNONYMS_NODE$ID_FIELD" to (synonymTable().ID joinedBy
                        listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID))),
                "$SELECT_PREFIX$SYNONYMS_NODE$SYNONYM_NODE$ID_FIELD" to (synonymMeaningTable().ID joinedBy
                        listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID),
                                synonymMeaningTable() on synonymTable().SYNONYM_ID.eq(synonymMeaningTable().ID))),
                "$SELECT_PREFIX$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(senseEntryIdOf(synonymTable().SYNONYM_ID, "synonym_meaning_link")) joinedBy
                                listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID))),
                "$SELECT_PREFIX$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfSenseEntry(synonymTable().SYNONYM_ID, "synonym_meaning_link") joinedBy
                                listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID))),
                "$SELECT_PREFIX$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfSenseEntry(synonymTable().SYNONYM_ID, "synonym_meaning_link") joinedBy
                                listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID))),
                "$SELECT_PREFIX$PROVERBS_NODE$ID_FIELD" to (proverbTable().ID joinedBy
                        listOf(proverbTable() on meaningTable().SENSE_ID.eq(proverbTable().SENSE_ID))),
                "$SELECT_PREFIX$PROVERBS_NODE$PROVERB_FIELD" to (proverbTable().PROVERB_ joinedBy
                        listOf(proverbTable() on meaningTable().SENSE_ID.eq(proverbTable().SENSE_ID))),
                // a translation criterion reaches the rows of the language its field names; the id
                // of a translation is still the id of the sense it belongs to, so it is asked of the
                // sense through any of its rows
                "$SELECT_PREFIX$TRANSLATION_NODE$ID_FIELD" to (translationTable().SENSE_ID joinedBy
                        listOf(translationTable() on
                                meaningTable().SENSE_ID.eq(translationTable().SENSE_ID))),
                "$SELECT_PREFIX$TRANSLATION_NODE$POLISH_FIELD" to (translationLanguageTable(DictionaryTextLanguage.POLISH).TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.POLISH))),
                "$SELECT_PREFIX$TRANSLATION_NODE$NORMALIZED_POLISH_FIELD" to (translationLanguageTable(DictionaryTextLanguage.POLISH).NORMALIZED_TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.POLISH))),
                "$SELECT_PREFIX$TRANSLATION_NODE$ENGLISH_FIELD" to (translationLanguageTable(DictionaryTextLanguage.ENGLISH).TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.ENGLISH))),
                "$SELECT_PREFIX$TRANSLATION_NODE$NORMALIZED_ENGLISH_FIELD" to (translationLanguageTable(DictionaryTextLanguage.ENGLISH).NORMALIZED_TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.ENGLISH))),
                "$SELECT_PREFIX$TRANSLATION_NODE$GERMAN_FIELD" to (translationLanguageTable(DictionaryTextLanguage.GERMAN).TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.GERMAN))),
                "$SELECT_PREFIX$TRANSLATION_NODE$NORMALIZED_GERMAN_FIELD" to (translationLanguageTable(DictionaryTextLanguage.GERMAN).NORMALIZED_TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.GERMAN))),
                "$SELECT_PREFIX$TRANSLATION_NODE$UKRAINIAN_FIELD" to (translationLanguageTable(DictionaryTextLanguage.UKRAINIAN).TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.UKRAINIAN))),
                "$SELECT_PREFIX$TRANSLATION_NODE$NORMALIZED_UKRAINIAN_FIELD" to (translationLanguageTable(DictionaryTextLanguage.UKRAINIAN).NORMALIZED_TEXT joinedBy
                        listOf(translationLanguageJoin(DictionaryTextLanguage.UKRAINIAN))),
                "$SELECT_PREFIX$QUOTES_NODE$ID_FIELD" to (quoteTable().ID joinedBy
                        listOf(quoteTable() on meaningTable().SENSE_ID.eq(quoteTable().SENSE_ID))),
                "$SELECT_PREFIX$QUOTES_NODE$QUOTE_FIELD" to (quoteTable().QUOTE_ joinedBy
                        listOf(quoteTable() on meaningTable().SENSE_ID.eq(quoteTable().SENSE_ID))),
                "$SELECT_PREFIX$ANTONYMS_NODE$ID_FIELD" to (antonymTable().ID joinedBy
                        listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID))),
                "$SELECT_PREFIX$ANTONYMS_NODE$ANTONYM_NODE$ID_FIELD" to (antonymMeaningTable().ID joinedBy
                        listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID),
                                antonymMeaningTable() on antonymTable().ANTONYM_ID.eq(antonymMeaningTable().ID))),
                "$SELECT_PREFIX$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                        (field(senseEntryIdOf(antonymTable().ANTONYM_ID, "antonym_meaning_link")) joinedBy
                                listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID))),
                "$SELECT_PREFIX$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                        (wordOfSenseEntry(antonymTable().ANTONYM_ID, "antonym_meaning_link") joinedBy
                                listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID))),
                "$SELECT_PREFIX$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                        (normalizedWordOfSenseEntry(antonymTable().ANTONYM_ID, "antonym_meaning_link") joinedBy
                                listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID))),
                "$SELECT_PREFIX$EXAMPLES_NODE$ID_FIELD" to (exampleTable().ID joinedBy
                        listOf(exampleTable() on meaningTable().SENSE_ID.eq(exampleTable().SENSE_ID))),
                "$SELECT_PREFIX$EXAMPLES_NODE$EXAMPLE_FIELD" to (exampleTable().EXAMPLE_ joinedBy
                        listOf(exampleTable() on meaningTable().SENSE_ID.eq(exampleTable().SENSE_ID))),
                "$SELECT_PREFIX$IDIOMS_NODE$ID_FIELD" to (idiomTable().ID joinedBy
                        listOf(idiomTable() on meaningTable().SENSE_ID.eq(idiomTable().SENSE_ID))),
                "$SELECT_PREFIX$IDIOMS_NODE$IDIOM_FIELD" to (idiomTable().IDIOM_ joinedBy
                        listOf(idiomTable() on meaningTable().SENSE_ID.eq(idiomTable().SENSE_ID))),
                "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$ID_FIELD" to (meaningEntryTable().ID joinedBy
                        listOf(meaningEntryTable() on meaningTable().ENTRY_ID.eq(meaningEntryTable().ID))),
                "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to (meaningEntryTable().WORD joinedBy
                        listOf(meaningEntryTable() on meaningTable().ENTRY_ID.eq(meaningEntryTable().ID))),
                "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to (meaningEntryTable().NORMALIZED_WORD joinedBy
                        listOf(meaningEntryTable() on meaningTable().ENTRY_ID.eq(meaningEntryTable().ID)))
        ) + localizedTextCriteriaFields()

    val CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN: Map<String, Pair<QueryPart, List<JoinTableWithCondition>>> =
        CRITERIA_FIELDS.map { criteriaAndField ->
            listOf(".EQ", "._LIKE", ".LIKE", ".BY_NORMALIZED", ".BY_JSON").map {
                criteriaAndField.fieldPath() + it to
                        (criteriaAndField.fieldWithJoins().field to criteriaAndField.fieldWithJoins().joins)
            }
        }.flatten().associate { it.first to it.second }


    /**
     * Every note and definition the meaning query can be asked for, as the four language
     * selections of the `LocalizedText` type — the same set the entry query reads, reached from
     * the meaning's sense instead of from the meaning row itself.
     */
    private fun localizedTextColumns(): Map<String, Field<*>> {
        val meaning = "$MEANINGS_PAGED_TYPE_PREFIX$SELECT_PREFIX$MEANING_TYPE_PREFIX"
        return localizedTextRelations("$meaning$DEFINITION_FIELD", "meaning_definition", SENSE, meaningTable().SENSE_ID, DEFINITION) +
                localizedTextRelations("$meaning$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "meaning_hyperonym_definition", SENSE, meaningHyperonymTable().ID, DEFINITION) +
                localizedTextRelations("$meaning$PROVERBS_NODE$PROVERB_TYPE_PREFIX$NOTE_FIELD", "proverb_note", PROVERB, proverbTable().ID, NOTE) +
                localizedTextRelations("$meaning$QUOTES_NODE$QUOTE_TYPE_PREFIX$NOTE_FIELD", "quote_note", QUOTE, quoteTable().ID, NOTE) +
                localizedTextRelations("$meaning$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$NOTE_FIELD", "example_note", EXAMPLE, exampleTable().ID, NOTE) +
                localizedTextRelations("$meaning$IDIOMS_NODE$IDIOM_TYPE_PREFIX$NOTE_FIELD", "idiom_note", IDIOM, idiomTable().ID, NOTE) +
                localizedTextRelations("$meaning$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$NOTE_FIELD", "synonym_note", SYNONYM, synonymTable().ID, NOTE) +
                localizedTextRelations("$meaning$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$NOTE_FIELD", "antonym_note", ANTONYM, antonymTable().ID, NOTE) +
                localizedTextRelations("$meaning$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "synonym_meaning_definition", SENSE, synonymMeaningTable().ID, DEFINITION) +
                localizedTextRelations("$meaning$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "antonym_meaning_definition", SENSE, antonymMeaningTable().ID, DEFINITION)
    }

    private fun localizedTextCriteriaFields(): List<Pair<String, FieldWithJoins>> {
        val hyperonymJoined = listOf(meaningHyperonymTable() on hyperonymSenseJoinCondition())
        val synonymJoined = listOf(synonymTable() on meaningTable().SENSE_ID.eq(synonymTable().SENSE_ID))
        val antonymJoined = listOf(antonymTable() on meaningTable().SENSE_ID.eq(antonymTable().SENSE_ID))
        return localizedTextCriteriaRelations("$SELECT_PREFIX$DEFINITION_FIELD", SENSE, meaningTable().SENSE_ID, DEFINITION, emptyList()) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$HYPERONYM_NODE$DEFINITION_FIELD", SENSE, meaningHyperonymTable().ID, DEFINITION, hyperonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$SYNONYMS_NODE$NOTE_FIELD", SYNONYM, synonymTable().ID, NOTE, synonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$ANTONYMS_NODE$NOTE_FIELD", ANTONYM, antonymTable().ID, NOTE, antonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$PROVERBS_NODE$NOTE_FIELD", PROVERB, proverbTable().ID, NOTE,
                        listOf(proverbTable() on meaningTable().SENSE_ID.eq(proverbTable().SENSE_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$QUOTES_NODE$NOTE_FIELD", QUOTE, quoteTable().ID, NOTE,
                        listOf(quoteTable() on meaningTable().SENSE_ID.eq(quoteTable().SENSE_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$EXAMPLES_NODE$NOTE_FIELD", EXAMPLE, exampleTable().ID, NOTE,
                        listOf(exampleTable() on meaningTable().SENSE_ID.eq(exampleTable().SENSE_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$IDIOMS_NODE$NOTE_FIELD", IDIOM, idiomTable().ID, NOTE,
                        listOf(idiomTable() on meaningTable().SENSE_ID.eq(idiomTable().SENSE_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$SYNONYMS_NODE$SYNONYM_NODE$DEFINITION_FIELD", SENSE, synonymMeaningTable().ID, DEFINITION,
                        synonymJoined + listOf(synonymMeaningTable() on synonymTable().SYNONYM_ID.eq(synonymMeaningTable().ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$ANTONYMS_NODE$ANTONYM_NODE$DEFINITION_FIELD", SENSE, antonymMeaningTable().ID, DEFINITION,
                        antonymJoined + listOf(antonymMeaningTable() on antonymTable().ANTONYM_ID.eq(antonymMeaningTable().ID)))
    }

}
