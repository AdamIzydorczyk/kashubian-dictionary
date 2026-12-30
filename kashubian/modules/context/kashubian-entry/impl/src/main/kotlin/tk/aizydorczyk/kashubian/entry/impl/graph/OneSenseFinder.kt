package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseTable
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.tables.Sense
import tk.aizydorczyk.kashubian.shared.graph.OneFinderBase

/** One sense by id — the node itself, not one entry's copy of it (D1). */
@Component
internal class OneSenseFinder(override val dsl: DSLContext)
    : OneFinderBase<SenseGraphQL>(dsl, SenseGraphQLMapper()) {

    fun findOneSense(selectedFields: List<SelectedField>, id: Long): SenseGraphQL? =
        findOne(selectedFields, id)

    override fun idField(): Field<Long> = senseTable().ID
    override fun idFieldWithAlias() = senseId()
    override fun table(): Sense = senseTable()
    override fun fieldToJoinRelations() = SenseQueryRelations.FIND_ONE_FIELD_TO_JOIN_RELATIONS
    override fun fieldToColumnRelations() = SenseQueryRelations.FIND_ONE_FIELD_TO_COLUMN_RELATIONS
}
