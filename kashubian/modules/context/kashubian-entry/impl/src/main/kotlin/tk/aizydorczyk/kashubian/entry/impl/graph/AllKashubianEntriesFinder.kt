package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.QueryPart
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.KashubianEntryCriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.page.KashubianEntriesPaged
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryGraphQLMapper
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryTable
import tk.aizydorczyk.kashubian.shared.graph.AllFinderBase
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ALL_FIELD_TO_COLUMN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ALL_FIELD_TO_JOIN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ALL_NODE_ID_COLUMNS

@Component
internal class AllKashubianEntriesFinder(override val dsl: DSLContext) :
    AllFinderBase<KashubianEntryGraphQL>(dsl, KashubianEntryGraphQLMapper()) {
    fun findAllKashubianEntries(where: KashubianEntryCriteriaExpression?,
        selectedFields: MutableList<SelectedField>,
        page: PageCriteria?): KashubianEntriesPaged =
        findAll(KashubianEntryCriteriaExpression::class, where, selectedFields, page)
            .let(::KashubianEntriesPaged)

    override fun idFieldWithAlias() = entryId()

    override fun fieldToJoinRelations() = FIND_ALL_FIELD_TO_JOIN_RELATIONS

    override fun idField(): Field<Long> =
        table().ID

    override fun table() = entryTable()

    override fun fieldToColumnRelations() = FIND_ALL_FIELD_TO_COLUMN_RELATIONS
    override fun nodeIdColumns() = FIND_ALL_NODE_ID_COLUMNS

    override fun relationsWithJoin(): Map<String, Pair<QueryPart, List<JoinTableWithCondition>>> =
        CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN

    override fun pageTypeName() = KashubianEntriesPaged::class.simpleName!!
}