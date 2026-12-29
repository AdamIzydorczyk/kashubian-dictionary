package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore

internal class KashubianEntrySoundFileRemover(private val store: KashubianEntryStore) {
    fun remove(entryId: Long) = store.removeSoundFileByEntryId(entryId)
}
