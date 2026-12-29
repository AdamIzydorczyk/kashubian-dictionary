package tk.aizydorczyk.kashubian.persistence.impl.entry

import tools.jackson.databind.node.ObjectNode
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.JSONB
import org.jooq.Sequence
import org.jooq.Table
import org.jooq.impl.DSL

/** What the store's classes share: ids from the schema's sequences, jsonb at the port edge,
 *  and the child-id listing the reconciliation and the hierarchy read both use. */

/** Rendered inline: `nextval('..._id_sequence')` inside the INSERT (one statement per row;
 *  jOOQ 3.21's DSLContext.nextval would fetch eagerly instead). */
internal fun nextIdField(sequence: Sequence<Long>): Field<Long> =
        DSL.field(DSL.sql("nextval({0})", DSL.inline(sequence.getName())), Long::class.javaObjectType)

internal fun DSLContext.childIds(table: Table<*>, id: Field<Long>, parent: Field<Long>,
    parentId: Long): List<Long> =
        select(id).from(table).where(parent.eq(parentId)).orderBy(id).fetch(id)

internal fun jsonb(node: ObjectNode?): JSONB? = node?.let { JSONB.valueOf(it.toString()) }

/** Moves a sequence past the highest id its table actually holds. A recovery writes under
 *  recorded ids instead of taking them from the sequence, so the sequence has to be told where
 *  the data ends before the next ordinary write; an empty table puts it back at its start. */
internal fun DSLContext.moveSequencePastStoredIds(sequence: Sequence<Long>, table: Table<*>,
    id: Field<Long>) {
    val highestStoredIdField = DSL.max(id).`as`("highest_stored_id")
    val highestStoredId = select(highestStoredIdField).from(table).fetchOne(highestStoredIdField)
    query(DSL.sql("select setval(cast({0} as regclass), {1}, {2})",
            DSL.inline(sequence.getName()),
            DSL.inline(highestStoredId ?: 1L),
            DSL.inline(highestStoredId != null)))
            .execute()
}
