package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.impl.TableImpl
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryGraphQLMapper
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryTable
import tk.aizydorczyk.kashubian.shared.graph.OneFinderBase
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ONE_FIELD_TO_COLUMN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ONE_FIELD_TO_JOIN_RELATIONS
import tk.aizydorczyk.kashubian.entry.impl.graph.KashubianEntryQueryRelations.FIND_ONE_NODE_ID_COLUMNS

@Component
internal class OneKashubianEntryFinder(override val dsl: DSLContext) :
    OneFinderBase<KashubianEntryGraphQL>(dsl, KashubianEntryGraphQLMapper()) {

    fun findOneKashubianEntry(selectedFields: List<SelectedField>, id: Long): KashubianEntryGraphQL? =
        findOne(selectedFields, id)

    override fun idField(): Field<Long> = entryTable().ID
    override fun idFieldWithAlias(): Field<Long> = entryId()
    override fun table(): TableImpl<*> = entryTable()
    override fun fieldToJoinRelations() = FIND_ONE_FIELD_TO_JOIN_RELATIONS
    override fun fieldToColumnRelations(): Map<String, Field<*>> =
        FIND_ONE_FIELD_TO_COLUMN_RELATIONS
    override fun nodeIdColumns() = FIND_ONE_NODE_ID_COLUMNS

}