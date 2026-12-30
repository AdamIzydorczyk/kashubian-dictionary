package tk.aizydorczyk.kashubian.entry.out.events

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/**
 * One target word written on one sense, as the log records it (contract version 6).
 *
 * The reason this is a recorded operation and not a silent row: the event log is the only
 * recovery path of this application, so a write that is not in the log is a state the next start
 * cannot rebuild. The payload names the sense, the word and the entries that were pointing at
 * that sense when the word was written — a sense is shared (D7), so those are the articles a
 * replay is restoring when it applies this, and naming them here is what lets it say which.
 *
 * The word is recorded as text, not as a search key: the key is derived from the text by one rule
 * (`shared.normalize`), and a log that stored both could disagree with itself.
 */
data class AddSenseTranslationEvent(
    val senseId: Long,
    val entryIds: List<Long>,
    val language: DictionaryTextLanguage,
    val text: String,
    override val auditingInformation: AuditingInformation) : KashubianEntryApplicationEvent {
    companion object {
        /** The `event_type` this contract is recorded under. */
        const val ADD_SENSE_TRANSLATION = "ADD_SENSE_TRANSLATION"
    }

    override fun eventType(): String = ADD_SENSE_TRANSLATION
}
