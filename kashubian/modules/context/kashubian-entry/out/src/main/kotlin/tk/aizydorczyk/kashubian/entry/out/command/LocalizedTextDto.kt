package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * A dictionary text in the languages the dictionary is written in: Polish, English, German,
 * Ukrainian, and — since Q13 (D47) — Kashubian itself. What every text in the aggregate carries
 * as one field — an entry's note, a meaning's
 * definition, the note of an example, idiom, proverb, quote, synonym, antonym or “other entry”
 * link — is one of these, and the client decides which language to show.
 *
 * A language left out here is a language this text is not written in; a blank one is treated the
 * same way, so an editor clearing a field clears it rather than storing an empty string. Whether
 * at least one language is *required* is not this type's question — a definition must have one
 * (`@AnyLanguageFilled` on `MeaningDto.definition`), a note need not have any.
 *
 * The store's own shape of the same thing is `LocalizedText`, keyed by the language instead of
 * naming it as a field: a name is what a validation rule and a GraphQL schema need, a key is what
 * a row of `localized_text` is.
 */
data class LocalizedTextDto(
    val polish: String?,
    val english: String?,
    val german: String?,
    val ukrainian: String?,
    val kashubian: String?
) {
    fun toLocalizedText(): LocalizedText = LocalizedText.of(languageValues())

    fun languageValues(): Map<DictionaryTextLanguage, String?> = mapOf(
            DictionaryTextLanguage.POLISH to polish,
            DictionaryTextLanguage.ENGLISH to english,
            DictionaryTextLanguage.GERMAN to german,
            DictionaryTextLanguage.UKRAINIAN to ukrainian,
            DictionaryTextLanguage.KASHUBIAN to kashubian)

    /** The question `@AnyLanguageFilled` asks. Named as a question, not as a getter: a
     *  `isTextInSomeLanguage()` would become a json property of every text this build writes. */
    fun hasAnyLanguageFilled(): Boolean = languageValues().values.any { !it.isNullOrBlank() }
}
