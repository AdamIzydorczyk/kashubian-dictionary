package tk.aizydorczyk.kashubian.entry.impl.command

import tools.jackson.databind.ObjectMapper
import org.springframework.scheduling.annotation.Async
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional
import org.springframework.transaction.event.TransactionalEventListener
import tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEvent
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Event
import jakarta.persistence.EntityManager


@Component
internal class TransactionEventListener(
    val entityManager: EntityManager,
    val objectMapper: ObjectMapper) {

    @Async
    @TransactionalEventListener
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun handleEvent(event: KashubianEntryApplicationEvent) {
        entityManager.persist(Event(event = objectMapper.valueToTree(event),
                eventType = event.eventType(),
                invokedAt = event.auditingInformation.executionTime,
                invokedBy = event.auditingInformation.userName))
    }
}