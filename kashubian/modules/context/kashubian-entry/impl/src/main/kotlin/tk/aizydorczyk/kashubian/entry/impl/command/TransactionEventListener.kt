package tk.aizydorczyk.kashubian.entry.impl.command

import tools.jackson.databind.ObjectMapper
import org.springframework.scheduling.annotation.Async
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional
import org.springframework.transaction.event.TransactionalEventListener
import tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEvent
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore


@Component
internal class TransactionEventListener(
    val store: KashubianEntryEventStore,
    val objectMapper: ObjectMapper) {

    @Async
    @TransactionalEventListener
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun handleEvent(event: KashubianEntryApplicationEvent) {
        store.recordEvent(event.eventType(),
                event.auditingInformation.executionTime,
                event.auditingInformation.userName,
                objectMapper.valueToTree(event))
    }
}
