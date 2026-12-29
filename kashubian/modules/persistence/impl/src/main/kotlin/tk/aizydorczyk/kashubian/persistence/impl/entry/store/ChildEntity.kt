package tk.aizydorczyk.kashubian.persistence.impl.entry.store

interface ChildEntity : BaseEntity {
    fun setParentId(parentId: Long)
}