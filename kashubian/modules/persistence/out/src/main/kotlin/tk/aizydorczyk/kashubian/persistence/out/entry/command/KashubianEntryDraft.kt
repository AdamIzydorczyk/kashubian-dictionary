package tk.aizydorczyk.kashubian.persistence.out.entry.command

/**
 * Write-model input of the store (`StoreContracts` in the plan): the entry aggregate as the
 * store receives it. Deliberately not the JPA entities - those stay private to
 * `persistence.impl`; normalization of the derived (`normalized*`) fields is the aggregate's
 * command's job, the store only persists what it is given.
 */
data class KashubianEntryDraft(
    val id: Long,
    val createdAt: java.time.LocalDateTime?,
    val modifiedAt: java.time.LocalDateTime?,
    val createdBy: String?,
    val modifiedBy: String?,
    val word: String?,
    val normalizedWord: String?,
    /**
     * The sense number of this article within its exact word (HOMOGRAPH_PLAN.md D4). `null`
     * means *take the next free one* — the store assigns it beside the ids, because "next free
     * number for this word" is a fact about rows, not a text transformation. Only a recorded
     * create (`CreateEntryEvent.homographNumber`, replay) hands a number in; the REST contract
     * never carries one, so no client can skip or duplicate it — that is how F4 happened.
     */
    val homographNumber: Int? = null,
    val note: tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText?,
    val priority: Boolean,
    val partOfSpeech: tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType?,
    val partOfSpeechSubType: tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType?,
    val variation: tools.jackson.databind.node.ObjectNode?,
    val base: Long?,
    val meanings: List<MeaningDraft>,
    val others: List<OtherDraft>
)
