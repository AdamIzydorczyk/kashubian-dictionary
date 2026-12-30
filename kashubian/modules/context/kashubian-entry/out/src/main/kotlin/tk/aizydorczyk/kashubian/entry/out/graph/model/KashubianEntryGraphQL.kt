package tk.aizydorczyk.kashubian.entry.out.graph.model

import tools.jackson.databind.JsonNode


data class KashubianEntryGraphQL(
    val id: Long,
    val word: String?,
    val normalizedWord: String?,
    // the homograph facts (D7 of HOMOGRAPH_PLAN.md): this entry's sense number within its exact
    // word, how many entries share the word, and how many senses (definitions) the word has
    // across them all (the D9 badge). Numbers, never a composed label.
    val homographNumber: Int? = null,
    val homographTotal: Int? = null,
    val wordMeaningsCount: Long? = 0L,
    val note: LocalizedTextGraphQL?,
    val priority: Boolean?,
    val partOfSpeech: String?,
    val partOfSpeechSubType: String?,
    var base: KashubianEntrySimplifiedGraphQL? = null,
    val bases: JsonNode?,
    val derivatives: JsonNode?,
    val meaningsCount: Long? = 0L,
    var soundFile: SoundFileGraphQL? = null,
    val wordForms: MutableSet<WordFormGraphQL> = mutableSetOf(),
    val others: MutableSet<OtherGraphQL> = mutableSetOf(),
    // the entry's senses in the order it lists them: each row is a link (SENSE_PLAN.md D1),
    // and that order is `position`, the number a reader is shown
    val meanings: MutableSet<MeaningLinkGraphQL> = mutableSetOf()
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is KashubianEntryGraphQL) return false
        if (id != other.id) return false
        return true
    }

    override fun hashCode(): Int {
        return id.hashCode()
    }
}