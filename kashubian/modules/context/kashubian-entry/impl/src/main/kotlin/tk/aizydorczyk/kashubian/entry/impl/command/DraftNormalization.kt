package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.MeaningDraft
import tk.aizydorczyk.kashubian.shared.normalize

/**
 * The derived `normalized*` columns are computed by the aggregate before handing the draft
 * down: the store persists exactly what it is given. (This used to live in the entities'
 * `copyWitchNormalizedFieldsAndAssignedId`; the id assignment moved to the store.)
 */
fun KashubianEntryDraft.withNormalizedFields(): KashubianEntryDraft = copy(
        normalizedWord = word?.normalize(),
        meanings = meanings.map { it.withNormalizedTranslation() })

private fun MeaningDraft.withNormalizedTranslation(): MeaningDraft =
    copy(translation = translation?.let { t ->
        t.copy(
                normalizedPolish = t.polish?.normalize(),
                normalizedEnglish = t.english?.normalize(),
                normalizedGerman = t.german?.normalize(),
                normalizedUkrainian = t.ukrainian?.normalize())
    })
