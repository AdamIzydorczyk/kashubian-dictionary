package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.DataFetchingEnvironment
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.graphql.data.method.annotation.Argument
import org.springframework.graphql.data.method.annotation.QueryMapping
import org.springframework.stereotype.Controller
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.KashubianEntryCriteriaExpression
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.MeaningsCriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormSlotGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.page.KashubianEntriesPaged
import tk.aizydorczyk.kashubian.entry.out.graph.page.MeaningsPaged
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.entry.impl.graph.AllKashubianEntriesFinder
import tk.aizydorczyk.kashubian.entry.impl.graph.OneKashubianEntryFinder
import tk.aizydorczyk.kashubian.entry.impl.graph.AllMeaningsFinder
import tk.aizydorczyk.kashubian.entry.impl.graph.OneMeaningFinder

@Controller
internal class GraphQLQueries(
    val oneKashubianEntryFinder: OneKashubianEntryFinder,
    val allKashubianEntriesFinder: AllKashubianEntriesFinder,
    val oneMeaningFinder: OneMeaningFinder,
    val allMeaningsFinder: AllMeaningsFinder,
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

    @QueryMapping
    fun findMeaning(@Argument("id") id: Long,
        env: DataFetchingEnvironment): MeaningGraphQL? {
        val selectedFields = env.selectionSet.fields
        logger.info("Meaning searching by id: $id with fields: $selectedFields")
        return oneMeaningFinder.findOneMeaning(selectedFields, id)
    }

    @QueryMapping
    fun findAllMeanings(
        @Argument("page") page: PageCriteria?,
        @Argument("where") where: MeaningsCriteriaExpression?,
        env: DataFetchingEnvironment): MeaningsPaged {
        val selectedFields = env.selectionSet.fields
        logger.info("Meanings searching by criteria: $where with page: $page and fields: $selectedFields")
        return allMeaningsFinder.findAllMeanings(where, selectedFields, page)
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