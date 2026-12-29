package tk.aizydorczyk.kashubian.entry.impl.command


internal class KashubianEntryRemover(private val deleteEntryByIdFunction: (Long) -> Unit) {
    fun remove(entryId: Long) {
        deleteEntryByIdFunction.invoke(entryId)
    }
}