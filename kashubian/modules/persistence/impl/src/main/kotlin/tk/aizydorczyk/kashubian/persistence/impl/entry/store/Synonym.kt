package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "synonym")
data class Synonym(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "synonym_id_generator")
    @SequenceGenerator(name = "synonym_id_generator", sequenceName = "synonym_id_sequence", allocationSize = 1)
    override var id: Long,
    val note: String?,
    @Column(name = "synonym_id")
    var synonym: Long,
    @Column(name = "meaning_id")
    var meaning: Long
) : ChildEntity {
    override fun setParentId(parentId: Long) {
        meaning = parentId
    }

}
