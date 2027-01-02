package tk.aizydorczyk.kashubian.shared.graph

import tools.jackson.databind.JsonNode
import graphql.schema.SelectedField
import org.jooq.Condition
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.QueryPart
import org.jooq.Record
import org.jooq.SelectFieldOrAsterisk
import org.jooq.SelectSeekStepN
import org.jooq.SortField
import org.jooq.impl.DSL.*
import org.jooq.impl.TableImpl
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import tk.aizydorczyk.kashubian.shared.normalize
import tk.aizydorczyk.kashubian.shared.graph.criteria.PageCriteria
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SELECT_PREFIX
import kotlin.reflect.KClass
import kotlin.reflect.KProperty1
import kotlin.reflect.full.createType
import kotlin.reflect.full.declaredMemberProperties
import kotlin.reflect.jvm.jvmErasure

abstract class AllFinderBase<out GraphQLModel>(open val dsl: DSLContext, open val mapper: GraphQLMapper<GraphQLModel>) :
        FinderBase() {

    private val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    protected fun findAll(criteriaExpressionClass: KClass<out CriteriaExpression>,
                          where: CriteriaExpression?,
                          selectedFields: MutableList<SelectedField>,
                          page: PageCriteria?): GraphQLPagedModel<GraphQLModel> {
        val wheresWithJoins = prepareWheresWithJoins(
                where = where,
                declaredMemberProperties = criteriaExpressionClass.declaredMemberProperties,
                criteriaToColumnRelationsWithJoin = relationsWithJoin()
        )

        val wheres = wheresWithJoins.map { it.condition() }
        val whereJoins = wheresWithJoins.map { it.joins() }
                .flatten()
                .distinct()

        val selectedColumns: MutableSet<SelectFieldOrAsterisk?> = selectColumns(selectedFields,
                fieldToColumnRelations())
        selectedColumns.add(idFieldWithAlias())

        val selectedJoins = selectedFields
                .mapNotNull { fieldToJoinRelations()[it.fullyQualifiedName] }

        selectedJoins.forEach {
            selectedColumns.add(it.idColumn)
        }
        selectedFields.filter { it.arguments["orderBy"] == "LENGTH_ASC" }.forEach {
            selectedColumns.add(textLengthField(fieldToColumnRelations()[it.fullyQualifiedName]))
        }

        val ordersBy = orderByColumns(selectedFields,
                fieldToColumnRelations())

        val elementsCount = countEntriesIfPaginationFieldsExists(selectedFields, whereJoins, wheres)

        val limit = page?.limit ?: 100
        val start = page?.start ?: 0
        val pageStart = start * limit
        val pageCount: Int = (elementsCount + limit - 1) / limit

        return selectElements(selectedFields,
                selectedColumns,
                pageColumns(selectedFields),
                selectedJoins,
                whereJoins,
                wheres,
                pageStart,
                limit,
                ordersBy)
                ?.let { GraphQLPagedModel(pageCount, elementsCount, mapper.map(it.fetch())) }
                ?: GraphQLPagedModel(pageCount, elementsCount, emptyList())
    }

    /**
     * The name of the page of a query: a derived table, so it must not read as one of the tables
     * this finder joins. `<table>_page` is: no table or alias of [GraphQLColumnsAndTables] is named
     * like one (`meaning_entry`, `other_entry`, … are aliases of another table, never of this one).
     */
    private fun pageAlias() = name("${table().name}_page")

    /**
     * What the page itself selects: which entries it is about, and nothing else.
     *
     * A `select distinct … order by … offset ? fetch next ?` may only sort by what it selects, so
     * the reader's `orderBy:` expressions belong here — including the `length(…)` of a
     * `LENGTH_ASC` (the same expression [findAll] adds to the outer selection for it). The columns
     * being *displayed* do not: the page's job is to name the entries of the page, and a column of
     * a joined collection names them several times (PAGED_JOIN_PLAN.md F2 - a page of ten joined
     * rows was two words).
     */
    private fun pageColumns(selectedFields: List<SelectedField>): List<Field<*>> =
            (listOf(idFieldWithAlias()) + selectedFields
                    .filter { it.arguments.containsKey("orderBy") }
                    .mapNotNull { selected ->
                        val column = fieldToColumnRelations()[selected.fullyQualifiedName] ?: return@mapNotNull null
                        when (selected.arguments["orderBy"]) {
                            // `LENGTH_ASC` sorts by the length of the text, never by the text: the
                            // text itself would name an entry once per different value of it
                            "LENGTH_ASC" -> textLengthField(column)
                            else -> column
                        }
                    }).distinct() // `id(orderBy: ASC)` is the id itself: naming it twice would make
    // the page's own `order by` of that alias ambiguous, which is what the set of outer columns avoids

    /**
     * The joins the page needs in order to sort: the tables the columns of the reader's `orderBy:`
     * arguments live in. A criterion brings its own joins; these are for ordering, which happens in
     * the page, and the page cannot reach outside itself.
     */
    private fun joinsForOrdering(selectedFields: List<SelectedField>) =
            selectedFields.filter { it.arguments.containsKey("orderBy") }
                    .flatMap { ordered -> ancestorsOf(ordered.fullyQualifiedName).mapNotNull { fieldToJoinRelations()[it] } }
                    .distinctBy { it.joinTable.name to it.joinCondition.toString() }

    /** `a.b.c` as `["a", "a.b"]`: the paths of the nodes above a selected field. */
    private fun ancestorsOf(path: String): List<String> = path.split(".").let { parts ->
        (1 until parts.size).map { depth -> parts.take(depth).joinToString(".") }
    }

    /**
     * One page of entries, with the parts the query selected.
     *
     * The page is a **joined derived table**, not a test on the id. Asked as
     * `where "entry"."id" in (select … offset ? rows fetch next ? rows only)`, PostgreSQL joins
     * every table the selection mentions - the whole `meaning` and `translation` of the dictionary,
     * for a page of six words - and applies the page as a filter to each of those rows, so it runs
     * the whole page sub-query once per row: `Filter: (SubPlan 7)`, `loops=44 759`,
     * `Buffers: shared hit=2 372 233`, 18 490 ms measured. Reached as a join, the same statement is
     * 1 ms for that page and 43 ms for the whole dictionary, because the page is then ten ids and
     * everything joined and counted is read for those ten (PAGED_JOIN_PLAN.md F1).
     */
    private fun selectElements(selectedFields: MutableList<SelectedField>,
                               selectedColumns: MutableSet<SelectFieldOrAsterisk?>,
                               pageColumns: List<Field<*>>,
                               selectedJoins: List<NodeJoin>,
                               whereJoins: List<JoinTableWithCondition>,
                               wheres: List<Condition?>,
                               pageStart: Int,
                               limit: Int,
                               ordersBy: List<SortField<*>>): SelectSeekStepN<Record>? {
        return when (isContainsSelectField(selectedFields)) {
            true -> {
                val alias = pageAlias()
                val page = selectDistinct(pageColumns)
                        .from(table())
                        .apply {
                            whereJoins.forEach {
                                leftJoin(it.joinTable).on(it.joinCondition)
                            }
                            joinsForOrdering(selectedFields).forEach {
                                leftJoin(it.joinTable).on(it.joinCondition)
                            }
                            wheres.forEach {
                                where(it)
                            }
                        }
                        .orderBy(ordersBy)
                        .offset(pageStart)
                        .limit(limit)
                        .asTable(alias)

                dsl.select(selectedColumns)
                        .from(page)
                        .join(table()).on(field(alias.append(idFieldWithAlias().name), Long::class.java)
                                .eq(idField()))
                        .apply {
                            selectedJoins.forEach {
                                leftJoin(it.joinTable).on(it.joinCondition)
                            }
                        }
                        // every joined list is answered in its own order column: ids where an id is
                        // what orders it, `position` where the reader's numbering is (NodeJoin)
                        .orderBy(ordersBy + selectedJoins.map { it.orderColumn.asc() })
                        .apply { logger.info("Select query: $sql") }
            }

            false -> null
        }
    }

    /**
     * How many entries the page is a page *of*. Counting rows is only the same number while the
     * criteria touch nothing below the entry: a criterion that joined a child table (`word_form`,
     * `translation`, `meaning`, …) repeats the entry once per matching child row, so the total
     * would be the number of matches, not of entries - while the page itself is taken with
     * `selectDistinct` and would not repeat it (VARIATION_PLAN.md F6). With a join, the count is
     * therefore of distinct ids; without one, plain `count()` stays, because a distinct count over
     * the primary key of the table being counted is the same number, only slower.
     */
    private fun countEntriesIfPaginationFieldsExists(
            selectedFields: MutableList<SelectedField>,
            whereJoins: List<JoinTableWithCondition>,
            wheres: List<Condition?>) =
            when (isContainsPaginationFields(selectedFields)) {
                true -> dsl.select(if (whereJoins.isEmpty()) count() else countDistinct(idField()))
                        .from(table())
                        .apply {
                            whereJoins.forEach {
                                leftJoin(it.joinTable).on(it.joinCondition)
                            }

                            wheres.forEach {
                                where(it)
                            }
                            logger.info("Count query: $sql")
                        }.fetchOne(0, Int::class.java) ?: 0

                false -> 0
            }

    private fun selectEntriesIfSelectFieldExists(
            selectedFields: MutableList<SelectedField>,
            whereJoins: List<JoinTableWithCondition>,
            wheres: List<Condition?>) =
            when (isContainsPaginationFields(selectedFields)) {
                true -> dsl.select(count())
                        .from(table())
                        .apply {
                            whereJoins.forEach {
                                leftJoin(it.joinTable).on(it.joinCondition)
                            }

                            wheres.forEach {
                                where(it)
                            }
                            logger.info("Select query: $sql")
                        }.fetchOne(0, Int::class.java) ?: 0

                false -> 0
            }

    @Suppress("UNCHECKED_CAST")
    private fun prepareWheresWithJoins(prefix: String = SELECT_PREFIX, where: CriteriaExpression?,
                                       declaredMemberProperties: Collection<KProperty1<out CriteriaExpression, *>>,
                                       criteriaToColumnRelationsWithJoin: Map<String, Pair<QueryPart, List<JoinTableWithCondition>>>
    ): List<Pair<Condition?, List<JoinTableWithCondition>>> = declaredMemberProperties.flatMap {
        flatMapObjectFields(it, where, prefix)
    }.filter { it.instance != null }
            .map { Pair(it.field.call(it.instance), it.fieldPath) }
            .filter { it.first != null }
            .map { instanceWithField ->
                val instance = instanceWithField.first!!
                val fieldPath = instanceWithField.second
                val field =
                        criteriaToColumnRelationsWithJoin[fieldPath]!!.first as Field<Any>
                val condition = prepareCondition(fieldPath, field, instance)

                val joins = criteriaToColumnRelationsWithJoin[fieldPath]!!.second

                Pair(condition, joins)
            }

    private fun prepareCondition(fieldPath: String,
                                 field: Field<Any>,
                                 instance: Any) = when {
        fieldPath.endsWith(".EQ") -> field.eq(instance)
        // D10 of HOMOGRAPH_PLAN.md: the word compared whatever the case of its letters — the
        // same expression the case-folded homograph index and counts use, so it is indexed
        fieldPath.endsWith(".EQ_IGNORE_CASE") && instance is String ->
            lower(field.cast(String::class.java)).eq(instance.lowercase())
        fieldPath.endsWith("._LIKE") -> field.likeIgnoreCase("%$instance%")
        fieldPath.endsWith(".LIKE") -> field.like("%$instance%")
        fieldPath.endsWith(".BY_NORMALIZED") -> field.like("${instance.toString().normalize()}%")
        fieldPath.endsWith(".BY_JSON") -> jsonContains(field, "$instance")
        else -> null
    }

    private fun jsonContains(field: Field<Any>, value: String): Condition {
        return condition("{0} @> {1}", field, `val`(value, field))
    }

    private fun isContainsPaginationFields(fields: List<SelectedField>) =
            fields.any {
                it.fullyQualifiedName == "${pageTypeName()}.pages"
                        || it.fullyQualifiedName == "${pageTypeName()}.total"
            }

    private fun isContainsSelectField(fields: List<SelectedField>) =
            fields.any {
                it.fullyQualifiedName == "${pageTypeName()}.select"
            }

    private val listOfTypesToFetch =
            listOf(String::class.createType(nullable = true),
                    Boolean::class.createType(nullable = true),
                    Long::class.createType(nullable = true),
                    JsonNode::class.createType(nullable = true))

    private fun flatMapObjectFields(field: KProperty1<*, *>,
                                    instance: Any?,
                                    fieldPath: String): List<FieldWithInstance> =
            if (field.returnType in listOfTypesToFetch) {
                listOf(FieldWithInstance(field, instance, "$fieldPath.${field.name}"))
            } else {
                field.returnType.jvmErasure.declaredMemberProperties.flatMap {
                    instance?.let { inst -> flatMapObjectFields(it, field.call(inst), "$fieldPath.${field.name}") }
                            ?: emptyList()
                }
            }

    protected abstract fun idFieldWithAlias(): Field<Long>

    protected abstract fun fieldToJoinRelations(): Map<String, NodeJoin>

    protected abstract fun idField(): Field<Long>

    protected abstract fun table(): TableImpl<*>

    protected abstract fun fieldToColumnRelations(): Map<String, Field<*>>

    protected abstract fun relationsWithJoin(): Map<String, Pair<QueryPart, List<JoinTableWithCondition>>>

    protected abstract fun pageTypeName(): String
}