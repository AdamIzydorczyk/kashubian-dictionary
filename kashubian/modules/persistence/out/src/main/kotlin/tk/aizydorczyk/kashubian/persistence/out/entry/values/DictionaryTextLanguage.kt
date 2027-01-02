package tk.aizydorczyk.kashubian.persistence.out.entry.values

import com.fasterxml.jackson.annotation.JsonCreator
import com.fasterxml.jackson.annotation.JsonValue

/**
 * The languages a dictionary text (a meaning's definition, or a note about an entry, a relation
 * or an example) can be written in.
 *
 * These are the dictionary's own languages. Kashubian joined them for texts since Q13 (D47:
 * the dictionary explaining itself in its own language, opened by `V1_0_71`) - but it is not a
 * language of answer words: the `translation` table carries the other four only, because an
 * entry's word *is* Kashubian and no source in the data policy defines a Kashubian gloss of a
 * Kashubian word (`translation_language_is_known`, V1_0_8's note, D4).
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
    UKRAINIAN("uk", "ukrainian"),
    KASHUBIAN("csb", "kashubian");

    /** The code is what json speaks for a language - the store's jsonb, the projections the SQL
     *  functions build. The names above are for Kotlin and GraphQL. */
    @JsonValue
    fun code(): String = code

    companion object {
        /** And the code is what json asks for one, in both directions (the `@JsonValue` above says
         *  how it is written; this says how it is read). Nothing read a language from json before
         *  D8 put one in a `TranslationDto`, and a payload naming a language by its code is the
         *  only form that matches how the code is stored, indexed and searched. */
        @JsonCreator
        fun ofCode(code: String): DictionaryTextLanguage =
            entries.firstOrNull { it.code == code }
                    ?: throw IllegalArgumentException(
                            "'$code' is no language a dictionary text can be written in " +
                                    "(known: ${entries.map { it.code }})")
    }
}
