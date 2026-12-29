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
