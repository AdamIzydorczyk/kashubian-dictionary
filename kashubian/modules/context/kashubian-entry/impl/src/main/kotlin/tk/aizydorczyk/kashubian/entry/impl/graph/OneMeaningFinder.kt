package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.Meaning
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningGraphQL
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningGraphQLMapper
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningTable
import tk.aizydorczyk.kashubian.shared.graph.OneFinderBase
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ONE_FIELD_TO_COLUMN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ONE_FIELD_TO_JOIN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.MeaningQueryRelations.FIND_ONE_NODE_ID_COLUMNS
@Component
internal class OneMeaningFinder(override val dsl: DSLContext)
    : OneFinderBase<MeaningGraphQL>(dsl, MeaningGraphQLMapper()) {
    fun findOneMeaning(selectedFields: List<SelectedField>, id: Long): MeaningGraphQL? = findOne(selectedFields, id)
    override fun idField(): Field<Long> = meaningTable().ID
    override fun idFieldWithAlias(): Field<Long> = meaningId()
    override fun table(): Meaning = meaningTable()
    override fun fieldToJoinRelations() = FIND_ONE_FIELD_TO_JOIN_RELATIONS
    override fun fieldToColumnRelations(): Map<String, Field<*>> = FIND_ONE_FIELD_TO_COLUMN_RELATIONS
    override fun nodeIdColumns() = FIND_ONE_NODE_ID_COLUMNS
}