package tk.aizydorczyk.kashubian.entry.impl.command

import tools.jackson.databind.ObjectMapper
import org.springframework.stereotype.Component
import org.springframework.transaction.event.TransactionPhase.BEFORE_COMMIT
import org.springframework.transaction.event.TransactionalEventListener
import tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEvent
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore


/**
 * The event sink: the recorded operation becomes a row of the event log *inside* the
 * transaction that made the change (`BEFORE_COMMIT`, no separate transaction, no other
 * thread). The log is the only recovery path, so an append either commits with the write
 * or rolls back with it — it can never fall behind the data, and event ids are taken in
 * commit order.
 *
 * `fallbackExecution` stays false on purpose: a write outside a transaction has nothing for
 * the append to be atomic with, so the contract is that every write path runs in one (the
 * REST adapter wraps every mutation in `TransactionSupport`, and the specs of P1 pin this).
 */
@Component
internal class TransactionEventListener(
    val store: KashubianEntryEventStore,
    val objectMapper: ObjectMapper) {

    @TransactionalEventListener(phase = BEFORE_COMMIT)
    fun handleEvent(event: KashubianEntryApplicationEvent) {
        store.recordEvent(event.eventType(),
                event.eventVersion(),
                event.auditingInformation.executionTime,
                event.auditingInformation.userName,
                objectMapper.valueToTree(event))
    }
}
