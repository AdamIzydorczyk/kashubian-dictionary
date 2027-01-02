package tk.aizydorczyk.kashubian.persistence.out.entry.values

import com.fasterxml.jackson.annotation.JsonCreator

/**
 * One dictionary text — a meaning's definition, or a note about an entry, a relation, an example —
 * in every language it is written in.
 *
 * This is not one string. The dictionary is written in five languages - the four of its readers
 * plus, since Q13 (D47, `V1_0_71`), its own — and the same text may exist
 * in any of them, in one of them, or in none: what a reader of the entry page sees is chosen
 * from that, by the client, per its own interface language. So the write model carries the whole
 * set (one `localized_text` row per language), never a single language's text.
 *
 * A language that is absent from [inLanguages] means “not written in that language”. There is no
 * empty-string representation of that: the write path drops blank text, so absence is the only
 * shape for it. An *empty* `LocalizedText` occurs only on the read path, where the SQL
 * projections answer `{}` for a meaning that has no definition — [isEmpty] is how that reads.
 *
 * The command contract (`LocalizedTextDto`) and the graph type (`LocalizedTextGraphQL`) name
 * their languages as fields instead of a map, because that is what Bean-Validation and a GraphQL
 * schema can express; [text] and the two factories below are how the three shapes convert.
 */
data class LocalizedText private constructor(private val inLanguages: Map<DictionaryTextLanguage, String>) {

    fun text(language: DictionaryTextLanguage): String? = inLanguages[language]

    fun isEmpty(): Boolean = inLanguages.isEmpty()

    fun isNotEmpty(): Boolean = inLanguages.isNotEmpty()

    /** The languages this text exists in, in the order the dictionary states them. */
    fun languages(): List<DictionaryTextLanguage> =
            DictionaryTextLanguage.entries.filter { language -> inLanguages.containsKey(language) }

    companion object {
        /** The text an editor wrote, blank slots dropped; empty when nothing was written. */
        fun of(inLanguages: Map<DictionaryTextLanguage, String?>): LocalizedText =
                LocalizedText(inLanguages.filterValues { !it.isNullOrBlank() }
                        .mapValues { it.value!! })

        /** The same text as the json the store and the SQL projections speak: `{"pl": "…"}`.
         *  Loud about a language this build does not know — a text it cannot name is a text it
         *  would otherwise quietly lose. */
        @JsonCreator
        @JvmStatic
        fun fromJson(inLanguages: Map<String, String>): LocalizedText =
                LocalizedText(inLanguages.mapKeys { DictionaryTextLanguage.ofCode(it.key) })
    }
}
