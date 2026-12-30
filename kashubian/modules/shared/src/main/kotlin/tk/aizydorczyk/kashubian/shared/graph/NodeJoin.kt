package tk.aizydorczyk.kashubian.shared.graph

import org.jooq.Condition
import org.jooq.Field
import org.jooq.impl.TableImpl
import org.jooq.impl.TableRecordImpl

/**
 * A collection node the read model reaches through a join: which table, on what condition, which
 * column names one row of it, and in what order its rows are answered.
 *
 * The last two are separate because they are two different questions. The identity column is what
 * the mapper recognizes a row by and what keeps a nested list from collapsing — for the tables of
 * this schema its `id`, for the ones addressed by their own name that name (a form of an entry by
 * its slot, VARIATION_PLAN.md D3). The order column is what a *reader* of that list reads the
 * rows in: a word's senses come in the order of `meaning.position`, which is the 1./2./3. the page
 * shows (SENSE_PLAN.md D1), and since the merge renumbers those positions that order is no longer
 * the order of the ids. Where they are the same — every list this schema has but one — the default
 * says so.
 */
data class NodeJoin(
        val joinTable: TableImpl<out TableRecordImpl<*>>,
        val joinCondition: Condition,
        val idColumn: Field<*>,
        val orderColumn: Field<*> = idColumn,
)
