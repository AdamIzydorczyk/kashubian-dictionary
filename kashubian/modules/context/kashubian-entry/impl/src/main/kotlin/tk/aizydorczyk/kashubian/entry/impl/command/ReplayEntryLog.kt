package tk.aizydorczyk.kashubian.entry.impl.command

import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import tk.aizydorczyk.kashubian.entry.impl.mapping.KashubianEntryMapper
import tk.aizydorczyk.kashubian.entry.out.events.AddSenseTranslationEvent
import tk.aizydorczyk.kashubian.entry.out.events.CreateEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.DeleteEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.DeleteSoundFileEvent
import tk.aizydorczyk.kashubian.entry.out.events.EVENT_CONTRACT_VERSION
import tk.aizydorczyk.kashubian.entry.out.events.RemoveSenseTranslationEvent
import tk.aizydorczyk.kashubian.entry.out.events.UpdateEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.UploadSoundFileEvent
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EventRecord
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import java.util.Base64.getDecoder

/**
 * Recreates the materialized state of the aggregate from the event log (D4 of
 * EVENT_LOG_PLAN.md): every recorded operation becomes the command that performed it.
 *
 * The log is the trusted source. Its payloads were recorded from requests the REST contract
 * accepted, so this path runs no Bean-Validation (its validators ask for a request, and a
 * recovery runs at startup), and it publishes no events — replaying the log through the
 * operations that record events would double the log on every recovery. The audit of a replayed
 * write is the audit recorded with it, in the row's own columns.
 *
 * Recovery takes its ids from the log, not from the sequences: a recorded create is restored
 * under the ids that write produced, and the id sequences are moved past the stored data at the
 * end, so the next write continues where the restored data ends.
 *
 * Anything that cannot be replayed is an error rather than a skipped row — a contract version
 * this build does not read, an event type it does not know, a payload it cannot read — because a
 * half-replayed database is a state the next start would silently accept.
 */
internal class ReplayEntryLog(
    private val eventStore: KashubianEntryEventStore,
    private val entryStore: KashubianEntryStore,
    private val entryMapper: KashubianEntryMapper,
    private val creator: KashubianEntryCreator,
    private val updater: KashubianEntryUpdater,
    private val remover: KashubianEntryRemover,
    private val uploader: KashubianEntrySoundFileUploader,
    private val fileRemover: KashubianEntrySoundFileRemover,
    private val translationWriter: SenseTranslationWriter,
    private val objectMapper: ObjectMapper) {

    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    fun replay() {
        val records = eventStore.findAllEvents()
        logger.info("Replaying ${records.size} recorded operations")
        records.forEach { replay(it) }
        entryStore.moveIdSequencesPastStoredIds()
        logger.info("Replayed ${records.size} recorded operations")
    }

    private fun replay(record: EventRecord) {
        if (record.eventVersion != EVENT_CONTRACT_VERSION) {
            throw IllegalStateException(
                    "legacy event log: the recorded '${record.eventType}' is of event contract " +
                            "version ${record.eventVersion}, this build replays version " +
                            "$EVENT_CONTRACT_VERSION - recreate the data from the seed, or replay " +
                            "the log with the version that wrote it")
        }
        val auditingInformation = AuditingInformation(record.invokedBy, record.invokedAt)
        when (record.eventType) {
            CreateEntryEvent.CREATE_ENTRY -> {
                val created = read(record, CreateEntryEvent::class.java, auditingInformation)
                // the recorded sense number rides into the draft: recovery restores it, it does
                // not re-derive it (D5 of HOMOGRAPH_PLAN.md) — the numbers of the migrated groups
                // came from the migration, not from this log
                creator.restore(
                        entryMapper.toDraft(created.entryDto)
                                .copy(homographNumber = created.homographNumber),
                        auditingInformation, created.entryId, created.meaningIds, created.senseIds)
            }
            UpdateEntryEvent.UPDATE_ENTRY -> {
                val updated = read(record, UpdateEntryEvent::class.java, auditingInformation)
                // the senses this update left the entry's links pointing at are restored under
                // those ids: since D8, later payloads address senses by id, and a replay handing
                // out new ones would attach them to other senses
                updater.restore(updated.entryId, entryMapper.toDraft(updated.entryDto),
                        auditingInformation, updated.senseIds)
            }
            DeleteEntryEvent.DELETE_ENTRY ->
                remover.remove(read(record, DeleteEntryEvent::class.java,
                        auditingInformation).entryId)
            DeleteSoundFileEvent.DELETE_SOUND_FILE ->
                fileRemover.remove(read(record, DeleteSoundFileEvent::class.java,
                        auditingInformation).entryId)
            UploadSoundFileEvent.UPLOAD_SOUND_FILE -> {
                val uploaded = read(record, UploadSoundFileEvent::class.java, auditingInformation)
                uploader.upload(uploaded.entryId, uploaded.originalFilename, uploaded.contentType,
                        getDecoder().decode(uploaded.encodedFile), auditingInformation)
            }
            AddSenseTranslationEvent.ADD_SENSE_TRANSLATION -> {
                val added = read(record, AddSenseTranslationEvent::class.java, auditingInformation)
                // the row is written again, not the entry: the sense this word belongs to was made
                // by an earlier record in this same log, which is why replaying in order is enough
                translationWriter.add(added.senseId, added.language, added.text)
            }
            RemoveSenseTranslationEvent.REMOVE_SENSE_TRANSLATION -> {
                val removed = read(record, RemoveSenseTranslationEvent::class.java, auditingInformation)
                translationWriter.remove(removed.senseId, removed.language, removed.text)
            }
            else -> throw IllegalStateException(
                    "the event log cannot be replayed: '${record.eventType}' is no operation this " +
                            "build knows - the log was written by another version of the event " +
                            "contract, and skipping a recorded operation would quietly lose it")
        }
    }

    /**
     * The payload as its event class, with the audit of the row handed to it: the audit lives
     * in the row's columns, not in the payload, and the property is write-only for Jackson —
     * so this injection is how the event object gets the audit its shape declares. A row
     * recorded by an earlier build that embedded an audit in its payload is overwritten here:
     * the columns win.
     */
    private fun <T> read(record: EventRecord, asType: Class<T>,
        auditingInformation: AuditingInformation): T {
        val payload = record.payload ?: throw IllegalStateException(
                "the recorded '${record.eventType}' has no payload - the event log is corrupt")
        return objectMapper.treeToValue(withAuditOf(payload, auditingInformation), asType)
    }

    private fun withAuditOf(payload: ObjectNode,
        auditingInformation: AuditingInformation): ObjectNode {
        val payloadWithAudit = payload.deepCopy()
        payloadWithAudit.set("auditingInformation", objectMapper.valueToTree(auditingInformation))
        return payloadWithAudit
    }
}
