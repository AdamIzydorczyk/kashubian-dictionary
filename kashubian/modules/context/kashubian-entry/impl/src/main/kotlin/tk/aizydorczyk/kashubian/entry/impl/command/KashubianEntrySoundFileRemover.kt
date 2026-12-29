package tk.aizydorczyk.kashubian.entry.impl.command

internal class KashubianEntrySoundFileRemover(private val removeSoundFileByEntryIdFunction: (Long) -> Unit) {
    fun remove(entryId: Long) {
        removeSoundFileByEntryIdFunction.invoke(entryId)
    }
}