package tk.aizydorczyk.kashubian.entry.impl.graph

import tools.jackson.databind.JsonNode
import tools.jackson.databind.node.ArrayNode
import tools.jackson.module.kotlin.jacksonObjectMapper
import org.jooq.Record
import org.jooq.Result
import tk.aizydorczyk.kashubian.entry.out.graph.model.AntonymGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.ExampleGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntrySimplifiedGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningSimplifiedGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.OtherGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.PhrasalVerbGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.ProverbGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.QuoteGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SoundFileGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SynonymGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.TranslationGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormSlotGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLMapper

internal class KashubianEntryGraphQLMapper : GraphQLMapper<KashubianEntryGraphQL> {
    override fun map(results: Result<Record>): List<KashubianEntryGraphQL> {
        val entries = linkedMapOf<Long, KashubianEntryGraphQL>()
        val others = mutableMapOf<Long, OtherGraphQL>()
        val soundFiles = mutableMapOf<Long, SoundFileGraphQL>()
        val meanings = mutableMapOf<Long, MeaningGraphQL>()
        val translations = mutableMapOf<Long, TranslationGraphQL>()
        val quotes = mutableMapOf<Long, QuoteGraphQL>()
        val proverbs = mutableMapOf<Long, ProverbGraphQL>()
        val idioms = mutableMapOf<Long, PhrasalVerbGraphQL>()
        val examples = mutableMapOf<Long, ExampleGraphQL>()
        val synonyms = mutableMapOf<Long, SynonymGraphQL>()
        val antonyms = mutableMapOf<Long, AntonymGraphQL>()
        val simplifiedEntries = mutableMapOf<Long, KashubianEntrySimplifiedGraphQL>()
        val simplifiedMeanings = mutableMapOf<Long, MeaningSimplifiedGraphQL>()
        // a form of an entry has no id to be recognised by: it is addressed by the slot it fills, and
        // that name means nothing without the entry it is a form of (`word_form`'s primary key)
        val wordForms = mutableMapOf<String, WordFormGraphQL>()

        for (record in results) {
            mapEntries(record, entries)
            mapOthers(record, others, entries)
            mapOtherEntries(record, simplifiedEntries, others)
            mapBase(record, simplifiedEntries, entries)
            mapSoundFile(record, soundFiles, entries)
            mapWordForms(record, wordForms, entries)
            mapMeanings(record, meanings, entries)
            mapTranslation(record, translations, meanings)
            mapHyperonym(record, simplifiedMeanings, meanings)
            mapHyperonymEntry(record, simplifiedEntries, simplifiedMeanings)
            mapQuotes(record, quotes, meanings)
            mapProverbs(record, proverbs, meanings)
            mapIdioms(record, idioms, meanings)
            mapExamples(record, examples, meanings)
            mapSynonyms(record, synonyms, meanings)
            mapAntonyms(record, antonyms, meanings)
            mapSynonymMeanings(record, simplifiedMeanings, synonyms)
            mapAntonymMeanings(record, simplifiedMeanings, antonyms)
            mapSynonymMeaningEntries(record, simplifiedEntries, simplifiedMeanings)
            mapAntonymMeaningEntries(record, simplifiedEntries, simplifiedMeanings)
            mapKashubianEntries(record, simplifiedEntries, meanings)
        }

        return entries.values.toList()
    }

