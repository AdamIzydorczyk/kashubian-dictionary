package tk.aizydorczyk.kashubian.shared.graph.criteria

/** `.EQ` matches the value exactly; `.EQ_IGNORE_CASE` matches a string value with the case
 *  erased — the word-equality of D10 of HOMOGRAPH_PLAN.md, a word being its spelling whatever
 *  the case of its letters (`a` the conjunction, `A` the note). It applies to string values
 *  only, and like the homograph counts it never touches diacritics: `czë` is not `cze`. */
data class StringCriteria(val EQ: String?, val EQ_IGNORE_CASE: String?, val LIKE: String?, val _LIKE: String?)