package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.view.EventRecord
import java.time.LocalDateTime
import tools.jackson.databind.node.ObjectNode

/**
 * The append-only event log of the application: commands append through the event sink,
 * the data recreation reads the whole log back.
 */
interface KashubianEntryEventStore {

    /** Appends one row to the event log; the payload is kept as the given json tree, and
     *  `eventVersion` says which version of the event contract that tree is a snapshot of. */
    fun recordEvent(eventType: String, eventVersion: Int, invokedAt: LocalDateTime,
        invokedBy: String, payload: ObjectNode?)

    fun countEvents(): Long

    fun findAllEvents(): List<EventRecord>
}
