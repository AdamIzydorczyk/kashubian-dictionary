package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.MeaningsCriteriaExpression
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.page.MeaningsPaged
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningGraphQLMapper
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningTable
import tk.aizydorczyk.kashubian.shared.graph.AllFinderBase
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ALL_FIELD_TO_COLUMN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ALL_FIELD_TO_JOIN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ALL_NODE_ID_COLUMNS

@Component
internal class AllMeaningsFinder(override val dsl: DSLContext) :
    AllFinderBase<MeaningGraphQL>(dsl, MeaningGraphQLMapper()) {
    fun findAllMeanings(where: MeaningsCriteriaExpression?,
        selectedFields: MutableList<SelectedField>,
        page: PageCriteria?): MeaningsPaged = findAll(MeaningsCriteriaExpression::class, where, selectedFields, page)
        .let(::MeaningsPaged)

    override fun idFieldWithAlias() = meaningId()

    override fun fieldToJoinRelations() = FIND_ALL_FIELD_TO_JOIN_RELATIONS

    override fun idField(): Field<Long> = table().ID

    override fun table() = meaningTable()

    override fun fieldToColumnRelations() = FIND_ALL_FIELD_TO_COLUMN_RELATIONS
    override fun nodeIdColumns() = FIND_ALL_NODE_ID_COLUMNS

    override fun relationsWithJoin() = CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN

    override fun pageTypeName() = MeaningsPaged::class.simpleName!!
}
