package tk.aizydorczyk.kashubian.persistence.impl.entry.store

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.FetchType
import jakarta.persistence.GeneratedValue
import jakarta.persistence.GenerationType.SEQUENCE
import jakarta.persistence.Id
import jakarta.persistence.JoinColumn
import jakarta.persistence.OneToMany
import jakarta.persistence.SequenceGenerator
import jakarta.persistence.Table

@Entity
@Table(name = "meaning")
data class Meaning(
    @Id
    @GeneratedValue(strategy = SEQUENCE, generator = "meaning_id_generator")
    @SequenceGenerator(name = "meaning_id_generator", sequenceName = "meaning_id_sequence", allocationSize = 1)
    override var id: Long,
    @Transient
    var translation: Translation?,
    val definition: String? = null,
    val origin: String? = null,
    @Column(name = "hyperonym_id")
    var hyperonym: Long? = null,
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val proverbs: MutableList<Proverb> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val idioms: MutableList<Idiom> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val quotes: MutableList<Quote> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val examples: MutableList<Example> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val synonyms: MutableList<Synonym> = mutableListOf(),
    @OneToMany(fetch = FetchType.EAGER)
    @JoinColumn(name = "meaning_id", insertable = false, updatable = false, nullable = false)
    val antonyms: MutableList<Antonym> = mutableListOf(),
    @Column(name = "kashubian_entry_id")
    var kashubianEntry: Long
) : ChildEntity {
    override fun setParentId(parentId: Long) {
        kashubianEntry = parentId
    }
}
