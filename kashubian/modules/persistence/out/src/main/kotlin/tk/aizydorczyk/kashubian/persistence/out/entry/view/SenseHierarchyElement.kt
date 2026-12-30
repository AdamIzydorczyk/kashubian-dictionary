package tk.aizydorczyk.kashubian.persistence.out.entry.view

import com.fasterxml.jackson.annotation.JsonProperty
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One sense in a hierarchy walk (`find_hyperonyms`/`find_hyponyms`), with the entry the walk
 * reached it through and the word of that entry — what the cycle guards need to say which entry a
 * sense belongs to.
 *
 * The json key is `meaning_id`, the attribute name `meaning_hierarchy_element` has had since
 * V1_0_1, while the value has been a *sense* id since `V1_0_18__sense.sql` moved the walk to the
 * `sense` table. The property says what it holds; the SQL type's attribute name is left alone,
 * because a name nothing outside these two functions and their guards reads is not worth a
 * migration — and if P5 ever shows a hierarchy walk to a client, it will name the field there.
 */
data class SenseHierarchyElement(@JsonProperty("meaning_id") val senseId: Long,
    // as the functions return it: the sense's definition in every language it has one, not one
    // language chosen in the database
    val definition: LocalizedText,
    @JsonProperty("entry_id") val entryId: Long,
    val word: String)
