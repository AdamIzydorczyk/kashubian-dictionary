package tk.aizydorczyk.kashubian.entry.impl.graph

import tools.jackson.databind.node.ArrayNode
import tools.jackson.module.kotlin.jacksonObjectMapper
import org.jooq.Record
import org.jooq.Result
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntryGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.KashubianEntrySimplifiedGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.MeaningLinkGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.OtherGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.SoundFileGraphQL
import tk.aizydorczyk.kashubian.entry.out.graph.model.WordFormGraphQL
import tk.aizydorczyk.kashubian.shared.graph.GraphQLMapper

/**
 * An entry and what it means: the entry's own columns, its forms, its see-also rows — and its
 * senses, reached through the links it holds (SENSE_PLAN.md D1).
 *
 * The senses themselves are read by `SenseReading`, the same reader the sense query uses: an entry
 * and a page of senses ask for the same sense and must be answered the same sense. What this mapper
 * adds is the part that belongs to one entry only — the link, and the `position` on it, which is
 * the order the list is answered in.
 */
internal class KashubianEntryGraphQLMapper : GraphQLMapper<KashubianEntryGraphQL> {
    override fun map(results: Result<Record>): List<KashubianEntryGraphQL> {
        val entries = linkedMapOf<Long, KashubianEntryGraphQL>()
        val others = mutableMapOf<Long, OtherGraphQL>()
        val soundFiles = mutableMapOf<Long, SoundFileGraphQL>()
        val links = mutableMapOf<Long, MeaningLinkGraphQL>()
        // a form of an entry has no id to be recognised by: it is addressed by the slot it fills, and
        // that name means nothing without the entry it is a form of (`word_form`'s primary key)
        val wordForms = mutableMapOf<String, WordFormGraphQL>()
        // the senses and everything under them, in the one place both read models keep them. The
        // simplified entries map is shared with the entry's own linked headwords (base, others), so
        // one entry label is one object however many paths reached it.
        val senses = SenseNodes(simplifiedEntries = mutableMapOf())

        for (record in results) {
            mapEntries(record, entries)
            mapOthers(record, others, entries)
            mapOtherEntries(record, senses.simplifiedEntries, others)
            mapBase(record, senses.simplifiedEntries, entries)
            mapSoundFile(record, soundFiles, entries)
            mapWordForms(record, wordForms, entries)
            mapMeaningLinks(record, links, entries, senses)
            SenseReading.read(record, senses)
        }

        return entries.values.toList()
    }

    /**
     * The link, then the sense it points at.
     *
     * Two steps, and they are different things: the link is this entry's own row (its id, its
     * position), while the sense is a shared node that may already have been read from another
     * entry's row. Attaching the second to the first is what makes `meanings` say which meaning of
     * the dictionary this entry has, rather than describing a meaning this entry happens to own.
     */
    private fun mapMeaningLinks(record: Record,
        links: MutableMap<Long, MeaningLinkGraphQL>,
        entries: LinkedHashMap<Long, KashubianEntryGraphQL>,
        senses: SenseNodes) {
        record.mapAndAssignById(
                "meaning_id",
                links,
                { id ->
                    MeaningLinkGraphQL(
                            id = id,
                            position = record.fetchValueOrNull("meaning_position", Int::class.java))
                },
                "entry_id",
                entries,
                { entry, link ->
                    entry.meanings.add(link)
                })

        SenseReading.senseOf(record, senses)?.let { sense ->
            links[record.fetchValueOrNull("meaning_id", Long::class.java)]?.sense = sense
        }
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
}
