package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord

internal class KashubianEntrySoundFileDownloader(private val store: KashubianEntryStore) {
    fun download(entryId: Long): SoundFileRecord = store.findSoundFileByEntryId(entryId)
}
