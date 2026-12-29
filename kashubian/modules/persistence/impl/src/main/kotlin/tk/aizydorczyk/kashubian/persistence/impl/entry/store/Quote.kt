package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "quote")
data class Quote(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "quote_id_generator")
    @SequenceGenerator(name = "quote_id_generator", sequenceName = "quote_id_sequence", allocationSize = 1)
    override var id: Long,
    val quote: String,
    val note: String,
    @Column(name = "meaning_id")
    var meaning: Long
) : ChildEntity {
    override fun setParentId(parentId: Long) {
        meaning = parentId
    }
}
