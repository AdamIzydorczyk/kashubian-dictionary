package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord

internal class KashubianEntrySoundFileDownloader(private val store: KashubianEntrySoundFileStore) {
    fun download(entryId: Long): SoundFileRecord = store.findSoundFileByEntryId(entryId)
}
