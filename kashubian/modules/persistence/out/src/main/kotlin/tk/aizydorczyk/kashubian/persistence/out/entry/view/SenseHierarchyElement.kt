package tk.aizydorczyk.kashubian.persistence.out.entry.view

import com.fasterxml.jackson.annotation.JsonAlias
import com.fasterxml.jackson.annotation.JsonProperty
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One sense in a hierarchy walk (`find_hyperonyms`/`find_hyponyms`), with the entry the walk
 * reached it through and the word of that entry — what the cycle guards need to say which entry a
 * sense belongs to.
 *
 * The json key was `meaning_id`, the attribute name `meaning_hierarchy_element` having carried it
 * since V1_0_1 while the value was a *sense* id from `V1_0_18__sense.sql` on. `V1_0_46__…`
 * renamed the SQL element to `sense_hierarchy_element` and emits `sense_id`; `meaning_id` is still
 * emitted beside it, equal in value, so a reader that has not moved keeps reading — the alias is
 * the half that has not moved.
 */
data class SenseHierarchyElement(@JsonProperty("sense_id") @JsonAlias("meaning_id") val senseId: Long,
    // as the functions return it: the sense's definition in every language it has one, not one
    // language chosen in the database
    val definition: LocalizedText,
    @JsonProperty("entry_id") val entryId: Long,
    val word: String)
