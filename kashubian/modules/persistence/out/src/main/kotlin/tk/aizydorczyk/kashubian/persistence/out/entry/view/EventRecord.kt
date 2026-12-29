package tk.aizydorczyk.kashubian.persistence.out.entry.view

/**
 * One row of the event log as the store exposes it: the payload stays a json tree, only the
 * aggregate that reads it (the replay in `ReplayEntryLog`) knows its event classes.
 * `eventVersion` is the version of the event contract the payload is a snapshot of — rows
 * recorded before that column existed read back as version 1.
 */
data class EventRecord(val eventType: String, val eventVersion: Int,
    val invokedAt: java.time.LocalDateTime,
    val invokedBy: String,
    val payload: tools.jackson.databind.node.ObjectNode?)
