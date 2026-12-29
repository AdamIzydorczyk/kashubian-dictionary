package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class MeaningDraft(
    val id: Long,
    val translation: TranslationDraft?,
    // the one text of the aggregate that may not be absent: `MeaningDto` requires a definition in
    // at least one language, and `validate_meaning_definition_exists` asks it again at commit
    val definition: LocalizedText?,
    val origin: String?,
    val hyperonym: Long?,
    val proverbs: List<ProverbDraft>,
    val idioms: List<IdiomDraft>,
    val quotes: List<QuoteDraft>,
    val examples: List<ExampleDraft>,
    val synonyms: List<SynonymDraft>,
    val antonyms: List<AntonymDraft>,
    val kashubianEntry: Long
)

data class TranslationDraft(
    val id: Long,
    val polish: String?,
    val normalizedPolish: String?,
    val english: String?,
    val normalizedEnglish: String?,
    val german: String?,
    val normalizedGerman: String?,
    val ukrainian: String?,
    val normalizedUkrainian: String?,
    val meaning: Long
)
