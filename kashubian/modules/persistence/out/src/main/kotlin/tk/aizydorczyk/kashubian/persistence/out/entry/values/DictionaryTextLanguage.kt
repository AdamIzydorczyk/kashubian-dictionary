package tk.aizydorczyk.kashubian.persistence.out.entry.values

import com.fasterxml.jackson.annotation.JsonValue

/**
 * The languages a dictionary text (a meaning's definition, or a note about an entry, a relation
 * or an example) can be written in.
 *
 * These are the dictionary's own four languages - the same set the `translation` table carries
 * for headwords. Kashubian is deliberately absent: an entry's word *is* Kashubian, and no source
 * in the data policy defines a Kashubian gloss of a Kashubian word.
 *
 * [code] is the vocabulary of the `localized_text.language` column, whose check constraint lists
 * exactly these codes; adding a language means adding it here and widening that constraint in a
 * migration, in that order. [graphName] is the same language's field name in the GraphQL
 * `LocalizedText` type, named as `Translation` already names its columns.
 */
enum class DictionaryTextLanguage(val code: String, val graphName: String) {
    POLISH("pl", "polish"),
    ENGLISH("en", "english"),
    GERMAN("de", "german"),
    UKRAINIAN("uk", "ukrainian");

    /** The code is what json speaks for a language - the store's jsonb, the projections the SQL
     *  functions build. The names above are for Kotlin and GraphQL. */
    @JsonValue
    fun code(): String = code

    companion object {
        fun ofCode(code: String): DictionaryTextLanguage =
            entries.firstOrNull { it.code == code }
                    ?: throw IllegalArgumentException(
                            "'$code' is no language a dictionary text can be written in " +
                                    "(known: ${entries.map { it.code }})")
    }
}
