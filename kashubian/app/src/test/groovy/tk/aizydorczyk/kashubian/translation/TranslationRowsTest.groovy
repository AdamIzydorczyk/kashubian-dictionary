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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

/**
 * A translation is rows (SENSE_PLAN.md P3, D4): one `translation` row per target word, `language`
 * a column rather than four of them, and the index the reverse dictionary needs
 * (`(language, normalized_text text_pattern_ops)`) over the column the `BY_NORMALIZED` criterion
 * matches. Since this file the migration split the corpus's comma-packed cells into rows; since P5
 * the read model answers those rows as what they are — a `Translation` is one row, its own id, its
 * one language, its one word. What this file pins:
 *
 * <ul>
 *   <li>a translation the write path was told is answered row for row, each row keyed by the rule
 *       the search matches, each with an id of its own from `translation_id_sequence` — the shape
 *       where the id *was* the sense's id cannot give two rows two ids;</li>
 *   <li>the words of one language are separate rows and stay separate: nothing composes them into
 *       one string any more (the composed `translation` node was retired with D9);</li>
 *   <li>a criterion reaches *any* row of the language it names — including the second word of a
 *       packed cell the migration split — counts entries, not rows, and reaches no row of another
 *       language;</li>
 *   <li>a sense no row speaks for answers an empty `translations` list.</li>
 * </ul>
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class TranslationRowsTest extends BaseTest {

    private static final String ENTRY_BODY = "json/post_entry_verb_body.json"

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a translation the contract describes is one row per language, keyed by the rule the search matches"() {
        when: "an entry is created translating one sense into two languages"
        createEntry(entryBody([polish: "robić", german: "machen"]))

        then: "each language is a row of its own — a `language` column, not a column per language — " +
              "with the search key written by the same rule the term will be normalized with"
        def rows = translationRows()
        rows.size() == 2
        rows.collect { it.subMap(["language", "text", "normalized_text"]) }.containsAll([
                [language: "pl", text: "robić", normalized_text: "robic"],
                [language: "de", text: "machen", normalized_text: "machen"],
        ])

        and: "the rows carry ids of their own, taken from `translation_id_sequence` — two rows of one " +
             "sense have two ids, which the shape where the id *was* the sense's id cannot do — and " +
             "the contract answers those ids, not the sense's id, because each row now answers for " +
             "itself"
        def answered = readTranslations()
        answered.size() == 2
        answered.id.sort() == rows.id.sort()
        // two different ids for the rows of one sense — the composed shape, whose id *was* the
        // sense's one id, cannot answer that
        answered.id.unique().size() == 2
        answered.any { it.language == "pl" && it.text == "robić" && it.normalizedText == "robic" }
        answered.any { it.language == "de" && it.text == "machen" && it.normalizedText == "machen" }
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the words of one language stay separate rows, and the second one is searchable"() {
        given: "a sense whose cell the migration split — the corpus wrote `robić, zrobić` as one value"
        createEntry(entryBody([polish: "robić"]))
        def senseId = senseId()
        jdbc.update("""
            insert into translation (id, sense_id, language, text, normalized_text)
            values (nextval('translation_id_sequence'), ?, 'pl', 'zrobić', 'zrobic')
        """, senseId)

        when: "the entry is read through the contract"
        def answered = readTranslations()

        then: "the language answers its two words as the two rows they are — no composed string, " +
              "and each row names only itself"
        answered.size() == 2
        answered.text.toSet() == ["robić", "zrobić"].toSet()
        answered.normalizedText.toSet() == ["robic", "zrobic"].toSet()

        when: "a reader searches the second word of that language — the one a cell used to hide"
        def found = search([senses: [translation: [normalizedText: [BY_NORMALIZED: "zrob"]]]])

        then: "the entry is found, and the count counts the entry, not the two rows that matched it"
        found.total == 1
        found.select.collect { it.word } == ["robiec"]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a language criterion reaches every word of the language it names and none of the others"() {
        given: "one sense translated into Polish and German"
        createEntry(entryBody([polish: "robić", german: "machen"]))

        expect: "either language finds the entry, by a diacritic-free prefix of either of its words — " +
                "a criterion names the language as a value, the way the row does (D9)"
        search([senses: [translation: [language: [EQ: "pl"],
                                       normalizedText: [BY_NORMALIZED: "rob"]]]]).total == 1
        search([senses: [translation: [language: [EQ: "de"],
                                       normalizedText: [BY_NORMALIZED: "MACH"]]]]).total == 1

        and: "and neither reaches the other's words, though `mach` is a Polish spelling too"
        search([senses: [translation: [language: [EQ: "pl"],
                                       normalizedText: [BY_NORMALIZED: "mach"]]]]).total == 0
        search([senses: [translation: [language: [EQ: "de"],
                                       normalizedText: [BY_NORMALIZED: "rob"]]]]).total == 0
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a sense no translation row speaks for answers no translations"() {
        when: "an entry is created whose only stated translation language is blank"
        createEntry(entryBody([polish: ""]))

        then: "the graph answers no translation rows — the absence stays an absence, and the " +
              "joined shape that answers a list says it by an empty one"
        readTranslations() == []
        jdbc.queryForObject("select count(*) from translation", Long) == 0
    }

    /** The rows the one created entry's one sense leaves, without the id the sequence gave them. */
    private List translationRows() {
        jdbc.queryForList("""
            select t.language, t.text, t.normalized_text, t.id
              from translation t
              join meaning m on m.sense_id = t.sense_id
             where m.entry_id = (select id from kashubian_entry where word = 'robiec')
        """).collect { [language: it.language, text: it.text, normalized_text: it.normalized_text, id: it.id] }
    }

    /** The sense the entry's translations belong to. */
    private long senseId() {
        jdbc.queryForObject("""
            select m.sense_id from meaning m
             join kashubian_entry e on e.id = m.entry_id
             where e.word = 'robiec'
        """, Long)
    }

    /**
     * The `Translation` rows of the created entry's senses, in the order the join answers them (the
     * rows' own ids — P5 removed the composed node this method used to read).
     */
    private List readTranslations() {
        def entryId = jdbc.queryForObject("select id from kashubian_entry where word = 'robiec'", Long)
        def query = """
            { findKashubianEntry(id: $entryId) {
                meanings { id position
                    sense { id translations { id language text normalizedText } }
                }
            } }
        """
        def parsed = ask(query)
        assert parsed.errors == null: "the entry was refused: ${JsonOutput.toJson(parsed)}"
        parsed.data.findKashubianEntry?.meanings*.sense*.translations.flatten() ?: []
    }

    /** The words of the entries a translation criterion found, with `total` kept — counts are pinned. */
    private Map search(Map where) {
        def found = ask("""
            { findAllKashubianEntries(page: {start: 0, limit: 10}, where: ${asGraphQlInput(where)})
                { total pages select { id(orderBy: ASC) word } } }
        """)
        assert found.errors == null: "the search was refused: ${JsonOutput.toJson(found)}"
        found.data.findAllKashubianEntries as Map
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

    /** The entry the specs create: only its translations are of interest here. A link at position
     *  1 with a sense of its own (D8) — and a translation is a row per target word, which is what
     *  the spec's language map becomes: `language` a value, not a key of one object. */
    private String entryBody(Map translations) {
        def body = new JsonSlurper().parseText(asJsonString(ENTRY_BODY))
        def sense = new LinkedHashMap(body.meanings[0].sense)
        sense.translations = translations.collect { language, text ->
            [language: LANGUAGE_CODES[language], text: text]
        }
        body.meanings = [[position: 1, sense: sense]]
        return JsonOutput.toJson(body)
    }

    /** The spec names a language as the contract's field does; a row names it by its code. */
    private static final Map<String, String> LANGUAGE_CODES =
            [polish: "pl", english: "en", german: "de", ukrainian: "uk"]

    /**
     * A criteria map as a GraphQL input literal, the way WordFormsTest writes them: the language
     * and the term are what each spec varies, and a fixture file would mean one file per pair.
     */
    private static String asGraphQlInput(Object value) {
        if (value instanceof Map) {
            return "{${value.collect { key, nested -> "$key: ${asGraphQlInput(nested)}" }.join(', ')}}"
        }
        return value instanceof String ? "\"$value\"" : value.toString()
    }
}
