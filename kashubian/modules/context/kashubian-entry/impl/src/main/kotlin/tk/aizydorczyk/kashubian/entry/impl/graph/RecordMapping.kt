package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Record

/**
 * Reading one joined row of a read model: the three mappers recognize a row by the id (or the
 * natural name) of the node it belongs to, and a column this query never selected is not in the
 * record at all — which is how a query that asked for no examples pays for no examples.
 */

internal fun <T> Record.fetchValueOrNull(fieldName: String, type: Class<T>) =
    if (this.indexOf(fieldName) >= 0) {
        this.get(fieldName, type)
    } else null

/**
 * Create-or-find the node this row is about, and attach it to the node its parent id names.
 *
 * Both halves are guarded by the columns being present: a record without `example_id` asked for no
 * examples and creates none, and a record whose parent id is null (a left join that found nothing)
 * attaches to nothing.
 */
internal fun <CreatedType, AssignType> Record.mapAndAssignById(
    createIdFieldName: String,
    createMap: MutableMap<Long, CreatedType>,
    createFunction: (Long) -> CreatedType,
    assignIdFieldName: String = "",
    assignMap: MutableMap<Long, AssignType> = mutableMapOf(),
    assignFunction: (AssignType, CreatedType) -> Unit = { _: AssignType, _: CreatedType -> }) {
    if (this.indexOf(createIdFieldName) >= 0) {
        this.fetchValueOrNull(createIdFieldName, Long::class.javaObjectType)?.let { idInRecord ->
            val createdOrCollectedValue = createMap.computeIfAbsent(idInRecord, createFunction)
            assignMap[this.fetchValueOrNull(assignIdFieldName, Long::class.java)]?.let {
                assignFunction(it, createdOrCollectedValue)
            }
        }
    }
}

/**
 * The same for the rows that have no id of their own to be recognized by: a form of an entry is
 * addressed by the slot it fills, and a slot of a paradigm by its own name — that is what makes
 * them mean something (`form_slot`, VARIATION_PLAN.md D3). Unlike an id, a name does not identify
 * a row on its own, so the caller says what does.
 */
internal fun <CreatedType, AssignType> Record.mapAndAssignByNaturalKey(
    createNaturalKeyFieldName: String,
    createMap: MutableMap<String, CreatedType>,
    createFunction: (String) -> CreatedType,
    assignIdFieldName: String,
    assignMap: MutableMap<Long, AssignType>,
    assignFunction: (AssignType, CreatedType) -> Unit,
    // what identifies the row among all the rows of this query: a name is enough only when it means
    // the same thing everywhere, and a slot names a form *of one entry* — which is what the primary
    // key of `word_form` says, and what keeps the form of one entry from being read as the form of
    // another when a page asks for both
    createKey: (ownerId: Long?, naturalKey: String) -> String) {
    if (this.indexOf(createNaturalKeyFieldName) >= 0) {
        this.fetchValueOrNull(createNaturalKeyFieldName, String::class.java)?.let { keyInRecord ->
            val ownerId = this.fetchValueOrNull(assignIdFieldName, Long::class.java)
            // the map is keyed by what identifies the row, the object is built from what names it
            val createdOrCollectedValue =
                createMap.computeIfAbsent(createKey(ownerId, keyInRecord)) { createFunction(keyInRecord) }
            assignMap[ownerId]?.let {
                assignFunction(it, createdOrCollectedValue)
            }
        }
    }
}
