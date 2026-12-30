package tk.aizydorczyk.kashubian.shared

class GraphQLFields {
    companion object {
        const val SELECT_PREFIX = "select"

        const val KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX = "KashubianEntriesPaged."
        const val SENSES_PAGED_TYPE_PREFIX = "SensesPaged."

        const val KASHUBIAN_ENTRY_TYPE_PREFIX = "/KashubianEntry"
        const val OTHER_TYPE_PREFIX = "/Other"
        const val SOUND_FILE_TYPE_PREFIX = "/SoundFile"
        const val TRANSLATION_TYPE_PREFIX = "/Translation"
        const val SYNONYM_TYPE_PREFIX = "/Synonym"
        const val ANTONYM_TYPE_PREFIX = "/Antonym"
        const val PROVERB_TYPE_PREFIX = "/Proverb"
        const val QUOTE_TYPE_PREFIX = "/Quote"
        const val EXAMPLE_TYPE_PREFIX = "/Example"
        const val IDIOM_TYPE_PREFIX = "/Idiom"
        // a sense is the meaning node itself (SENSE_PLAN.md D1); the link entry × sense is the node
        // that carries the reader's 1./2./3. numbering
        const val SENSE_TYPE_PREFIX = "/Sense"
        const val SENSE_SIMPLIFIED_TYPE_PREFIX = "/SenseSimplified"
        const val MEANING_LINK_TYPE_PREFIX = "/MeaningLink"
        const val KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX = "/KashubianEntrySimplified"
        // a text field is no longer a scalar: its value is this type, one field per language
        const val LOCALIZED_TEXT_TYPE_PREFIX = "/LocalizedText"
        // a form of an entry: addressed by the slot it fills, there is no id for it (D3)
        const val WORD_FORM_TYPE_PREFIX = "/WordForm"

        const val OTHERS_NODE = ".others"
        const val SOUND_FILE_NODE = ".soundFile"
        const val OTHER_NODE = ".other"
        const val BASE_NODE = ".base"
        // an entry's ordered links: the field keeps its name (D9), its rows are `MeaningLink`
        const val MEANINGS_NODE = ".meanings"
        // what a sense means: one row per target word, in the language that word is written in
        const val TRANSLATIONS_NODE = ".translations"
        // …while a *criterion* about a translation names the singular field of
        // `SensesCriteriaExpression`, because it asks whether such a row exists rather than
        // selecting the list of them
        const val TRANSLATION_NODE = ".translation"
        // the sense a link points at
        const val SENSE_NODE = ".sense"
        // searching an entry by what it means: the criterion is about a sense, the row it matches is
        // one of the entry's links (D9)
        const val SENSES_NODE = ".senses"
        const val HYPERONYM_NODE = ".hyperonym"
        const val KASHUBIAN_ENTRY_NODE = ".kashubianEntry"
        const val PROVERBS_NODE = ".proverbs"
        const val QUOTES_NODE = ".quotes"
        const val EXAMPLES_NODE = ".examples"
        const val IDIOMS_NODE = ".idioms"
        const val SYNONYMS_NODE = ".synonyms"
        const val ANTONYMS_NODE = ".antonyms"
        const val SYNONYM_NODE = ".synonym"
        const val ANTONYM_NODE = ".antonym"
        const val ORIGIN_FIELD = ".origin"

        const val ID_FIELD = ".id"
        // a word form is addressed by the slot it fills
        const val SLOT_FIELD = ".slot"
        const val FORM_FIELD = ".form"
        const val HYPERONYMS_FIELD = "${HYPERONYM_NODE}s"
        const val DEFINITION_FIELD = ".definition"
        const val HYPONYMS_FIELD = ".hyponyms"
        // one translation row: the language code the row speaks, its text, and the normalized form
        // of that text the indexes answer by
        const val LANGUAGE_FIELD = ".language"
        const val TEXT_FIELD = ".text"
        const val NORMALIZED_TEXT_FIELD = ".normalizedText"
        const val NOTE_FIELD = ".note"
        const val PROVERB_FIELD = ".proverb"
        const val QUOTE_FIELD = ".quote"
        const val EXAMPLE_FIELD = ".example"
        const val IDIOM_FIELD = ".idiom"
        const val WORD_FIELD = ".word"
        const val NORMALIZED_WORD_FIELD = ".normalizedWord"
        // the homograph facts of an entry and of its word (HOMOGRAPH_PLAN.md D7, D9)
        const val HOMOGRAPH_NUMBER_FIELD = ".homographNumber"
        const val HOMOGRAPH_TOTAL_FIELD = ".homographTotal"
        const val WORD_MEANINGS_COUNT_FIELD = ".wordMeaningsCount"
        // how many entries link a sense — the reach D11's picker shows, counted over the links
        const val USED_BY_ENTRIES_FIELD = ".usedByEntries"
        // the reader's sense number of an entry (SENSE_PLAN.md D1): `meaning.position`, never the
        // place a row happens to have in a list
        const val POSITION_FIELD = ".position"
        // the forms of an entry as a criterion (`wordForms.normalizedForm`): a paradigm is rows, so
        // it is reached through a node, not through one value field any more
        const val WORD_FORMS_NODE = ".wordForms"
        const val NORMALIZED_FORM_FIELD = ".normalizedForm"
        const val PRIORITY_FIELD = ".priority"
        const val PART_OF_SPEECH_FIELD = ".partOfSpeech"
        const val PART_OF_SPEECH_SUB_TYPE_FIELD = ".partOfSpeechSubType"
        const val MEANINGS_COUNT_FIELD = ".meaningsCount"
        const val BASES_FIELD = "${BASE_NODE}s"
        const val DERIVATIVES_FIELD = ".derivatives"
        const val TYPE_FIELD = ".type"
        const val FILE_NAME = ".fileName"
    }
}
