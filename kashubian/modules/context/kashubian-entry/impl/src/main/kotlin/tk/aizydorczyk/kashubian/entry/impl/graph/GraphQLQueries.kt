package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.DataFetchingEnvironment
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.graphql.data.method.annotation.Argument
import org.springframework.graphql.data.method.annotation.QueryMapping
import org.springframework.stereotype.Controller
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.KashubianEntryCriteriaExpression
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.SensesCriteriaExpression
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.TranslationCriteriaExpression
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormSlotGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.page.KashubianEntriesPaged
import tk.aizydorczyk.kashubian.entry.out.graph.page.SensesPaged
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.shared.graph.criteria.NormalizedCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria
import tk.aizydorczyk.kashubian.shared.graph.criteria.StringCriteria

/**
 * The queries of the dictionary: words (entries), meanings (senses), the words that stand for a
 * meaning, and the vocabulary of an inflection.
 *
 * `findEntriesByTranslation` is the one search a reader starts with, so it is a query of its own
 * rather than a recipe a client assembles — and what it assembles is the criteria path that reads
 * `translation_language_normalized_text_index`, the index built with `text_pattern_ops` for exactly
 * this prefix match (V1_0_20).
 */
@Controller
internal class GraphQLQueries(
    val oneKashubianEntryFinder: OneKashubianEntryFinder,
    val allKashubianEntriesFinder: AllKashubianEntriesFinder,
    val oneSenseFinder: OneSenseFinder,
    val allSensesFinder: AllSensesFinder,
    val formSlotsFinder: FormSlotsFinder) {

    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    @QueryMapping
    fun findKashubianEntry(@Argument("id") id: Long,
        env: DataFetchingEnvironment): KashubianEntryGraphQL? {
        val selectedFields = env.selectionSet.fields
        logger.info("Entry searching by id: $id with fields: $selectedFields")
        return oneKashubianEntryFinder.findOneKashubianEntry(selectedFields, id)
    }

    @QueryMapping
    fun findAllKashubianEntries(
        @Argument("page") page: PageCriteria?,
        @Argument("where") where: KashubianEntryCriteriaExpression?,
        env: DataFetchingEnvironment): KashubianEntriesPaged {
        val selectedFields = env.selectionSet.fields
        logger.info("Entries searching by criteria: $where with page: $page and fields: $selectedFields")
        return allKashubianEntriesFinder.findAllKashubianEntries(where, selectedFields, page)
    }

    /**
     * The reverse dictionary (D9): the entries whose sense is translated by `text`, in `language`.
     *
     * It asks the entry query, not the sense query, for two reasons that are both measurements. A
     * reader is shown words, so a page of this is a page of entries; and reading the same pairs
     * from the meaning side is what did not answer at all on production data for a common word
     * (dictionary-fe, measured 2026-12-29). `language` is the code the row and the index speak, and
     * naming it is what makes the search read that index instead of the table.
     */
    @QueryMapping
    fun findEntriesByTranslation(
        @Argument("page") page: PageCriteria?,
        @Argument("language") language: String,
        @Argument("text") text: String,
        env: DataFetchingEnvironment): KashubianEntriesPaged {
        val selectedFields = env.selectionSet.fields
        logger.info("Entries by translation in $language: $text with page: $page and fields: $selectedFields")
        return allKashubianEntriesFinder.findAllKashubianEntries(
                KashubianEntryCriteriaExpression(
                        id = null,
                        note = null,
                        word = null,
                        bases = null,
                        derivatives = null,
                        normalizedWord = null,
                        wordForms = null,
                        priority = null,
                        soundFile = null,
                        others = null,
                        senses = SensesCriteriaExpression(
                                id = null,
                                origin = null,
                                definition = null,
                                translation = TranslationCriteriaExpression(
                                        id = null,
                                        language = StringCriteria(EQ = language, EQ_IGNORE_CASE = null, LIKE = null, _LIKE = null),
                                        text = null,
                                        normalizedText = NormalizedCriteria(BY_NORMALIZED = text)),
                                hyperonym = null,
                                hyperonyms = null,
                                hyponyms = null,
                                synonyms = null,
                                proverbs = null,
                                quotes = null,
                                antonyms = null,
                                examples = null,
                                idioms = null,
                                kashubianEntry = null)),
                selectedFields, page)
    }

    @QueryMapping
    fun findSense(@Argument("id") id: Long,
        env: DataFetchingEnvironment): SenseGraphQL? {
        val selectedFields = env.selectionSet.fields
        logger.info("Sense searching by id: $id with fields: $selectedFields")
        return oneSenseFinder.findOneSense(selectedFields, id)
    }

    @QueryMapping
    fun findAllSenses(
        @Argument("page") page: PageCriteria?,
        @Argument("where") where: SensesCriteriaExpression?,
        env: DataFetchingEnvironment): SensesPaged {
        val selectedFields = env.selectionSet.fields
        logger.info("Senses searching by criteria: $where with page: $page and fields: $selectedFields")
        return allSensesFinder.findAllSenses(where, selectedFields, page)
    }

    /**
     * The vocabulary of a part of speech (VARIATION_PLAN.md D3). No selection set is consulted: a
     * client that asks for the vocabulary of a part of speech needs all four columns of it to render
     * anything — which slot, what it is called, whether it holds a value or groups values, and where
     * it stands.
     */
    @QueryMapping
    fun findFormSlots(@Argument("subType") subType: PartOfSpeechSubType?): List<WordFormSlotGraphQL> {
        logger.info("Form slots of: $subType")
        return formSlotsFinder.findFormSlots(subType?.name)
    }
}
