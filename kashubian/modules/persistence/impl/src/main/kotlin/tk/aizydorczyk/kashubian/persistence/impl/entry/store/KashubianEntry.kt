package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import tools.jackson.databind.node.ObjectNode
import org.hibernate.annotations.JdbcTypeCode
import org.hibernate.type.SqlTypes
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType
import java.time.LocalDateTime
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.FetchType
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.JoinColumn
import jakarta.persistence.OneToMany
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "kashubian_entry")
data class KashubianEntry(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "kashubian_entry_id_generator")
    @SequenceGenerator(name = "kashubian_entry_id_generator",
            sequenceName = "kashubian_entry_id_sequence",
            allocationSize = 1)
    override var id: Long,
    var createdAt: LocalDateTime?,
    var modifiedAt: LocalDateTime?,
    var createdBy: String?,
    var modifiedBy: String?,
    val word: String?,
    @Column(unique = true)
    var normalizedWord: String?,
    val note: String?,
    val priority: Boolean,
    @Enumerated(EnumType.STRING)
    val partOfSpeech: PartOfSpeechType?,
    @Enumerated(EnumType.STRING)
    val partOfSpeechSubType: PartOfSpeechSubType?,
    @JdbcTypeCode(SqlTypes.JSON)
    var variation: ObjectNode?,
    @Column(name = "base_id")
    var base: Long? = null,
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "kashubian_entry_id", insertable = false, updatable = false, nullable = false)
    val meanings: MutableList<Meaning> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "kashubian_entry_id", insertable = false, updatable = false, nullable = false)
    val others: MutableList<Other> = mutableListOf()
) : BaseEntity