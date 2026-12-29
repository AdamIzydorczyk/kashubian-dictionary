package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.impl.entry.store.SoundFile

class KashubianEntrySoundFileDownloader(private val findSoundFileByEntryIdFunction: (Long) -> SoundFile) {
    fun download(entryId: Long): SoundFile =
        findSoundFileByEntryIdFunction.invoke(entryId)
}
