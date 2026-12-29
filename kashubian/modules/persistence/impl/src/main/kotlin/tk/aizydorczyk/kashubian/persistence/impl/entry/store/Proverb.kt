package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "proverb")
data class Proverb(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "proverb_id_generator")
    @SequenceGenerator(name = "proverb_id_generator", sequenceName = "proverb_id_sequence", allocationSize = 1)
    override var id: Long,
    val proverb: String,
    val note: String,
    @Column(name = "meaning_id")
    var meaning: Long
) : ChildEntity {
    override fun setParentId(parentId: Long) {
        meaning = parentId
    }
}
