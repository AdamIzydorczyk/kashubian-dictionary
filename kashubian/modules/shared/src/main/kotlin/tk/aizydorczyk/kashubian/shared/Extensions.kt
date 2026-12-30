package tk.aizydorczyk.kashubian.shared

import org.apache.commons.lang3.StringUtils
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
 * Ukrainian types Cyrillic.
 *
 * `ß` is replaced *after* the case fold so that `ẞ` reaches `ss` as well and the rule is stable —
 * folding a key again leaves it unchanged, which is what makes the two ways of typing a word meet.
 * It used to be `ß` -> `b` before the fold, which stored `Straße` as a key no reader types; nothing
 * in this corpus holds `ß` or `ẞ` at all, so no stored key changed when that was fixed.
 *
 * The other copy of this rule is `public.normalize_text()` in SQL; the spec
 * `NormalizedTextMatchesTheSearchRule` and that migration's own checks keep the two equal.
 */
fun String.normalize(): String = this.let(StringUtils::stripAccents)
    .replace("\\s".toRegex(), "")
    .replace("[^\\p{L} ]".toRegex(), "")
    .lowercase()
    .replace("ß", "ss")

fun Pair<String, FieldWithJoins>.fieldPath() = this.first
fun Pair<String, FieldWithJoins>.fieldWithJoins() = this.second

infix fun TableImpl<*>.on(that: Condition): JoinTableWithCondition =
    JoinTableWithCondition(this, that)

infix fun QueryPart.joinedBy(that: List<JoinTableWithCondition>): FieldWithJoins =
    FieldWithJoins(this, that)