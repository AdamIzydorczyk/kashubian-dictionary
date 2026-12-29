package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore

internal class KashubianEntrySoundFileRemover(private val store: KashubianEntrySoundFileStore) {
    fun remove(entryId: Long) = store.removeSoundFileByEntryId(entryId)
}
