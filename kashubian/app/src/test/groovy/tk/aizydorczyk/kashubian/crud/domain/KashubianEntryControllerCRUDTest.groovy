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
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].origin').value("origin_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].definition.polish').value("definition_1"))
        // a text written in two languages answers both; one written in one answers the other as
        // absent, not as an empty string
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].definition.english').value("definition_1_in_english"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].definition.ukrainian').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.note.english').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].hyperonym').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].hyperonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.polish').value("ąćęłńóśźż"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.normalizedPolish').value("acelnoszz"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.english').value("en_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.normalizedEnglish').value("en"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.german').value("äöüß"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.normalizedGerman').value("aouss"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.ukrainian').value("БбГгҐґДд"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].translation.normalizedUkrainian').value("ббггґґдд"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].proverbs[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].proverbs[0].note.polish').value("proverb_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].proverbs[0].proverb').value("proverb_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].quotes[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].quotes[0].note.polish').value("quote_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].quotes[0].quote').value("quote_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].examples[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].examples[0].note.polish').value("example_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].examples[0].example').value("example_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].idioms[0].id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].idioms[0].note.polish').value("idiom_note_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].idioms[0].idiom').value("idiom_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].antonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[0].synonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].origin').value("origin_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].definition.polish').value("definition_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].hyperonym').value(null))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].hyperonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.polish').value("ąćęłńóśźż"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.normalizedPolish').value("acelnoszz"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.english').value("en_1"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.normalizedEnglish').value("en"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.german').value("äöüß"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.normalizedGerman').value("aouss"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.ukrainian').value("БбГгҐґДд"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].translation.normalizedUkrainian').value("ббггґґдд"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].proverbs[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].proverbs[0].note.polish').value("proverb_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].proverbs[0].proverb').value("proverb_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].quotes[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].quotes[0].note.polish').value("quote_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].quotes[0].quote').value("quote_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].examples[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].examples[0].note.polish').value("example_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].examples[0].example').value("example_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].idioms[0].id').value(2))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].idioms[0].note.polish').value("idiom_note_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].idioms[0].idiom').value("idiom_2"))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].antonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].synonyms').isEmpty())
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findKashubianEntry.meanings[1].kashubianEntry.word').value("ąčéëłńó ?ôœǫřšž!"))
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
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].id').value(3))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].origin').value("origin_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].definition.polish').value("definition_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonym.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonym.definition.polish').value("meaning_test_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonyms[0].word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonyms[0].entry_id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonyms[0].definition.pl').value("meaning_test_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].hyperonyms[0].meaning_id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.polish').value("ąćęłńóśźż"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.normalizedPolish').value("acelnoszz"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.english').value("en_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.normalizedEnglish').value("en"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.german').value("äöüß"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.normalizedGerman').value("aouss"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.ukrainian').value("БбГгҐґДд"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].translation.normalizedUkrainian').value("ббггґґдд"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].proverbs[0].id').value(3))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].proverbs[0].note.polish').value("proverb_note_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].proverbs[0].proverb').value("proverb_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].quotes[0].id').value(3))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].quotes[0].note.polish').value("quote_note_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].quotes[0].quote').value("quote_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].examples[0].id').value(5))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].examples[0].note.polish').value("example_note_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].examples[0].example').value("example_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].idioms[0].id').value(3))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].idioms[0].note.polish').value("idiom_note_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].idioms[0].idiom').value("idiom_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms[0].note.polish').value("antonym_note_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms[0].antonym.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms[0].antonym.definition.polish').value("meaning_test_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms[0].antonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].antonyms[0].antonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].synonyms[0].synonym.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].synonyms[0].synonym.definition.polish').value("meaning_test_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].synonyms[0].synonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[0].synonyms[0].synonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].id').value(4))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].origin').value("origin_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].definition.polish').value("definition_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonym.id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonym.definition.polish').value("meaning_test_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonyms[0].word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonyms[0].entry_id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonyms[0].definition.pl').value("meaning_test_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].hyperonyms[0].meaning_id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.polish').value("ąćęłńóśźż"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.normalizedPolish').value("acelnoszz"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.english').value("en_1"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.normalizedEnglish').value("en"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.german').value("äöüß"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.normalizedGerman').value("aouss"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.ukrainian').value("БбГгҐґДд"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].translation.normalizedUkrainian').value("ббггґґдд"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].proverbs[0].id').value(4))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].proverbs[0].note.polish').value("proverb_note_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].proverbs[0].proverb').value("proverb_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].quotes[0].id').value(4))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].quotes[0].note.polish').value("quote_note_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].quotes[0].quote').value("quote_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].examples[0].id').value(6))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].examples[0].note.polish').value("example_note_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].examples[0].example').value("example_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].idioms[0].id').value(4))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].idioms[0].note.polish').value("idiom_note_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].idioms[0].idiom').value("idiom_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms[0].note.polish').value("antonym_note_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms[0].antonym.id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms[0].antonym.definition.polish').value("meaning_test_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms[0].antonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].antonyms[0].antonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].synonyms').isArray())
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].synonyms[0].synonym.id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].synonyms[0].synonym.definition.polish').value("meaning_test_2"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].synonyms[0].synonym.kashubianEntry.id').value(1))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].synonyms[0].synonym.kashubianEntry.word').value("test"))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].kashubianEntry.id').value(2))
        findResult.andExpect(jsonPath('$.data.findAllKashubianEntries.select[1].meanings[1].kashubianEntry.word').value("ąčéëłńó ?ôœǫřšž!"))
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