package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Record
import tk.aizydorczyk.kashubian.entry.out.graph.model.LocalizedTextGraphQL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage.ENGLISH
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage.GERMAN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage.KASHUBIAN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage.POLISH
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage.UKRAINIAN

/**
 * The text of one row, assembled from the columns its languages were selected under —
 * `<alias prefix>_<language>`, what `localizedTextRelations` bound those selections to.
 *
 * Absent columns are absent text: a query that asked for no language, or a row that has no note
 * at all, reads as null here and answers as null. A query that asked for two languages and found
 * one answers with the one — that is the whole answer, not a partial failure.
 */
fun Record.localizedText(aliasPrefix: String): LocalizedTextGraphQL? {
    val inLanguages = DictionaryTextLanguage.entries.associateWith { language ->
        val column = "${aliasPrefix}_${language.code}"
        // a column this query never selected is not in the record at all; asking for it throws
        if (indexOf(column) >= 0) get(column, String::class.java) else null
    }
    return if (inLanguages.values.all { it == null }) null else LocalizedTextGraphQL(
            polish = inLanguages[POLISH],
            english = inLanguages[ENGLISH],
            german = inLanguages[GERMAN],
            ukrainian = inLanguages[UKRAINIAN],
            kashubian = inLanguages[KASHUBIAN])
}

/**
 * The store's text, answered as a value keyed by language, in the graph's shape that names its
 * languages as fields — what a REST or GraphQL response sends.
 */
fun LocalizedText.toGraph(): LocalizedTextGraphQL = LocalizedTextGraphQL(
        polish = text(POLISH),
        english = text(ENGLISH),
        german = text(GERMAN),
        ukrainian = text(UKRAINIAN),
        kashubian = text(KASHUBIAN))
