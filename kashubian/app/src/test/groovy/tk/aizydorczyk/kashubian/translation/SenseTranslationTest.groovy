package tk.aizydorczyk.kashubian.translation

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.SENSE_TRANSLATION_PATH

/**
 * One target word, written on the sense it belongs to (TRANSLATION_PLAN.md P7).
 *
 * The entry contract writes an article as a whole because that is what an editor means. A
 * translation answer is not an article: it is one row of one sense, and reaching it through the
 * aggregate would re-send every paradigm, example and note of that entry to say one word — the
 * 39-row first batch measured that as 115 entries, 639 word forms and 332 examples carried past a
 * write that wanted to add 39 words. So the address is the sense, the payload is the row, and the
 * rules that matter are the same ones the aggregate path honours: the unique key
 * `(sense_id, language, text)`, the search key derived by `shared.normalize`, the write recorded in
 * the event log inside the same transaction.
 *
 * What this file pins:
 *
 * <ul>
 *   <li>a word written on a sense is one row, keyed as the reverse dictionary matches it, and the
 *     entry answers it through its link — no other fact of that entry moved;</li>
 *   <li>the same word asked twice changes nothing, says it changed nothing, and appends nothing to
 *     the log (which is what makes re-applying a batch after an interrupted run safe);</li>
 *   <li>a shared sense (D7) answers in every article that points at it, and the answer names those
 *     articles rather than leaving the caller to guess;</li>
 *   <li>a word taken away again leaves no row, and an id that is no sense is refused;</li>
 *   <li>every one of these writes is in the log under the contract version this build replays.</li>
 * </ul>
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class SenseTranslationTest extends BaseTest {

    private static final String ENTRY_BODY = "json/post_entry_verb_body.json"

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a word written on a sense is one row keyed by the search rule, and the entry answers it"() {
        given: "an entry whose sense answers in Polish only"
        createEntry(entryBody([polish: "robić"]))
        def senseId = senseId()
        def formsBefore = jdbc.queryForObject("select count(*) from word_form", Integer)
        def textBefore = jdbc.queryForList("""
            select owner_table, owner_id, field, language, content
              from localized_text order by id
        """)

        when: "the English word is written on that sense, not on the entry"
        def answer = writeTranslation(senseId, "en", "do")

        then: "the write says it made a row, and what the sense now states in that language"
        answer.andExpect(status().isOk())
        answer.andExpect(jsonPath('$.made').value(true))
        answer.andExpect(jsonPath('$.words').value(["do"]))

        and: "one row, under the key the reverse dictionary reads through and the key the reader's" +
             " term is normalized with — the same rules the aggregate path uses"
        translationRowsOf(senseId).any {
            it.language == "en" && it.text == "do" && it.normalized_text == "do"
        }

        and: "the entry answers the new word through its link, and nothing else of it moved"
        readTranslationsOf(entryId()).any { it.language == "en" && it.text == "do" }
        jdbc.queryForObject("select count(*) from word_form", Integer) == formsBefore
        jdbc.queryForList("""
            select owner_table, owner_id, field, language, content
              from localized_text order by id
        """) == textBefore

        and: "the write is in the log, of the contract this build replays, with the entries that" +
             " point at the sense"
        def recorded = jdbc.queryForList("""
            select event_type, event_version, event ->> 'text' as text, event ->> 'senseId' as sense_id
              from event order by id desc limit 1
        """)
        recorded[0].event_type == "ADD_SENSE_TRANSLATION"
        recorded[0].event_version == 6
        recorded[0].text == "do"
        recorded[0].sense_id == senseId.toString()
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the same word asked twice makes no row, says so, and appends nothing to the log"() {
        given: "a sense that already states the word"
        createEntry(entryBody([polish: "robić", english: "do"]))
        def senseId = senseId()

        when: "a batch is applied again after an interrupted run"
        def answer = writeTranslation(senseId, "en", "do")

        then: "nothing changed, and the answer is the one that says so — a yes that meant 'a row was" +
              " made' would let a pipeline count a write that never happened"
        answer.andExpect(jsonPath('$.made').value(false))
        answer.andExpect(jsonPath('$.words').value(["do"]))
        translationRowsOf(senseId).count { it.language == "en" && it.text == "do" } == 1

        and: "the log holds no row for a write that did nothing"
        jdbc.queryForObject("select count(*) from event where event_type = 'ADD_SENSE_TRANSLATION'",
                Integer) == 0
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a shared sense answers in every article that points at it, and the answer names them"() {
        given: "two entries meaning one sense (D7: the second links the first's sense by id)"
        createEntry(entryBody([polish: "robić"]))
        def senseId = senseId()
        def firstEntry = entryId()
        def second = new JsonSlurper().parseText(asJsonString(ENTRY_BODY)) as Map
        second.word = "zrobic"
        second.meanings = [[position: 1, senseId: senseId]]
        mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), JsonOutput.toJson(second)))
                .andExpect(status().isCreated())
        def secondEntry = jdbc.queryForObject("select id from kashubian_entry where word = 'zrobic'", Long)

        when: "one word is written on the sense both share"
        def answer = writeTranslation(senseId, "en", "accomplish")

        then: "the answer names both articles, because the word belongs to both"
        def named = new JsonSlurper().parseText(answer.andReturn().response.contentAsString)
        named.senseId == senseId
        named.entryIds.collect { it as long } == [firstEntry, secondEntry]
        named.made == true

        and: "and both articles say it"
        readTranslationsOf(firstEntry).any { it.language == "en" && it.text == "accomplish" }
        readTranslationsOf(secondEntry).any { it.language == "en" && it.text == "accomplish" }
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a word is taken away by its key; a sense id that is none or a word naming nothing is refused"() {
        given: "a sense with the word the owner later rejects"
        createEntry(entryBody([polish: "robić", english: "make"]))
        def senseId = senseId()

        when: "the row is removed through the contract"
        def removed = mockMvc.perform(prepareRequest(
                delete("${translationPath(senseId)}?language=en&text=make"), ""))

        then:
        removed.andExpect(status().isNoContent())
        and:
        !translationRowsOf(senseId).any { it.language == "en" }
        and: "the removal is recorded too — a machine answer that was promoted and then found wrong" +
             " is undone in the log, not by editing the database"
        jdbc.queryForObject("select count(*) from event where event_type = 'REMOVE_SENSE_TRANSLATION'",
                Integer) == 1

        when: "a word is asked for under an id no sense has"
        def unknown = writeTranslation(999_999L, "en", "nothing")

        then: "it is refused rather than left to hang off a sense no entry means"
        unknown.andExpect(status().isBadRequest())

        when: "a row is asked for that names no word"
        def blank = writeTranslation(senseId, "en", "   ")

        then: "a row is one word, so that is refused as well"
        blank.andExpect(status().isBadRequest())
    }

    // --- the calls and the reads the specs share ---------------------------------------------

    private def writeTranslation(long senseId, String language, String text) {
        mockMvc.perform(prepareRequest(
                put(translationPath(senseId)), JsonOutput.toJson([language: language, text: text])))
    }

    /** The sense's translation path built from the contract's own path constant, with the id
     *  substituted as a String — Groovy's `String.replace` wants a CharSequence, not the `long`. */
    private static String translationPath(long senseId) {
        KASHUBIAN_ENTRY_PATH + SENSE_TRANSLATION_PATH.replace('{senseId}', String.valueOf(senseId))
    }

    private List translationRowsOf(long senseId) {
        jdbc.queryForList("""
            select language, text, normalized_text from translation where sense_id = ?
        """, senseId).collect { [language: it.language, text: it.text, normalized_text: it.normalized_text] }
    }

    private long entryId() {
        jdbc.queryForObject("select id from kashubian_entry where word = 'robiec'", Long)
    }

    private long senseId() {
        jdbc.queryForObject("""
            select m.sense_id from meaning m join kashubian_entry e on e.id = m.entry_id
             where e.word = 'robiec'
        """, Long)
    }

    private List readTranslationsOf(long entryId) {
        def parsed = ask("""
            { findKashubianEntry(id: $entryId) {
                meanings { position sense { id translations { language text normalizedText } } }
            } }
        """)
        assert parsed.errors == null: "the entry was refused: ${JsonOutput.toJson(parsed)}"
        parsed.data.findKashubianEntry?.meanings*.sense*.translations.flatten() ?: []
    }

    private Map ask(String query) {
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), JsonOutput.toJson([query: query])))
        result.andExpect(status().isOk())
        new JsonSlurper().parseText(result.andReturn().response.contentAsString) as Map
    }

    private void createEntry(String body) {
        mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), body))
                .andExpect(status().isCreated())
    }

    private String entryBody(Map translations) {
        def body = new JsonSlurper().parseText(asJsonString(ENTRY_BODY))
        def sense = new LinkedHashMap(body.meanings[0].sense)
        sense.translations = translations.collect { language, text ->
            [language: LANGUAGE_CODES[language], text: text]
        }
        body.meanings = [[position: 1, sense: sense]]
        return JsonOutput.toJson(body)
    }

    private static final Map<String, String> LANGUAGE_CODES =
            [polish: "pl", english: "en", german: "de", ukrainian: "uk"]
}
