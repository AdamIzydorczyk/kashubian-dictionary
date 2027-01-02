package tk.aizydorczyk.kashubian.crud.domain

import org.junit.runner.RunWith
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.web.servlet.ResultActions
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class KashubianEntryControllerCRUDTest extends BaseTest {

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should create entry with 2 meanings"() {
        given:
        def createRequestBody = asJsonString("json/post_entry_single_all_fields.json")
        def findRequestBody = asJsonQueryString("graphQL/find_one_entry_all_fields.graphql")

        when:
        def createResult = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), createRequestBody))
        def findResult = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), findRequestBody))
        then:
        createResult.andExpect(status().isCreated())
        and:
        createResult.andExpect(jsonPath('$.entryId').value(1))
        createResult.andExpect(jsonPath('$.meaningIds[0]').value(1))
        createResult.andExpect(jsonPath('$.meaningIds[1]').value(2))
        and:
        findResult.andExpect(status().isOk())
        and:
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.word').value("ąčéëłńó ?ôœǫřšž!"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.normalizedWord').value("aceelnooœorsz"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.priority').value(true))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.note.polish').value("test"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.partOfSpeech').value("NOUN"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.partOfSpeechSubType').value("NEUTER"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meaningsCount').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.base').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.bases').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.bases').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.derivatives').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.derivatives').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.soundFile').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.others').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.others').isEmpty())
        // the paradigm the entry was written with, as the read model answers it since P4: one form
        // per row, each found by the slot that means it
        caseFormsAreAnsweredByTheirSlots(findResult, '$.data.findKashubianEntry')
        // the link answers its own id and the position the reader counts by (D1); everything the
        // entry means is on the sense the link points at (SENSE_PLAN.md P5)
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].position').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.origin').value("origin_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.definition.polish').value("definition_1"))
        // a text written in two languages answers both; one written in one answers the other as
        // absent, not as an empty string
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.definition.english').value("definition_1_in_english"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.definition.kashubian').value("definition_1_in_kashubian"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.definition.ukrainian').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.note.kashubian').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.note.english').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.hyperonym').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.hyperonyms').isEmpty())
        // a translation is one row per word (D4): the request's four language statements are four
        // rows, read back in the order they were written, each answering for its own language
        translationRowsAreAnsweredInOrder(findResult,
                '$.data.findKashubianEntry.meanings[0].sense', 1)
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.proverbs[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.proverbs[0].note.polish').value("proverb_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.proverbs[0].proverb').value("proverb_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.quotes[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.quotes[0].note.polish').value("quote_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.quotes[0].quote').value("quote_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.examples[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.examples[0].note.polish').value("example_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.examples[0].example').value("example_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.idioms[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.idioms[0].note.polish').value("idiom_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.idioms[0].idiom').value("idiom_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.antonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.synonyms').isEmpty())
        // the reach the picker shows (D11): this sense is a fresh one, meant by this entry alone
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].sense.usedByEntries').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].position').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.origin').value("origin_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.definition.polish').value("definition_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.definition.kashubian').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.hyperonym').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.hyperonyms').isEmpty())
        translationRowsAreAnsweredInOrder(findResult,
                '$.data.findKashubianEntry.meanings[1].sense', 5)
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.proverbs[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.proverbs[0].note.polish').value("proverb_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.proverbs[0].proverb').value("proverb_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.quotes[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.quotes[0].note.polish').value("quote_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.quotes[0].quote').value("quote_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.examples[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.examples[0].note.polish').value("example_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.examples[0].example').value("example_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.idioms[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.idioms[0].note.polish').value("idiom_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.idioms[0].idiom').value("idiom_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.antonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.synonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].sense.usedByEntries').value(1))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry_all_fields.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should create entry with 2 meanings with fulfilled assignments"() {
        given:
        def createRequestBody = asJsonString("json/post_entry_all_fields_two_meanings_related_to_existed_entry.json")
        def findRequestBody = asJsonQueryString("graphQL/find_all_entries_all_fields.graphql")

        when:
        def createResult = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), createRequestBody))
        def findResult = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), findRequestBody))

        then:
        createResult.andExpect(status().isCreated())
        and:
        createResult.andExpect(jsonPath('$.entryId').value(2))
        createResult.andExpect(jsonPath('$.meaningIds[0]').value(3))
        createResult.andExpect(jsonPath('$.meaningIds[1]').value(4))
        and:
        findResult.andExpect(status().isOk())
        and:
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.total').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.pages').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].word').value("ąčéëłńó ?ôœǫřšž!"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].normalizedWord').value("aceelnooœorsz"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].priority').value(true))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].note.polish').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].partOfSpeech').value("NOUN"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].partOfSpeechSubType').value("NEUTER"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meaningsCount').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].base.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].base.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].bases').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].bases[0].word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].bases[0].entry_id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].derivatives').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].derivatives').isEmpty())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].soundFile').value(null))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].others').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].others[0].other.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].others[0].other.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].others[0].note.polish').value("other_note_1"))
        // and the same for the entry of the second test: its forms are answered by their slots
        caseFormsAreAnsweredByTheirSlots(findResult, '$.data.findAllKashubianEntries.select[1]')
        def firstSense = '$.data.findAllKashubianEntries.select[1].meanings[0].sense'
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].id').value(3))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].position').value(1))
        findResult.andExpect(jsonPath("${firstSense}.origin").value("origin_1"))
        findResult.andExpect(jsonPath("${firstSense}.definition.polish").value("definition_1"))
        findResult.andExpect(jsonPath("${firstSense}.hyperonym.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.hyperonym.definition.polish").value("meaning_test_1"))
        findResult.andExpect(jsonPath("${firstSense}.hyperonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.hyperonym.kashubianEntry.word").value("test"))
        findResult.andExpect(jsonPath("${firstSense}.hyperonyms").isArray())
        findResult.andExpect(jsonPath("${firstSense}.hyperonyms[0].word").value("test"))
        findResult.andExpect(jsonPath("${firstSense}.hyperonyms[0].entry_id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.hyperonyms[0].definition.pl").value("meaning_test_1"))
        findResult.andExpect(jsonPath("${firstSense}.hyperonyms[0].sense_id").value(1))
        // the rows the request's translations became, following this entry's own senses; the first
        // id is 9 because the seeded entry's eight rows came first — `clear.sql` rewinds every
        // sequence and this test's seed consumes eight ids before the create gets its own
        translationRowsAreAnsweredInOrder(findResult, firstSense, 9)
        findResult.andExpect(jsonPath("${firstSense}.proverbs[0].id").value(3))
        findResult.andExpect(jsonPath("${firstSense}.proverbs[0].note.polish").value("proverb_note_1"))
        findResult.andExpect(jsonPath("${firstSense}.proverbs[0].proverb").value("proverb_1"))
        findResult.andExpect(jsonPath("${firstSense}.quotes[0].id").value(3))
        findResult.andExpect(jsonPath("${firstSense}.quotes[0].note.polish").value("quote_note_1"))
        findResult.andExpect(jsonPath("${firstSense}.quotes[0].quote").value("quote_1"))
        findResult.andExpect(jsonPath("${firstSense}.examples[0].id").value(5))
        findResult.andExpect(jsonPath("${firstSense}.examples[0].note.polish").value("example_note_1"))
        findResult.andExpect(jsonPath("${firstSense}.examples[0].example").value("example_1"))
        findResult.andExpect(jsonPath("${firstSense}.idioms[0].id").value(3))
        findResult.andExpect(jsonPath("${firstSense}.idioms[0].note.polish").value("idiom_note_1"))
        findResult.andExpect(jsonPath("${firstSense}.idioms[0].idiom").value("idiom_1"))
        findResult.andExpect(jsonPath("${firstSense}.antonyms").isArray())
        findResult.andExpect(jsonPath("${firstSense}.antonyms[0].note.polish").value("antonym_note_1"))
        findResult.andExpect(jsonPath("${firstSense}.antonyms[0].antonym.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.antonyms[0].antonym.definition.polish").value("meaning_test_1"))
        findResult.andExpect(jsonPath("${firstSense}.antonyms[0].antonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.antonyms[0].antonym.kashubianEntry.word").value("test"))
        findResult.andExpect(jsonPath("${firstSense}.synonyms").isArray())
        findResult.andExpect(jsonPath("${firstSense}.synonyms[0].synonym.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.synonyms[0].synonym.definition.polish").value("meaning_test_1"))
        findResult.andExpect(jsonPath("${firstSense}.synonyms[0].synonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${firstSense}.synonyms[0].synonym.kashubianEntry.word").value("test"))
        // the hypernym it was linked to is the seeded sense — one entry means it, this entry does not
        findResult.andExpect(jsonPath("${firstSense}.usedByEntries").value(1))
        def secondSense = '$.data.findAllKashubianEntries.select[1].meanings[1].sense'
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].id').value(4))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].position').value(2))
        findResult.andExpect(jsonPath("${secondSense}.origin").value("origin_2"))
        findResult.andExpect(jsonPath("${secondSense}.definition.polish").value("definition_2"))
        findResult.andExpect(jsonPath("${secondSense}.hyperonym.id").value(2))
        findResult.andExpect(jsonPath("${secondSense}.hyperonym.definition.polish").value("meaning_test_2"))
        findResult.andExpect(jsonPath("${secondSense}.hyperonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${secondSense}.hyperonym.kashubianEntry.word").value("test"))
        findResult.andExpect(jsonPath("${secondSense}.hyperonyms").isArray())
        findResult.andExpect(jsonPath("${secondSense}.hyperonyms[0].word").value("test"))
        findResult.andExpect(jsonPath("${secondSense}.hyperonyms[0].entry_id").value(1))
        findResult.andExpect(jsonPath("${secondSense}.hyperonyms[0].definition.pl").value("meaning_test_2"))
        findResult.andExpect(jsonPath("${secondSense}.hyperonyms[0].sense_id").value(2))
        translationRowsAreAnsweredInOrder(findResult, secondSense, 13)
        findResult.andExpect(jsonPath("${secondSense}.proverbs[0].id").value(4))
        findResult.andExpect(jsonPath("${secondSense}.proverbs[0].note.polish").value("proverb_note_2"))
        findResult.andExpect(jsonPath("${secondSense}.proverbs[0].proverb").value("proverb_2"))
        findResult.andExpect(jsonPath("${secondSense}.quotes[0].id").value(4))
        findResult.andExpect(jsonPath("${secondSense}.quotes[0].note.polish").value("quote_note_2"))
        findResult.andExpect(jsonPath("${secondSense}.quotes[0].quote").value("quote_2"))
        findResult.andExpect(jsonPath("${secondSense}.examples[0].id").value(6))
        findResult.andExpect(jsonPath("${secondSense}.examples[0].note.polish").value("example_note_2"))
        findResult.andExpect(jsonPath("${secondSense}.examples[0].example").value("example_2"))
        findResult.andExpect(jsonPath("${secondSense}.idioms[0].id").value(4))
        findResult.andExpect(jsonPath("${secondSense}.idioms[0].note.polish").value("idiom_note_2"))
        findResult.andExpect(jsonPath("${secondSense}.idioms[0].idiom").value("idiom_2"))
        findResult.andExpect(jsonPath("${secondSense}.antonyms").isArray())
        findResult.andExpect(jsonPath("${secondSense}.antonyms[0].note.polish").value("antonym_note_2"))
        findResult.andExpect(jsonPath("${secondSense}.antonyms[0].antonym.id").value(2))
        findResult.andExpect(jsonPath("${secondSense}.antonyms[0].antonym.definition.polish").value("meaning_test_2"))
        findResult.andExpect(jsonPath("${secondSense}.antonyms[0].antonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${secondSense}.antonyms[0].antonym.kashubianEntry.word").value("test"))
        findResult.andExpect(jsonPath("${secondSense}.synonyms").isArray())
        findResult.andExpect(jsonPath("${secondSense}.synonyms[0].synonym.id").value(2))
        findResult.andExpect(jsonPath("${secondSense}.synonyms[0].synonym.definition.polish").value("meaning_test_2"))
        findResult.andExpect(jsonPath("${secondSense}.synonyms[0].synonym.kashubianEntry.id").value(1))
        findResult.andExpect(jsonPath("${secondSense}.synonyms[0].synonym.kashubianEntry.word").value("test"))
        findResult.andExpect(jsonPath("${secondSense}.usedByEntries").value(1))
    }

    /**
     * The four translation rows of one sense, in the order the write path wrote them (`pl`, `en`,
     * `de`, `uk`) and with the search key the rule derives — the text `" äöüß "` of the request is
     * the row `'äöüß'`. `firstId` is the id the sequence gave the first of the four: pinning the
     * ids is what says these are the rows' own ids and not the sense's one id (P3, D4).
     */
    private static void translationRowsAreAnsweredInOrder(ResultActions findResult, String senseInJson,
        int firstId) {
        def expected = [
                [language: 'pl', text: 'ąćęłńóśźż', normalizedText: 'acelnoszz'],
                [language: 'en', text: 'en_1', normalizedText: 'en'],
                [language: 'de', text: 'äöüß', normalizedText: 'aouss'],
                [language: 'uk', text: 'БбГгҐґДд', normalizedText: 'ббггґґдд'],
        ]
        expected.withIndex().each { row, index ->
            findResult.andExpect(jsonPath("${senseInJson}.translations[${index}].id")
                    .value(firstId + index))
            row.each { field, value ->
                findResult.andExpect(jsonPath("${senseInJson}.translations[${index}].${field}")
                        .value(value))
            }
        }
    }

    /**
     * Every case form the entry fixtures carry - each one spelled as its own case name - asserted
     * where the read model answers it. A form is addressed by the slot that means it: there is no
     * composed `variation` object to walk since P4 retired it (VARIATION_PLAN.md D7).
     */
    private static void caseFormsAreAnsweredByTheirSlots(ResultActions findResult, String entryInJson) {
        for (grammaticalCase in NOUN_CASE_FORMS) {
            findResult.andExpect(jsonPath(
                    "${entryInJson}.wordForms[?(@.slot == 'nounVariation.$grammaticalCase')].form")
                    .value([grammaticalCase]))
        }
    }

    /** The case slots the noun paradigm of these fixtures fills, in the order the fixture spells them. */
    private static final List<String> NOUN_CASE_FORMS = [
            'dative'      , 'genitive', 'locative', 'vocative', 'accusative', 'nominative',
            'dativePlural', 'instrumental', 'genitivePlural', 'locativePlural', 'vocativePlural',
            'accusativePlural', 'nominativePlural', 'instrumentalPlural',
    ]

}
