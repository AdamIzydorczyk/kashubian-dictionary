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
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Antonym
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Example
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Idiom
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.KashubianEntry
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Meaning
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Other
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Proverb
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Quote
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Synonym
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.Translation

/**
 * Hand-written (pulls plan §D5 forward): MapStruct's kapt codegen no longer instantiates
 * these Kotlin entities reliably — Kotlin 2.x kapt stubs expose the no-arg constructor that
 * the kotlin-jpa plugin adds, and MapStruct then prefers "no-arg constructor + setters",
 * silently dropping every `val` (constructor-only) property. Parent ids and normalized
 * columns are filled in later by KashubianEntryCreator/Updater, so everything relational
 * is zeroed here, exactly as the generated mapper used to do.
 */
@Component
internal class KashubianEntryMapper {

    fun toEntity(dto: KashubianEntryDto): KashubianEntry = KashubianEntry(
            id = 0,
            createdAt = null,
            modifiedAt = null,
            createdBy = null,
            modifiedBy = null,
            word = dto.word,
            normalizedWord = null,
            note = dto.note,
            priority = dto.priority,
            partOfSpeech = dto.partOfSpeech,
            partOfSpeechSubType = dto.partOfSpeechSubType,
            variation = dto.variation,
            base = dto.base,
            meanings = dto.meanings.map { toEntity(it) }.toMutableList(),
            others = dto.others.mapNotNull { otherDtoToOther(it) }.toMutableList()
    )

    fun toEntity(dto: ProverbDto): Proverb = Proverb(0, dto.proverb, dto.note, 0)

    fun otherDtoToOther(otherDto: OtherDto?): Other? =
        otherDto?.let {
            Other(
                    0L,
                    it.note,
                    it.entryId,
                    0L
            )
        }

    fun synonymDtoToSynonym(synonymDto: SynonymDto?): Synonym? =
        synonymDto?.let {
            Synonym(
                    0L,
                    it.note,
                    it.meaningId,
                    0L
            )
        }

    fun antonymDtoToAntonym(antonymDto: AntonymDto?): Antonym? =
        antonymDto?.let {
            Antonym(
                    0L,
                    it.note,
                    it.meaningId,
                    0L
            )
        }

    private fun toEntity(dto: MeaningDto): Meaning = Meaning(
            id = 0,
            translation = dto.translation?.let { toEntity(it) },
            definition = dto.definition,
            origin = dto.origin,
            hyperonym = dto.hyperonym,
            proverbs = dto.proverbs.map { toEntity(it) }.toMutableList(),
            idioms = dto.idioms.map { toEntity(it) }.toMutableList(),
            quotes = dto.quotes.map { toEntity(it) }.toMutableList(),
            examples = dto.examples.map { toEntity(it) }.toMutableList(),
            synonyms = dto.synonyms.mapNotNull { synonymDtoToSynonym(it) }.toMutableList(),
            antonyms = dto.antonyms.mapNotNull { antonymDtoToAntonym(it) }.toMutableList(),
            kashubianEntry = 0
    )

    private fun toEntity(dto: TranslationDto): Translation = Translation(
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

    private fun toEntity(dto: IdiomDto): Idiom = Idiom(0, dto.idiom, dto.note, 0)

    private fun toEntity(dto: QuoteDto): Quote = Quote(0, dto.quote, dto.note, 0)

    private fun toEntity(dto: ExampleDto): Example = Example(0, dto.example, dto.note, 0)
}
