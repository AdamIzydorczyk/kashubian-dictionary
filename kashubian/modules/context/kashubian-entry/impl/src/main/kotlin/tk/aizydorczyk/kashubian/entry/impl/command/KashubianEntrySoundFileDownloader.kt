package tk.aizydorczyk.kashubian.entry.impl.command

import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord

internal class KashubianEntrySoundFileDownloader(private val findSoundFileByEntryIdFunction: (Long) -> SoundFileRecord) {
    fun download(entryId: Long): SoundFileRecord =
        findSoundFileByEntryIdFunction.invoke(entryId)
}
