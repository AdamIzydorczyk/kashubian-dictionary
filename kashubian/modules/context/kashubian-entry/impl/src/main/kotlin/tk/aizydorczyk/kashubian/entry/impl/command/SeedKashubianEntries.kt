package tk.aizydorczyk.kashubian.entry.impl.command

import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.ApplicationRunner
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.stereotype.Component
import org.springframework.web.multipart.MultipartFile
import tk.aizydorczyk.kashubian.entry.impl.rest.KashubianEntryController
import tk.aizydorczyk.kashubian.infrastructure.TransactionSupport
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.entry.out.command.AntonymDto
import tk.aizydorczyk.kashubian.entry.out.command.ExampleDto
import tk.aizydorczyk.kashubian.entry.out.command.IdiomDto
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.command.LocalizedTextDto
import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.entry.out.command.OtherDto
import tk.aizydorczyk.kashubian.entry.out.command.ProverbDto
import tk.aizydorczyk.kashubian.entry.out.command.QuoteDto
import tk.aizydorczyk.kashubian.entry.out.command.SenseDto
import tk.aizydorczyk.kashubian.entry.out.command.SynonymDto
import tk.aizydorczyk.kashubian.entry.out.command.TranslationDto
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import java.io.ByteArrayInputStream
import java.io.File
import java.io.InputStream
import java.time.LocalDateTime.now
import kotlin.math.min

/**
 * Decides what the database starts with (the decision D4 of EVENT_LOG_PLAN.md leaves to this
 * class, the replay itself is `ReplayEntryLog`): a database whose entries were lost but whose
 * event log survived is recreated from that log — in one transaction, so a replay either
 * recreates everything or leaves the database as it was rather than half-filled and accepted by
 * the next start; an empty database is filled from the seed.
 */
@Component
@EnableConfigurationProperties(RandomSeedKashubianEntriesProperties::class)
internal class SeedKashubianEntries(
    private val kashubianEntryController: KashubianEntryController,
    private val entryStore: KashubianEntryStore,
    private val eventStore: KashubianEntryEventStore,
    private val replayEntryLog: ReplayEntryLog,
    private val transactionSupport: TransactionSupport,
    private val properties: RandomSeedKashubianEntriesProperties,
    private val objectMapper: ObjectMapper
) : ApplicationRunner {

    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    override fun run(args: ApplicationArguments) {
        if (eventStore.countEvents() > 0 && entryStore.countAllEntries() <= 0) {
            logger.info("Data recreation from events started")
            transactionSupport.executeInTransaction { replayEntryLog.replay() }
        }


        if (entryStore.countAllEntries() > 0) {
            logger.info("Entries already exists in database")
            return
        }

        generateData()
    }

    private fun generateData() {
        val seedWords = readSeedVocabulary().words.take(properties.size)

        val created = LinkedHashMap<String, CreatedEntry>()
        seedWords.forEach { seedWord ->
            kashubianEntryController.create(seedWord.toEntryDto(created),
                    AuditingInformation("seeded", now()))
                    .let { response ->
                        created[seedWord.word] = CreatedEntry(
                                entryId = response.entryId,
                                senseId = response.senseIds.first())
                        seedWord.sound?.let { uploadSeedSound(seedWord.word, it, response.entryId) }
                    }
            logger.info("Seeded entry '${seedWord.word}'")
        }
        logger.info("Seed entries generation finished (${min(seedWords.size, properties.size)} entries)")
    }

    /**
     * Sound files come from /seed/sounds and go through the ordinary upload
     * endpoint, so they are stored (and recorded as events) exactly like the
     * files an editor uploads.
     */
    private fun uploadSeedSound(word: String, sound: SeedSound, entryId: Long) {
        val fileName = sound.file.substringAfterLast('/')
        kashubianEntryController.uploadSoundFile(entryId,
                FakeMultipartFile(fileName, sound.type, readSeedResource(sound.file)),
                AuditingInformation("seeded", now()))
        logger.info("Seeded ${if (sound.generated) "generated mock sound" else "sound"} '$fileName' for '$word'")
    }

    private fun readSeedVocabulary(): SeedVocabulary =
        javaClass.getResourceAsStream(SEED_FILE).use {
            objectMapper.readValue(it, SeedVocabulary::class.java)
        }

    private fun readSeedResource(path: String): ByteArray =
        javaClass.getResourceAsStream("$SEED_DIR/$path")?.readBytes()
                ?: throw IllegalStateException("seed data error: '$path' is missing from the seed resources")

    companion object {
        private const val SEED_DIR = "/seed"
        private const val SEED_FILE = "$SEED_DIR/kashubian-words.json"
    }
}

/**
 * One Kashubian dictionary word with glosses, as stored in
 * /seed/kashubian-words.json (real vocabulary from published
 * Kashubian dictionaries and word lists, used only for seed data).
 *
 * Cross-entry links (synonyms, antonyms, hypernyms, related entries,
 * base form) reference other seed words by name; the seeder resolves
 * them to database ids, so a referenced word must appear earlier in
 * the file than the word referencing it.
 *
 * Definitions and notes are named in the language they are written in — the same
 * `LocalizedTextDto` shape the REST contract speaks, one field per language. This file is not
 * translated: its definitions are English glosses from the Swadesh-style word lists, its notes
 * are Polish (its `source` says where each kind came from), so those are the slots its texts
 * name. A language a text does not name is a language it is not written in.
 */
