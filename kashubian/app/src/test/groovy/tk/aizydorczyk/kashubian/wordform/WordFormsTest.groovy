package tk.aizydorczyk.kashubian.wordform

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.DefaultApplicationArguments
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.entry.impl.command.SeedKashubianEntries

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

/**
 * A paradigm is rows now (VARIATION_PLAN.md P1): one `word_form` row per (entry, slot), and the
 * `variation` the read model answers is composed from them. These specs pin what the move could
 * break and nothing else covers: that writing a paradigm and reading it back is a round trip
 * through rows — the same tree, the same absence for a form that does not exist — and that the
 * composition nests the rows under their parent instead of letting the last row of a parent win.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class WordFormsTest extends BaseTest {

    private static final String ENTRY_BODY = "json/post_entry_verb_body.json"

    /**
     * The paradigm the entry is written with: two nested tables, three forms at the top level, and
     * three forms spelled as empty strings — which is how the corpus spells a form that does not
     * exist, and what made the old column 94 % nothing.
     */
    private static final Map PARADIGM = [
            infinitive              : "robiec",
            gerundium               : "robieni",
            gerundiumGrammaticalType: "IMPERFECTIVE",
            prePastImpersonal       : "",
            pastVariations          : [
                    firstPersonMasculine      : "robił jem",
                    firstPersonFeminine       : "robiła jem",
                    secondPersonNeuter        : "",
                    thirdPersonPluralMasculine: "robili",
            ],
            gerundiumVariations     : [
                    nominative    : "robieni",
                    instrumental  : "robieniama",
                    genitivePlural: "",
            ],
    ]

    /** The rows that paradigm leaves: no empty form, and a normalized text by the rule the search matches. */
    private static final Map FORM_ROWS = [
            "gerundium"                                  : ["robieni", "robieni"],
            "gerundiumGrammaticalType"                  : ["IMPERFECTIVE", "imperfective"],
            "gerundiumVariations.instrumental"          : ["robieniama", "robieniama"],
            "gerundiumVariations.nominative"            : ["robieni", "robieni"],
            "infinitive"                                : ["robiec", "robiec"],
            "pastVariations.firstPersonFeminine"        : ["robiła jem", "robilajem"],
            "pastVariations.firstPersonMasculine"       : ["robił jem", "robiljem"],
            "pastVariations.thirdPersonPluralMasculine" : ["robili", "robili"],
    ]

    /** The same paradigm as the tree the read model has to answer with: parents nested, empty forms absent. */
    private static final Map COMPOSED_PARADIGM = [
            infinitive              : "robiec",
            gerundium               : "robieni",
            gerundiumGrammaticalType: "IMPERFECTIVE",
            pastVariations          : [
                    firstPersonMasculine      : "robił jem",
                    firstPersonFeminine       : "robiła jem",
                    thirdPersonPluralMasculine: "robili",
            ],
            gerundiumVariations     : [
                    nominative  : "robieni",
                    instrumental: "robieniama",
            ],
    ]

    @Autowired
    private JdbcTemplate jdbc

    @Autowired
    private SeedKashubianEntries seeder

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a paradigm written through the REST contract is one row per form and reads back as the tree it was written as"() {
        when: "an entry carrying that paradigm is created"
        createEntry(entryBody(PARADIGM))

        then: "every form that exists is a row of `word_form`, addressed by (entry, slot)"
        rowsOf(1L) == FORM_ROWS
        and: "and those rows compose back into exactly that paradigm - no empty form, no lost sibling"
        variationOf(1) == COMPOSED_PARADIGM
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "clearing one form of a paradigm removes exactly its row"() {
        given: "an entry with that paradigm"
        createEntry(entryBody(PARADIGM))

        when: "the editor clears one form of a nested table and writes the entry again"
        def cleared = deepCopy(PARADIGM)
        cleared.pastVariations.firstPersonFeminine = ""
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/1"), entryBody(cleared)))
                .andExpect(status().isOk())

        then: "that form has no row, and the paradigm keeps every form it still has"
        rowsOf(1L) == [
                "gerundium"                               : ["robieni", "robieni"],
                "gerundiumGrammaticalType"               : ["IMPERFECTIVE", "imperfective"],
                "gerundiumVariations.instrumental"       : ["robieniama", "robieniama"],
                "gerundiumVariations.nominative"         : ["robieni", "robieni"],
                "infinitive"                             : ["robiec", "robiec"],
                "pastVariations.firstPersonMasculine"    : ["robił jem", "robiljem"],
                "pastVariations.thirdPersonPluralMasculine": ["robili", "robili"],
        ]
        and: "which is what the read model answers"
        variationOf(1) == [
                infinitive              : "robiec",
                gerundium               : "robieni",
                gerundiumGrammaticalType: "IMPERFECTIVE",
                pastVariations          : [
                        firstPersonMasculine      : "robił jem",
                        thirdPersonPluralMasculine: "robili",
                ],
                gerundiumVariations     : [
                        nominative  : "robieni",
                        instrumental: "robieniama",
                ],
        ]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "writing an entry with no paradigm leaves no form rows"() {
        given: "an entry with that paradigm"
        createEntry(entryBody(PARADIGM))
        rowsOf(1L) == FORM_ROWS

        when: "the same entry is written with an empty paradigm"
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/1"), entryBody([:])))
                .andExpect(status().isOk())

        then: "nothing of the old paradigm is left behind"
        rowsOf(1L) == [:]
        variationOf(1) == [:]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "deleting an entry takes its form rows with it"() {
        given: "an entry with a paradigm"
        createEntry(entryBody(PARADIGM))
        rowsOf(1L) == FORM_ROWS

        when: "the entry is removed"
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/1").header("Authorization", authToken))
                .andExpect(status().isNoContent())

        then: "its forms went with it: the foreign key of `V1_0_9__word_form.sql` cascades, so no row is left " +
                "looking a form of an entry that is not there up by"
        rowsOf(1L) == [:]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "word_forms_json nests the rows under their parent instead of letting the last row of a parent win"() {
        given: "an entry, and rows written straight into the table: two case tables under different parents, and forms at the top level"
        createEntry(entryBody(PARADIGM))
        jdbc.update("delete from word_form where kashubian_entry_id = 1")
        [
                "gerundiumVariations.nominative"                      : "robieni",
                "gerundiumVariations.genitivePlural"                 : "robieniow",
                "activeAdjectivalParticipleVariations.nominativeMasculine": "robiący",
                "infinitive"                                         : "robic",
                "aspectEquivalent"                                   : "pic",
        ].each { slot, form ->
            jdbc.update("insert into word_form (kashubian_entry_id, slot, form, normalized_form) values (1, ?, ?, ?)",
                    slot, form, form.toLowerCase())
        }

        when: "the paradigm is composed in SQL, the way the read model composes it"
        def composed = new JsonSlurper().parseText(jdbc.queryForObject(
                "select word_forms_json(1)::text from kashubian_entry where id = 1", String))

        then: "every parent is one object holding all of its rows, and the top-level forms stay scalars"
        composed == [
                gerundiumVariations                     : [nominative: "robieni", genitivePlural: "robieniow"],
                activeAdjectivalParticipleVariations    : [nominativeMasculine: "robiący"],
                infinitive                              : "robic",
                aspectEquivalent                        : "pic",
        ]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "replaying a recorded create writes the form rows that create wrote"() {
        given: "an entry whose paradigm was recorded as a v3 event"
        createEntry(entryBody(PARADIGM))
        def rowsBeforeRecovery = rowsOf(1L)

        when: "the entries are gone - `kashubian_entry` cascades to `word_form`, so its forms went with them"
        jdbc.execute("TRUNCATE kashubian_entry CASCADE")
        jdbc.execute("""
            select setval(c.oid, 1, false)
              from pg_class c join pg_namespace n on n.oid = c.relnamespace
             where c.relkind = 'S' and n.nspname = 'public'
               and c.relname <> 'event_id_sequence'
        """)
        rowsOf(1L) == [:]

        and: "the startup recreation runs from the log alone"
        seeder.run(new DefaultApplicationArguments(new String[0]))

        then: "the paradigm is rows again, and the same rows"
        rowsOf(1L) == rowsBeforeRecovery
    }

    /** The forms of one entry as the database holds them, keyed by the slot that addresses them. */
    private Map rowsOf(long entryId) {
        jdbc.queryForList("""
            select slot, form, normalized_form
              from word_form
             where kashubian_entry_id = ?
        """, entryId).collectEntries { row -> [(row.slot): [row.form, row.normalized_form]] }
    }

    /** What the GraphQL read model answers for one entry's paradigm. */
    private Map variationOf(long entryId) {
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH),
                asJsonQueryString("graphQL/find_entry_variation.graphql")))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        assert parsed.data.findKashubianEntry: "the entry was not found: $body"
        return parsed.data.findKashubianEntry.variation as Map
    }

    private void createEntry(String body) {
        mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), body))
                .andExpect(status().isCreated())
    }

    /** The REST contract takes a whole aggregate; only its paradigm is of interest here. */
    private String entryBody(Map paradigm) {
        def body = new JsonSlurper().parseText(asJsonString(ENTRY_BODY))
        body.variation = paradigm
        return JsonOutput.toJson(body)
    }

    private static Map deepCopy(Map source) {
        new JsonSlurper().parseText(JsonOutput.toJson(source)) as Map
    }
}
