package tk.aizydorczyk.kashubian.entry.impl.mapping

import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.command.AntonymDto
import tk.aizydorczyk.kashubian.entry.out.command.ExampleDto
import tk.aizydorczyk.kashubian.entry.out.command.IdiomDto
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.entry.out.command.OtherDto
import tk.aizydorczyk.kashubian.entry.out.command.ProverbDto
import tk.aizydorczyk.kashubian.entry.out.command.QuoteDto
import tk.aizydorczyk.kashubian.entry.out.command.SynonymDto
import tk.aizydorczyk.kashubian.entry.out.command.TranslationDto
import tk.aizydorczyk.kashubian.persistence.out.entry.command.AntonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.ExampleDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.IdiomDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.KashubianEntryDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.MeaningDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.OtherDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.ProverbDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.QuoteDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SynonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.TranslationDraft

/**
 * Maps the command contract onto the store's write model (the drafts). Hand-written
 * (plan §D5, now against drafts): the JPA entities are private to the persistence adapter,
 * and derived (`normalized*`) fields stay null here — the commands fill them, exactly as
 * the entity mapping left them for Creator/Updater to do.
 */
@Component
internal class KashubianEntryMapper {

    fun toDraft(dto: KashubianEntryDto): KashubianEntryDraft = KashubianEntryDraft(
            id = 0,
            createdAt = null,
            modifiedAt = null,
            createdBy = null,
            modifiedBy = null,
            word = dto.word,
            normalizedWord = null,
            note = dto.note?.toLocalizedText(),
            priority = dto.priority,
            partOfSpeech = dto.partOfSpeech,
            partOfSpeechSubType = dto.partOfSpeechSubType,
            variation = dto.variation,
            base = dto.base,
            meanings = dto.meanings.map { toDraft(it) },
            others = dto.others.mapNotNull { otherDtoToDraft(it) }
    )

    fun toDraft(dto: ProverbDto): ProverbDraft = ProverbDraft(0, dto.proverb, dto.note?.toLocalizedText(), 0)

    fun otherDtoToDraft(otherDto: OtherDto?): OtherDraft? =
        otherDto?.let {
            OtherDraft(
                    0L,
                    it.note?.toLocalizedText(),
                    it.entryId,
                    0L
            )
        }

    fun synonymDtoToDraft(synonymDto: SynonymDto?): SynonymDraft? =
        synonymDto?.let {
            SynonymDraft(
                    0L,
                    it.note?.toLocalizedText(),
                    it.meaningId,
                    0L
            )
        }

    fun antonymDtoToDraft(antonymDto: AntonymDto?): AntonymDraft? =
        antonymDto?.let {
            AntonymDraft(
                    0L,
                    it.note?.toLocalizedText(),
                    it.meaningId,
                    0L
            )
        }

    private fun toDraft(dto: MeaningDto): MeaningDraft = MeaningDraft(
            id = 0,
            translation = dto.translation?.let { toDraft(it) },
            definition = dto.definition?.toLocalizedText(),
            origin = dto.origin,
            hyperonym = dto.hyperonym,
            proverbs = dto.proverbs.map { toDraft(it) },
            idioms = dto.idioms.map { toDraft(it) },
            quotes = dto.quotes.map { toDraft(it) },
            examples = dto.examples.map { toDraft(it) },
            synonyms = dto.synonyms.mapNotNull { synonymDtoToDraft(it) },
            antonyms = dto.antonyms.mapNotNull { antonymDtoToDraft(it) },
            kashubianEntry = 0
    )

    private fun toDraft(dto: TranslationDto): TranslationDraft = TranslationDraft(
            id = 0,
            polish = dto.polish,
            normalizedPolish = null,
            english = dto.english,
            normalizedEnglish = null,
            german = dto.german,
            normalizedGerman = null,
            ukrainian = dto.ukrainian,
            normalizedUkrainian = null,
            meaning = 0
    )

    private fun toDraft(dto: IdiomDto): IdiomDraft = IdiomDraft(0, dto.idiom, dto.note?.toLocalizedText(), 0)

    private fun toDraft(dto: QuoteDto): QuoteDraft = QuoteDraft(0, dto.quote, dto.note?.toLocalizedText(), 0)

    private fun toDraft(dto: ExampleDto): ExampleDraft = ExampleDraft(0, dto.example, dto.note?.toLocalizedText(), 0)
}
