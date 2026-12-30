package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SenseDraft
import tk.aizydorczyk.kashubian.shared.normalize

/**
 * The derived search keys are computed by the aggregate before handing the draft down: the store
 * persists exactly what it is given. (This used to live in the entities'
 * `copyWitchNormalizedFieldsAndAssignedId`; the id assignment moved to the store.)
 *
 * The rule is one rule — `shared.normalize`, the Kotlin side of the pair whose SQL twin is
 * `public.normalize_text()`, held equal by `NormalizedTextMatchesTheSearchRule`. It reaches every
 * key the write model stores: the entry's word, and one key per *translation row*, because a row
 * is one target word (D4 of SENSE_PLAN.md) and a reader's typed term is matched against it.
 */
fun KashubianEntryDraft.withNormalizedFields(): KashubianEntryDraft = copy(
        normalizedWord = word?.normalize(),
        meanings = meanings.map { link -> link.copy(sense = link.sense?.withNormalizedTranslations()) })

private fun SenseDraft.withNormalizedTranslations(): SenseDraft =
        copy(translations = translations.map { row ->
                row.copy(normalizedText = row.text.normalize())
        })
