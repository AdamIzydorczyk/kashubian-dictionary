package tk.aizydorczyk.kashubian.persistence.out.entry.view

data class SoundFileRecord(val entryId: Long, val fileName: String, val type: String, val file: ByteArray)
