package tk.aizydorczyk.kashubian.persistence.out.entry.view

import com.fasterxml.jackson.annotation.JsonProperty
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

data class MeaningHierarchyElement(@JsonProperty("meaning_id") val meaningId: Long,
    // as `find_hyperonyms`/`find_hyponyms` return it: the meaning's definition in every language
    // it has one, not one language chosen in the database
    val definition: LocalizedText,
    @JsonProperty("entry_id") val entryId: Long,
    val word: String)