data class SeedVocabulary(
    val source: String? = null,
    val words: List<SeedWord> = emptyList()
)

data class SeedWord(
    val word: String,
    val partOfSpeech: PartOfSpeechType,
    val partOfSpeechSubType: PartOfSpeechSubType,
    val definition: LocalizedTextDto,
    val polish: String,
    val english: String,
    val note: LocalizedTextDto? = null,
    val origin: String? = null,
    // inflection paradigm as JSON; keys must match the *Variation model for
    // the partOfSpeechSubType, validated on create like any other entry
    val variation: ObjectNode? = null,
    // sound file played on the entry's page; path relative to /seed
    val sound: SeedSound? = null,
    val examples: List<SeedExample> = emptyList(),
    val proverbs: List<SeedProverb> = emptyList(),
    val idioms: List<SeedIdiom> = emptyList(),
    val quotes: List<SeedQuote> = emptyList(),
    val synonymsOf: List<String> = emptyList(),
    val antonymOf: String? = null,
    val hypernymOf: String? = null,
    val baseOf: String? = null,
    val relatedTo: List<SeedRelated> = emptyList()
) {
    fun toEntryDto(created: Map<String, CreatedEntry>): KashubianEntryDto = KashubianEntryDto(
            word = word,
            note = note,
            // core vocabulary; find_word_of_the_day only rotates over priority entries
            priority = true,
            partOfSpeech = partOfSpeech,
            partOfSpeechSubType = partOfSpeechSubType,
            variation = variation,
            base = baseOf?.let { requireCreated(created, it, "base of").entryId },
            meanings = listOf(MeaningDto(
                    position = 1,
                    sense = SenseDto(
                            // the seed vocabulary names one word per language; D8's shape is a row
                            // per word, so each language the file states becomes one row
                            translations = listOfNotNull(
                                    polish?.let { TranslationDto(DictionaryTextLanguage.POLISH, it) },
                                    english?.let { TranslationDto(DictionaryTextLanguage.ENGLISH, it) }),
                            definition = definition,
                            origin = origin,
                            hyperonym = hypernymOf?.let { requireCreated(created, it, "hypernym of").senseId },
                            proverbs = proverbs.map { ProverbDto(it.proverb, it.note) },
                            idioms = idioms.map { IdiomDto(it.idiom, it.note) },
                            quotes = quotes.map { QuoteDto(it.quote, it.note) },
                            examples = examples.map { ExampleDto(it.example, it.note) },
                            synonyms = synonymsOf.map {
                                SynonymDto(requireCreated(created, it, "synonym of").senseId, null)
                            },
                            antonyms = antonymOf?.let {
                                listOf(AntonymDto(requireCreated(created, it, "antonym of").senseId, null))
                            } ?: emptyList()))),
            others = relatedTo.map { related ->
                OtherDto(requireCreated(created, related.word, "related to").entryId, related.note)
            }
    )

    private fun requireCreated(created: Map<String, CreatedEntry>, reference: String, context: String): CreatedEntry =
        checkNotNull(created[reference]) {
            "seed data error: '$reference' referenced as $context '$word' must be created earlier in the seed vocabulary file"
        }
}

/** What a seeded entry produced, for the words that refer to it later in the seed file: its id
 *  for a "related to" edge, and its sense's id for a hypernym or a synonym — what a relation
 *  addresses since D8 (the meaning row is only the link). */
data class CreatedEntry(val entryId: Long, val senseId: Long)

data class SeedExample(val example: String, val note: LocalizedTextDto? = null)

data class SeedProverb(val proverb: String, val note: LocalizedTextDto? = null)

data class SeedIdiom(val idiom: String, val note: LocalizedTextDto? = null)

data class SeedQuote(val quote: String, val note: LocalizedTextDto? = null)

data class SeedRelated(val word: String, val note: LocalizedTextDto? = null)

/**
 * A sound file next to the seed vocabulary, stored as the entry's sound file.
 *
 * `file` is a path relative to /seed, `type` is the audio type the browser
 * receives, and `generated` marks files that are not real pronunciations but
 * tones produced by scripts/generate-mock-sounds.sh.
 */
data class SeedSound(val file: String, val type: String, val generated: Boolean = false)

// single constructor -> constructor binding is implicit since Boot 3, @ConstructorBinding not needed
@ConfigurationProperties(prefix = "initializer")
data class RandomSeedKashubianEntriesProperties(
    val size: Int,
    val language: String
)

data class FakeMultipartFile(
    private val name: String = "test.mp3",
    private val contentType: String = "audio/mp3",
    private val bytes: ByteArray = ByteArray(1)) : MultipartFile {
    override fun getInputStream(): InputStream = ByteArrayInputStream(bytes)

    override fun getName(): String = name

    override fun getOriginalFilename(): String = name

    override fun getContentType(): String = contentType

    override fun isEmpty(): Boolean = bytes.isEmpty()

    override fun getSize(): Long = bytes.size.toLong()

    override fun getBytes(): ByteArray = bytes

    override fun transferTo(dest: File) = dest.writeBytes(bytes)
}
