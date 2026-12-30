package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * One target word taken away from one sense, as the log records it (contract version 6) — the
 * pair of `AddSenseTranslationEvent`, and the reason a machine answer that was approved and then
 * found wrong can be undone without editing the database by hand.
 *
 * `entryIds` means what it means in the add event: the articles that pointed at the sense when
 * the word was removed.
 */
data class RemoveSenseTranslationEvent(
    val senseId: Long,
    val entryIds: List<Long>,
    val language: DictionaryTextLanguage,
    val text: String,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val REMOVE_SENSE_TRANSLATION = "REMOVE_SENSE_TRANSLATION"
    }

    override fun eventType(): String = REMOVE_SENSE_TRANSLATION
}
