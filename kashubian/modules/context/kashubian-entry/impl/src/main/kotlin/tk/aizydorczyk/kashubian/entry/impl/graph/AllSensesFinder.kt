package tk.aizydorczyk.kashubian.entry.impl.graph

import graphql.schema.SelectedField
import org.jooq.DSLContext
import org.jooq.Field
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseTable
import tk.aizydorczyk.kashubian.entry.out.graph.criteria.SensesCriteriaExpression
import tk.aizydorczyk.kashubian.entry.out.graph.model.SenseGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.page.SensesPaged
import tk.aizydorczyk.kashubian.shared.graph.AllFinderBase
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria

/**
 * A page of senses, and the editor's assignment picker (SENSE_PLAN.md D11): what a meaning is
 * called, what it is translated to, and how many entries mean it — one query, one page.
 *
 * The row being paged is the sense, so a sense linked by twelve entries is one row of a page and
 * twelve rows of its links, and `total` counts senses (`AllFinderBase` counts distinct ids once any
 * criterion joins below the row).
 */
@Component
internal class AllSensesFinder(override val dsl: DSLContext) :
    AllFinderBase<SenseGraphQL>(dsl, SenseGraphQLMapper()) {

    fun findAllSenses(where: SensesCriteriaExpression?,
        selectedFields: MutableList<SelectedField>,
        page: PageCriteria?): SensesPaged =
        findAll(SensesCriteriaExpression::class, where, selectedFields, page).let(::SensesPaged)

    override fun idFieldWithAlias() = senseId()

    override fun fieldToJoinRelations() = SenseQueryRelations.FIND_ALL_FIELD_TO_JOIN_RELATIONS

    override fun idField(): Field<Long> = table().ID

    override fun table() = senseTable()

    override fun fieldToColumnRelations() = SenseQueryRelations.FIND_ALL_FIELD_TO_COLUMN_RELATIONS

    override fun relationsWithJoin() = SenseQueryRelations.CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN

    override fun pageTypeName() = SensesPaged::class.simpleName!!
}
