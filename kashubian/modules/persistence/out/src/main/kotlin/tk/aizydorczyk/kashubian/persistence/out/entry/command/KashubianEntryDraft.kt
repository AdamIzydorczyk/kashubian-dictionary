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
    val note: tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText?,
    val priority: Boolean,
    val partOfSpeech: tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType?,
    val partOfSpeechSubType: tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType?,
    val variation: tools.jackson.databind.node.ObjectNode?,
    val base: Long?,
    val meanings: List<MeaningDraft>,
    val others: List<OtherDraft>
)
