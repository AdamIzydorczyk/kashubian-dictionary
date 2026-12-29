package tk.aizydorczyk.kashubian.persistence.out.entry.view

import com.fasterxml.jackson.annotation.JsonProperty

data class EntryHierarchyElement(@JsonProperty("entry_id") val entryId: Long, val word: String)