    private fun mapHyperonym(record: Record,
        simplifiedMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "meaning_hyperonym_id",
                simplifiedMeanings,
                { id ->
                    MeaningSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("meaning_hyperonym_definition"))
                },
                "meaning_id",
                meanings,
                { meaning, hyperonym ->
                    meaning.hyperonym = hyperonym
                })
    }

    private fun mapHyperonymEntry(record: Record,
        simplifyEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        simplifyMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>) {
        record.mapAndAssignById(
                "meaning_hyperonym_entry_id",
                simplifyEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("meaning_hyperonym_entry_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("meaning_hyperonym_entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("meaning_hyperonym_entry_homograph_total",
                                    Int::class.java))
                },
                "meaning_hyperonym_id",
                simplifyMeanings,
                { simplifyMeaning, simplifyEntry ->
                    simplifyMeaning.kashubianEntry = simplifyEntry
                })
    }

    private fun mapBase(record: Record,
        simplifiedEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        entries: MutableMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignById(
                "entry_base_id",
                simplifiedEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("entry_base_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("entry_base_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("entry_base_homograph_total",
                                    Int::class.java))
                },
                "entry_id",
                entries,
                { entry, base ->
                    entry.base = base
                })
    }

    private fun mapSoundFile(record: Record,
        soundFiles: MutableMap<Long, SoundFileGraphQL>,
        entries: MutableMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignById(
                "sound_file_id",
                soundFiles,
                { id ->
                    SoundFileGraphQL(
                            id = id,
                            type = record.fetchValueOrNull("sound_file_type",
                                    String::class.java),
                            fileName = record.fetchValueOrNull("sound_file_file_name",
                                    String::class.java))
                },
                "entry_id",
                entries,
                { entry, soundFile ->
                    entry.soundFile = soundFile
                })
    }

    private fun mapExamples(record: Record,
        examples: MutableMap<Long, ExampleGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "example_id",
                examples,
                { id ->
                    ExampleGraphQL(
                            id = id,
                            note = record.localizedText("example_note"),
                            example = record.fetchValueOrNull("example_example",
                                    String::class.java))
                },
                "meaning_id",
                meanings,
                { meaning, example ->
                    meaning.examples.add(example)
                })
    }

    private fun mapIdioms(record: Record,
        idioms: MutableMap<Long, PhrasalVerbGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "idiom_id",
                idioms,
                { id ->
                    PhrasalVerbGraphQL(
                            id = id,
                            note = record.localizedText("idiom_note"),
                            idiom = record.fetchValueOrNull("idiom_idiom",
                                    String::class.java))
                },
                "meaning_id",
                meanings,
                { meaning, idiom ->
                    meaning.idioms.add(idiom)
                })
    }

    private fun mapProverbs(record: Record,
        proverbs: MutableMap<Long, ProverbGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "proverb_id",
                proverbs,
                { id ->
                    ProverbGraphQL(
                            id = id,
                            note = record.localizedText("proverb_note"),
                            proverb = record.fetchValueOrNull("proverb_proverb",
                                    String::class.java))
                },
                "meaning_id",
                meanings,
                { meaning, proverb ->
                    meaning.proverbs.add(proverb)
                })
    }

    private fun mapQuotes(record: Record,
        quotes: MutableMap<Long, QuoteGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "quote_id",
                quotes,
                { id ->
                    QuoteGraphQL(
                            id = id,
                            note = record.localizedText("quote_note"),
                            quote = record.fetchValueOrNull("quote_quote",
                                    String::class.java))
                },
                "meaning_id",
                meanings,
                { meaning, quote ->
                    meaning.quotes.add(quote)
                })
    }

    private fun mapTranslation(record: Record,
        translations: MutableMap<Long, TranslationGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "translation_id",
                translations,
                { id ->
                    TranslationGraphQL(
                            id = id,
                            polish =
                            record.fetchValueOrNull("translation_polish",
                                    String::class.java),
                            normalizedPolish =
                            record.fetchValueOrNull("translation_normalized_polish",
                                    String::class.java),
                            english =
                            record.fetchValueOrNull("translation_english",
                                    String::class.java),
                            normalizedEnglish =
                            record.fetchValueOrNull("translation_normalized_english",
                                    String::class.java),
                            ukrainian =
                            record.fetchValueOrNull("translation_ukrainian",
                                    String::class.java),
                            normalizedUkrainian =
                            record.fetchValueOrNull("translation_normalized_ukrainian",
                                    String::class.java),
                            german =
                            record.fetchValueOrNull("translation_german",
                                    String::class.java),
                            normalizedGerman =
                            record.fetchValueOrNull("translation_normalized_german",
                                    String::class.java)
                    )
                },
                "meaning_id",
                meanings,
                { meaning, translation ->
                    meaning.translation = translation
                })
    }

    private fun mapMeanings(record: Record,
        meanings: MutableMap<Long, MeaningGraphQL>,
        entries: LinkedHashMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignById(
                "meaning_id",
                meanings,
                { id ->
                    MeaningGraphQL(
                            id = id,
                            definition =
                            record.localizedText("meaning_definition"),
                            origin =
                            record.fetchValueOrNull("meaning_origin",
                                    String::class.java),
                            hyperonyms =
                            record.fetchValueOrNull("meaning_hyperonyms",
                                    ArrayNode::class.java) ?: jacksonObjectMapper().createArrayNode(),
                            hyponyms =
                            record.fetchValueOrNull("meaning_hyponyms",
                                    ArrayNode::class.java) ?: jacksonObjectMapper().createArrayNode())
                },
                "entry_id",
                entries,
                { entry, meaning ->
                    entry.meanings.add(meaning)
                })
    }

    private fun mapOtherEntries(record: Record,
        otherEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        others: MutableMap<Long, OtherGraphQL>) {
        record.mapAndAssignById(
                "other_entry_id",
                otherEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("other_entry_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("other_entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("other_entry_homograph_total",
                                    Int::class.java))
                },
                "other_id",
                others,
                { other, otherEntry ->
                    other.other = otherEntry
                })
    }

    private fun mapOthers(record: Record,
        others: MutableMap<Long, OtherGraphQL>,
        entries: LinkedHashMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignById(
                "other_id",
                others,
                { id ->
                    OtherGraphQL(
                            id = id,
                            note = record.localizedText("other_note"))
                },
                "entry_id",
                entries,
                { entry, other ->
                    entry.others.add(other)
                })
    }

    private fun mapEntries(record: Record,
        entries: LinkedHashMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignById<KashubianEntryGraphQL, Unit>(
                "entry_id",
                entries,
                { id ->
                    KashubianEntryGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("entry_word",
                                    String::class.java),
                            normalizedWord = record.fetchValueOrNull("entry_normalized_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("entry_homograph_total",
                                    Int::class.java),
                            wordMeaningsCount = record.fetchValueOrNull("word_meanings_count",
                                    Long::class.java),
                            note = record.localizedText("entry_note"),
                            priority = record.fetchValueOrNull("entry_priority",
                                    Boolean::class.java),
                            partOfSpeech = record.fetchValueOrNull("entry_part_of_speech",
                                    String::class.java),
                            partOfSpeechSubType = record.fetchValueOrNull("entry_part_of_speech_sub_type",
                                    String::class.java),
                            bases = record.fetchValueOrNull("entry_bases",
                                    ArrayNode::class.java) ?: jacksonObjectMapper().createArrayNode(),
                            derivatives = record.fetchValueOrNull("entry_derivatives",
                                    ArrayNode::class.java) ?: jacksonObjectMapper().createArrayNode(),
                            meaningsCount = record.fetchValueOrNull("meanings_count",
                                    Long::class.java))
                })
    }

    private fun mapAntonyms(record: Record,
        antonyms: MutableMap<Long, AntonymGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "antonym_id",
                antonyms,
                { id ->
                    AntonymGraphQL(
                            id = id,
                            note = record.localizedText("antonym_note"))
                },
                "meaning_id",
                meanings,
                { meaning, antonym ->
                    meaning.antonyms.add(antonym)
                })
    }

    private fun mapSynonyms(record: Record,
        synonyms: MutableMap<Long, SynonymGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "synonym_id",
                synonyms,
                { id ->
                    SynonymGraphQL(
                            id = id,
                            note = record.localizedText("synonym_note"))
                },
                "meaning_id",
                meanings,
                { meaning, synonym ->
                    meaning.synonyms.add(synonym)
                })
    }

    private fun mapSynonymMeanings(record: Record,
        simplifyMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>,
        synonyms: MutableMap<Long, SynonymGraphQL>) {
        record.mapAndAssignById(
                "synonym_meaning_id",
                simplifyMeanings,
                { id ->
                    MeaningSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("synonym_meaning_definition"))
                },
                "synonym_id",
                synonyms,
                { synonym, simplifyMeaning ->
                    synonym.synonym = simplifyMeaning
                })
    }

    private fun mapAntonymMeanings(record: Record,
        simplifyMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>,
        antonyms: MutableMap<Long, AntonymGraphQL>) {
        record.mapAndAssignById(
                "antonym_meaning_id",
                simplifyMeanings,
                { id ->
                    MeaningSimplifiedGraphQL(
                            id = id,
                            definition = record.localizedText("antonym_meaning_definition"))
                },
                "antonym_id",
                antonyms,
                { antonym, simplifyMeaning ->
                    antonym.antonym = simplifyMeaning
                })
    }

    private fun mapSynonymMeaningEntries(record: Record,
        simplifyEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        simplifyMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>) {
        record.mapAndAssignById(
                "synonym_meaning_entry_id",
                simplifyEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("synonym_meaning_entry_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("synonym_meaning_entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("synonym_meaning_entry_homograph_total",
                                    Int::class.java))
                },
                "synonym_meaning_id",
                simplifyMeanings,
                { simplifyMeaning, simplifyEntry ->
                    simplifyMeaning.kashubianEntry = simplifyEntry
                })
    }

    private fun mapAntonymMeaningEntries(record: Record,
        simplifyEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        simplifyMeanings: MutableMap<Long, MeaningSimplifiedGraphQL>) {
        record.mapAndAssignById(
                "antonym_meaning_entry_id",
                simplifyEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("antonym_meaning_entry_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("antonym_meaning_entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("antonym_meaning_entry_homograph_total",
                                    Int::class.java))
                },
                "antonym_meaning_id",
                simplifyMeanings,
                { simplifyMeaning, simplifyEntry ->
                    simplifyMeaning.kashubianEntry = simplifyEntry
                })
    }

    private fun mapKashubianEntries(
        record: Record,
        simplifyEntries: MutableMap<Long, KashubianEntrySimplifiedGraphQL>,
        meanings: MutableMap<Long, MeaningGraphQL>) {
        record.mapAndAssignById(
                "meaning_entry_id",
                simplifyEntries,
                { id ->
                    KashubianEntrySimplifiedGraphQL(
                            id = id,
                            word = record.fetchValueOrNull("meaning_entry_word",
                                    String::class.java),
                            homographNumber = record.fetchValueOrNull("meaning_entry_homograph_number",
                                    Int::class.java),
                            homographTotal = record.fetchValueOrNull("meaning_entry_homograph_total",
                                    Int::class.java))
                },
                "meaning_id",
                meanings,
                { meaning, simplifyEntry ->
                    meaning.kashubianEntry = simplifyEntry
                })
    }

    private fun mapWordForms(record: Record,
        wordForms: MutableMap<String, WordFormGraphQL>,
        entries: MutableMap<Long, KashubianEntryGraphQL>) {
        record.mapAndAssignByNaturalKey(
                "word_form_slot",
                wordForms,
                { slot ->
                    WordFormGraphQL(
                            slot = slot,
                            form = record.fetchValueOrNull("word_form_form", String::class.java))
                },
                "entry_id",
                entries,
                { entry, wordForm ->
                    entry.wordForms.add(wordForm)
                },
                // a form is the pair (entry, slot): that is the primary key of `word_form`, and the
                // only thing that makes its text this entry's text
                { ownerId, slot -> "$ownerId.$slot" })
    }

    private fun <T> Record.fetchValueOrNull(fieldName: String, type: Class<T>) =
        if (this.indexOf(fieldName) >= 0) {
            this.get(fieldName, type)
        } else null

    /**
     * The same as [mapAndAssignById] for the rows that have no id of their own to be recognized by: a
     * form of an entry is addressed by the slot it fills, and a slot of a paradigm by its own name —
     * that is what makes them mean something (`form_slot`, VARIATION_PLAN.md D3). Unlike an id, a name
     * does not identify a row on its own, so the caller says what does: for both of these, the entry
     * the row belongs to.
     */
    private fun <CreatedType, AssignType> Record.mapAndAssignByNaturalKey(
        createNaturalKeyFieldName: String,
        createMap: MutableMap<String, CreatedType>,
        createFunction: (String) -> CreatedType,
        assignIdFieldName: String,
        assignMap: MutableMap<Long, AssignType>,
        assignFunction: (AssignType, CreatedType) -> Unit,
        // what identifies the row among all the rows of this query: a name is enough only when it
        // means the same thing everywhere, and a slot names a form *of one entry* — which is what the
        // primary key of `word_form` says, and what keeps the form of one entry from being read as
        // the form of another when a page asks for both
        createKey: (ownerId: Long?, naturalKey: String) -> String) {
        if (this.indexOf(createNaturalKeyFieldName) >= 0) {
            this.fetchValueOrNull(createNaturalKeyFieldName, String::class.java)?.let { keyInRecord ->
                val ownerId = this.fetchValueOrNull(assignIdFieldName, Long::class.java)
                // the map is keyed by what identifies the row, the object is built from what names it
                val createdOrCollectedValue =
                    createMap.computeIfAbsent(createKey(ownerId, keyInRecord)) { createFunction(keyInRecord) }
                assignMap[ownerId]?.let {
                    assignFunction(it, createdOrCollectedValue)
                }
            }
        }
    }

    private fun <CreatedType, AssignType> Record.mapAndAssignById(
        createIdFieldName: String,
        createMap: MutableMap<Long, CreatedType>,
        createFunction: (Long) -> CreatedType,
        assignIdFieldName: String = "",
        assignMap: MutableMap<Long, AssignType> = mutableMapOf(),
        assignFunction: (AssignType, CreatedType) -> Unit = { _: AssignType, _: CreatedType -> }) {
        if (this.indexOf(createIdFieldName) >= 0) {
            this.fetchValueOrNull(createIdFieldName, Long::class.javaObjectType)?.let { idInRecord ->
                val createdOrCollectedValue = createMap.computeIfAbsent(idInRecord, createFunction)
                assignMap[this.fetchValueOrNull(assignIdFieldName, Long::class.java)]?.let {
                    assignFunction(it, createdOrCollectedValue)
                }
            }
        }
    }
}