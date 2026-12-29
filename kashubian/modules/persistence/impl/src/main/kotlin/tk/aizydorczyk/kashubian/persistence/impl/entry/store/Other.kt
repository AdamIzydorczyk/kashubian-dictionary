package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "other")
data class Other(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "other_id_generator")
    @SequenceGenerator(name = "other_id_generator", sequenceName = "other_id_sequence", allocationSize = 1)
    override var id: Long,
    val note: String?,
    @Column(name = "other_id")
    var other: Long,
    @Column(name = "kashubian_entry_id")
    var kashubianEntry: Long

) : ChildEntity {
    override fun setParentId(parentId: Long) {
        kashubianEntry = parentId
    }
}
