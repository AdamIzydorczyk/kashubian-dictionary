package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "idiom")
data class Idiom(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "idiom_id_generator")
    @SequenceGenerator(name = "idiom_id_generator",
            sequenceName = "idiom_id_sequence",
            allocationSize = 1)
    override var id: Long,
    val idiom: String,
    val note: String,
    @Column(name = "meaning_id")
    var meaning: Long) : ChildEntity {
    override fun setParentId(parentId: Long) {
        meaning = parentId
    }
}
