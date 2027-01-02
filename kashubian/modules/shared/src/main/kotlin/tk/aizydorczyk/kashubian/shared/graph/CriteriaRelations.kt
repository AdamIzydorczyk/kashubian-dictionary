package tk.aizydorczyk.kashubian.shared.graph

import org.jooq.QueryPart
import tk.aizydorczyk.kashubian.shared.fieldPath
import tk.aizydorczyk.kashubian.shared.fieldWithJoins

/** The operators a criteria expression can name for a field, in the order `prepareCondition` reads
 *  them. A criteria expression states its fields as classes, so this is the only place the
 *  operators are written: what a query is allowed to ask is the same list twice over — once to
 *  bind each declared field to a column, once to turn a named operator into a condition.
 *  `.EQ_IGNORE_CASE` is D10 of HOMOGRAPH_PLAN.md: the word a group shares is that string
 *  ignoring case, so the reads that name a word — the sense panel, the editor's check — ask it
 *  case-insensitively, while plain `.EQ` keeps its exact meaning everywhere else. */
val CRITERIA_OPERATORS = listOf(".EQ", ".EQ_IGNORE_CASE", "._LIKE", ".LIKE", ".BY_NORMALIZED", ".BY_JSON")

/**
 * The table a query's `where` walks: each field a criteria expression declares, with every operator
 * bound to that field's column and the joins that reach it.
 *
 * A field must appear here or a query naming it fails rather than being ignored: the finders look
 * a declared path up and have nothing to say if it is missing, which is why both read models
 * declare every field of their criteria classes — silently ignoring a criterion is how a search
 * starts answering more than it says it does.
 */
fun criteriaRelationsWithJoin(fields: List<Pair<String, FieldWithJoins>>):
        Map<String, Pair<QueryPart, List<JoinTableWithCondition>>> =
        fields.map { criteriaAndField ->
            CRITERIA_OPERATORS.map {
                criteriaAndField.fieldPath() + it to
                        (criteriaAndField.fieldWithJoins().field to criteriaAndField.fieldWithJoins().joins)
            }
        }.flatten().associate { it.first to it.second }
