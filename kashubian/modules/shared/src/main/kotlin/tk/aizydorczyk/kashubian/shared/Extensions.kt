package tk.aizydorczyk.kashubian.shared

import org.jooq.Condition
import org.jooq.QueryPart
import org.jooq.impl.TableImpl
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition

/**
 * The one rule this dictionary searches with: what a reader typed becomes what an entry is filed
 * under, and it is also the rule that writes the stored side — `normalized_word`,
 * `normalized_form` and `translation.normalized_text` are all produced by this call.
 *
 * Its scope is the alphabets this dictionary holds words in: Kashubian, Polish, English, German,
 * Ukrainian. Latin letters fold to what an ASCII keyboard reaches, so a reader who cannot type `ô`
 * or `ß` still finds the entry — `kaszëbsczi` and `kaszebsczi` are one key, `Straße` and `strasse`
 * are one key. Cyrillic is not transliterated: there only case is folded, because a reader of
 * Ukrainian types Cyrillic — and it stays Cyrillic in full: `й` and `ї` are letters of their own,
 * never `и` or `і`, and an accent mark is only removed from a Latin letter.
 *
 * Every apostrophe is dropped, whichever codepoint the text or the keyboard wrote it with: `ʼ`
 * (U+02BC, the modifier letter Ukrainian orthography prints), `'` and `’` all fold the same, so
 * `мʼясо`, `м'ясо` and `мясо` reach one key.
 *
 * `ß` is replaced *after* the case fold so that `ẞ` reaches `ss` as well and the rule is stable —
 * folding a key again leaves it unchanged, which is what makes the two ways of typing a word meet.
 *
 * The marks NFKD separates from a Latin letter are dropped; the ten codepoints no normalizer
 * reaches are folded by the explicit map below — the same ten the SQL copy translates. The other
 * copy of this rule is `public.normalize_text()` in SQL; the spec
 * `NormalizedTextMatchesTheSearchRule` and that migration's own checks keep the two equal.
 */
fun String.normalize(): String = this.lowercase()
    .replace("\u02BC", "")
    .map { NORMALIZER_FOLD[it] ?: it }
    .joinToString("")
    .let { java.text.Normalizer.normalize(it, java.text.Normalizer.Form.NFKD) }
    .replace("([a-z])[\\u0300-\\u036f]+".toRegex(), "$1")
    .let { java.text.Normalizer.normalize(it, java.text.Normalizer.Form.NFC) }
    .replace("\\s".toRegex(), "")
    .replace("[^\\p{L} ]".toRegex(), "")
    .replace("ß", "ss")

/**
 * The ten letters neither NFD nor NFKD decomposes, mapped to the ASCII letter a reader types —
 * exactly the set `public.normalize_text()` translates, in its post-lowercase form.
 */
private val NORMALIZER_FOLD = "đłŧɨʉᵻᵾᶤᶧᶶ".zip("dltiuiuiiu".toList()).toMap()

fun Pair<String, FieldWithJoins>.fieldPath() = this.first
fun Pair<String, FieldWithJoins>.fieldWithJoins() = this.second

infix fun TableImpl<*>.on(that: Condition): JoinTableWithCondition =
    JoinTableWithCondition(this, that)

infix fun QueryPart.joinedBy(that: List<JoinTableWithCondition>): FieldWithJoins =
    FieldWithJoins(this, that)