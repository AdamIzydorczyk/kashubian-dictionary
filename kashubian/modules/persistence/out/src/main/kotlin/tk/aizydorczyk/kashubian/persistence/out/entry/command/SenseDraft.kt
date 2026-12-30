package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * A sense as the store receives it (D8): the content of the row `sense` holds and everything
 * that hangs below it. This is the half of the P1 split that is *shared* — N entries may link
 * the same sense — so a draft describes the content and never claims an identity: which sense a
 * write means is the link's question (`MeaningDraft`), and the id of a sense being created is
 * the store's. That is how every other content draft in this package is shaped, and what makes
 * "do not touch this sense" and "clear this sense's translations" two different drafts.
 *
 * The definition's absence is refused here and again at commit by the schema's
 * `validate_sense_definition_exists` (`V1_0_18__sense.sql`): an entry that links a sense says
 * the sense means something, and nothing in the payload would have said what.
 */
data class SenseDraft(
        val translations: List<TranslationRowDraft> = emptyList(),
        val definition: LocalizedText?,
        val origin: String?,
        /** The broader sense this one is under, addressed by its id (D8): an edge between two
         *  senses, which is what P1 measured the corpus's `hyperonym_id` to be. */
        val hyperonym: Long?,
        val proverbs: List<ProverbDraft> = emptyList(),
        val idioms: List<IdiomDraft> = emptyList(),
        val quotes: List<QuoteDraft> = emptyList(),
        val examples: List<ExampleDraft> = emptyList(),
        val synonyms: List<SynonymDraft> = emptyList(),
        val antonyms: List<AntonymDraft> = emptyList()
)

/**
 * One target word in one language — the row `V1_0_20__translation_rows.sql` made a translation
 * (D4): a sense translates one word many times, so this is a list item, not four wide fields.
 * `normalizedText` is the search key, derived by `DraftNormalization` with the one rule the
 * search applies (`shared.normalize`, the twin of `public.normalize_text()`); a caller handing a
 * draft down with a hand-written key would be writing the reader's typed word for them.
 */
data class TranslationRowDraft(
        val language: DictionaryTextLanguage,
        val text: String,
        val normalizedText: String? = null
)
