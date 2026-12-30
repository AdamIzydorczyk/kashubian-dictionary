package tk.aizydorczyk.kashubian.entry.impl.command

import org.springframework.http.HttpStatus.BAD_REQUEST
import org.springframework.web.server.ResponseStatusException
import tk.aizydorczyk.kashubian.persistence.out.entry.store.SenseTranslationStore
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.shared.normalize

/**
 * Writes one target word on one sense (TRANSLATION_PLAN.md P7) — the operation the translation
 * pipeline needs, and the reason `SenseTranslationStore` exists.
 *
 * What is *not* bypassed here: the search key is derived by `shared.normalize`, the one rule
 * whose SQL twin is `public.normalize_text()` and whose equality the `NormalizedTextMatchesTheSearchRule`
 * spec holds; the key the row is written under is the unique index the reverse dictionary reads
 * through; and the write is recorded in the event log by the adapter that calls this, inside the
 * same transaction, like every other mutation.
 *
 * What is deliberately not asked: whether the word is a good translation. That is a human
 * decision (D0 of the plan: nothing reaches this database except what the owner promoted), and no
 * validator here can answer it.
 */
internal class SenseTranslationWriter(private val store: SenseTranslationStore) {

    fun add(senseId: Long, language: DictionaryTextLanguage, text: String?): SenseTranslationResult =
            asked(senseId, language, text) { id, lang, word ->
                SenseTranslationResult(id, store.entryIdsOfSense(id), lang, word,
                        store.addTranslation(id, lang, word, word.normalize()),
                        store.translationsOf(id, lang))
            }

    fun remove(senseId: Long, language: DictionaryTextLanguage, text: String?): SenseTranslationResult =
            asked(senseId, language, text) { id, lang, word ->
                SenseTranslationResult(id, store.entryIdsOfSense(id), lang, word,
                        store.removeTranslation(id, lang, word),
                        store.translationsOf(id, lang))
            }

    /** A row is one word: not a blank, not the spaces around a word, not a list of them packed
     *  with a comma — which is exactly the shape `V1_0_20__translation_rows.sql` unmade. */
    private fun asked(senseId: Long, language: DictionaryTextLanguage, text: String?,
        write: (Long, DictionaryTextLanguage, String) -> SenseTranslationResult): SenseTranslationResult {
        val word = text?.trim().orEmpty()
        if (word.isEmpty()) {
            throw ResponseStatusException(BAD_REQUEST,
                    "a translation row names the word a sense answers with, and this one names nothing")
        }
        return write(senseId, language, word)
    }
}

/**
 * What one row write did. `made` says whether a row appeared or disappeared — asking twice for
 * the same word is not an error, and an answer that said "yes" both times would hide that the
 * second write did nothing.
 */
internal data class SenseTranslationResult(
    val senseId: Long,
    val entryIds: List<Long>,
    val language: DictionaryTextLanguage,
    val text: String,
    val made: Boolean,
    val words: List<String>
)
