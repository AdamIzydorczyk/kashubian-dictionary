package tk.aizydorczyk.kashubian.persistence.impl.entry.command

import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.jooq.DSLContext
import org.jooq.JSONB
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.impl.entry.jsonb
import tk.aizydorczyk.kashubian.persistence.impl.entry.nextIdField
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.EventRecord
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.EVENT_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.EVENT
import java.time.LocalDateTime

/** The event log: append in the same transaction as the write it records, read back whole
 *  for data recreation. */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryEventStoreImpl(private val dsl: DSLContext,
    private val objectMapper: ObjectMapper) : KashubianEntryEventStore {

    override fun recordEvent(eventType: String, eventVersion: Int, invokedAt: LocalDateTime,
        invokedBy: String, payload: ObjectNode?) {
        dsl.insertInto(EVENT)
                .set(EVENT.ID, nextIdField(EVENT_ID_SEQUENCE))
                .set(EVENT.INVOKED_BY, invokedBy)
                .set(EVENT.INVOKED_AT, invokedAt)
                .set(EVENT.EVENT_TYPE, eventType)
                .set(EVENT.EVENT_VERSION, eventVersion)
                .set(EVENT.EVENT_, jsonb(payload))
                .execute()
    }

    override fun countEvents(): Long = dsl.fetchCount(EVENT).toLong()

    override fun findAllEvents(): List<EventRecord> =
            dsl.select(EVENT.EVENT_TYPE, EVENT.EVENT_VERSION, EVENT.INVOKED_AT, EVENT.INVOKED_BY,
                    EVENT.EVENT_)
                    .from(EVENT)
                    .orderBy(EVENT.ID)
                    .fetch {
                        EventRecord(eventType = it.get(EVENT.EVENT_TYPE),
                                eventVersion = it.get(EVENT.EVENT_VERSION),
                                invokedAt = it.get(EVENT.INVOKED_AT),
                                invokedBy = it.get(EVENT.INVOKED_BY),
                                payload = objectNode(it.get(EVENT.EVENT_)))
                    }

    private fun objectNode(jsonb: JSONB?): ObjectNode? =
        jsonb?.let { objectMapper.readTree(it.data()) as? ObjectNode }
}
