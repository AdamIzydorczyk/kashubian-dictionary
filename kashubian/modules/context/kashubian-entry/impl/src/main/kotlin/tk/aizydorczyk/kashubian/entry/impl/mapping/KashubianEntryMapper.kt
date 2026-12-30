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
import tk.aizydorczyk.kashubian.entry.out.command.SenseDto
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
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SenseDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.SynonymDraft
import tk.aizydorczyk.kashubian.persistence.out.entry.command.TranslationRowDraft

/**
 * Maps the command contract onto the store's write model (the drafts). Hand-written
 * (plan §D5, now against drafts): the JPA entities are private to the persistence adapter,
 * and derived (`normalized*`) fields stay null here — the commands fill them, exactly as
 * the entity mapping left them for Creator/Updater to do.
 *
 * D8's two ways of addressing a sense map straight through, because the draft says the same
 * thing the payload does: `senseId` is a link to a sense that exists, an inline `sense` is a
 * sense to write. Nothing here decides which one a write means — `SenseAddressedExactlyOneWay`
 * already refused a payload that names both or neither, and the store reads the half that is
 * filled. An id is never invented in this file either: not for a sense, not for a link, not for
 * a child row (the drafts next to the store's interface carry no such fields), so a recovery can
 * hand its recorded ids to the store and have them mean the same rows.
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

    fun toDraft(dto: ProverbDto): ProverbDraft = ProverbDraft(dto.proverb, dto.note?.toLocalizedText())

    fun otherDtoToDraft(otherDto: OtherDto?): OtherDraft? =
        otherDto?.let {
            OtherDraft(
                    other = it.entryId,
                    note = it.note?.toLocalizedText()
            )
        }

    fun synonymDtoToDraft(synonymDto: SynonymDto?): SynonymDraft? =
        synonymDto?.let {
            SynonymDraft(
                    synonym = it.senseId,
                    note = it.note?.toLocalizedText()
            )
        }

    fun antonymDtoToDraft(antonymDto: AntonymDto?): AntonymDraft? =
        antonymDto?.let {
            AntonymDraft(
                    antonym = it.senseId,
                    note = it.note?.toLocalizedText()
            )
        }

    private fun toDraft(dto: MeaningDto): MeaningDraft = MeaningDraft(
            position = requireNotNull(dto.position) {
                "a meaning link needs the position it stands at"
            },
            senseId = dto.senseId,
            sense = dto.sense?.let { toDraft(it) }
    )

    private fun toDraft(dto: SenseDto): SenseDraft = SenseDraft(
            translations = dto.translations.map { toDraft(it) },
            definition = dto.definition?.toLocalizedText(),
            origin = dto.origin,
            hyperonym = dto.hyperonym,
            proverbs = dto.proverbs.map { toDraft(it) },
            idioms = dto.idioms.map { toDraft(it) },
            quotes = dto.quotes.map { toDraft(it) },
            examples = dto.examples.map { toDraft(it) },
            synonyms = dto.synonyms.mapNotNull { synonymDtoToDraft(it) },
            antonyms = dto.antonyms.mapNotNull { antonymDtoToDraft(it) }
    )

    private fun toDraft(dto: TranslationDto): TranslationRowDraft = TranslationRowDraft(
            language = requireNotNull(dto.language) { "a translation row names its language" },
            text = requireNotNull(dto.text) { "a translation row names the word it translates" }
    )

    private fun toDraft(dto: IdiomDto): IdiomDraft = IdiomDraft(dto.idiom, dto.note?.toLocalizedText())

    private fun toDraft(dto: QuoteDto): QuoteDraft = QuoteDraft(dto.quote, dto.note?.toLocalizedText())

    private fun toDraft(dto: ExampleDto): ExampleDraft = ExampleDraft(dto.example, dto.note?.toLocalizedText())
}
