package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import tools.jackson.databind.node.ObjectNode
import org.hibernate.annotations.JdbcTypeCode
import org.hibernate.type.SqlTypes
import java.time.LocalDateTime
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "event")
data class Event(
    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "event_id_generator")
    @SequenceGenerator(name = "event_id_generator",
            sequenceName = "event_id_sequence",
            allocationSize = 1)
    val id: Long = 0L,
    val invokedBy: String,
    val invokedAt: LocalDateTime,
    val eventType: String,
    @JdbcTypeCode(SqlTypes.JSON)
    val event: ObjectNode?
)
