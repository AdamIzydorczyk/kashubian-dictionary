package tk.aizydorczyk.kashubian.persistence.impl.entry

import tools.jackson.databind.JsonNode
import tk.aizydorczyk.kashubian.shared.normalize

/**
 * One row of `word_form`: the dotted slot path a form sits at (`nounVariation.genitivePlural`,
 * `infinitive`), its text, and that text normalized by the one rule this dictionary searches
 * with. The normalization is `shared.normalize()` — the same call the criteria make on the term a
 * reader typed — because a second rule in SQL (`translate()`/`unaccent()` written out again) is a
 * second thing to keep in sync (VARIATION_PLAN.md D4, F9).
 */
internal data class WordFormRow(
    val slot: String,
    val form: String,
    val normalizedForm: String,
)

/**
 * The paradigm tree as rows: every non-empty string leaf, named by the dotted path it sits at.
 * This is the one place that knows what a form is inside the tree, and both writers ask it: the
 * store, for the paradigm a command carries, and `V1_0_10__Backfill_word_forms`, for the
 * `variation` blobs that are already in the database.
 *
 * The tree stays a tree here: the store keeps receiving it whole (`KashubianEntryDraft.variation`
 * does not change, D2), and nothing about parts of speech is known at this edge — which is why
 * flattening needs no dictionary knowledge and no edge to the aggregate's contract module.
 *
 * An empty string is how the corpus spells a form that does not exist (measured over 35 147
 * entries: 3 397 100 empty leaf values, not one JSON `null`), so it produces no row; a form that
 * is absent and a form that is blank are the same fact.
 */
internal fun wordFormRows(variation: JsonNode?): List<WordFormRow> =
        flatten(variation, "")
                .map { (slot, form) -> WordFormRow(slot, form, form.normalize()) }

private fun flatten(node: JsonNode?, path: String): List<Pair<String, String>> = when {
    node == null || node.isNull -> emptyList()
    node.isObject -> node.properties()
            .flatMap { (key, value) -> flatten(value, if (path.isEmpty()) key else "$path.$key") }
    node.isString && node.stringValue().isNotEmpty() -> listOf(path to node.stringValue())
    else -> emptyList()
}
