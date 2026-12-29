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

/**
 * The headword is a form too (VARIATION_PLAN.md D6): `kashubian_entry.word`/`normalized_word`
 * stay where they are and stay the source, and the store writes the matching row from the same
 * draft. One slot for it, because “which entry did the reader type” must be answerable with the
 * one predicate the criteria machinery can build — they are AND-only, so a search that had to
 * reach both the headword column and the form rows would need an OR it does not have.
 *
 * `word` is not a slot any paradigm declares (none of the 510 paths in `entry/out/values/` is
 * named that, and neither is any of the 460 the corpus fills), so this row can never collide with
 * a form row of the same entry — the composite primary key of `word_form` would say so loudly if
 * a future vocabulary invented such a slot.
 */
internal const val LEMMA_SLOT = "word"

internal fun lemmaRow(word: String?): WordFormRow? = word
        ?.takeIf { it.isNotEmpty() }
        ?.let { WordFormRow(LEMMA_SLOT, it, it.normalize()) }

private fun flatten(node: JsonNode?, path: String): List<Pair<String, String>> = when {
    node == null || node.isNull -> emptyList()
    node.isObject -> node.properties()
            .flatMap { (key, value) -> flatten(value, if (path.isEmpty()) key else "$path.$key") }
    node.isString && node.stringValue().isNotEmpty() -> listOf(path to node.stringValue())
    else -> emptyList()
}
