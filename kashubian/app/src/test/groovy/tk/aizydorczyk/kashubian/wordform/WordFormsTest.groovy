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
 * A paradigm is rows (VARIATION_PLAN.md P1 and P2): one `word_form` row per (entry, slot), the
 * headword among them as the `word` slot (D6), and the `variation` the read model answers is
 * composed from those rows. These specs pin what the move could break and nothing else covers:
 * that writing a paradigm and reading it back is a round trip through rows — the same tree, the
 * same absence for a form that does not exist — that the composition nests the rows under their
 * parent instead of letting the last row of a parent win, that the headword row is written and
 * rewritten with the entry's word, and that a form is a lookup key: the `wordForms` criterion finds
 * an entry by a form it holds, and counts the entries it found, not the rows that matched (F6).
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

    /** The rows that entry leaves: no empty form, a normalized text by the rule the search matches,
     *  and the headword itself as the `word` slot — which is what makes one search reach both (D6). */
    private static final Map FORM_ROWS = [
            "word"                                             : ["robiec", "robiec"],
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
                "word"                                            : ["robiec", "robiec"],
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
    def "a form of an entry, and the slot of its paradigm, are fields a query can ask for by name"() {
        given: "an entry with a paradigm, and a second entry of the same part of speech"
        createEntry(entryBody(PARADIGM))
        createEntry(entryBody('pic', [infinitive: 'pic']))

        when: "both are read asking for their forms and for the slots of their paradigm"
        def entries = formsAndSlotsOf()

        then: "each entry is answered with its own forms, addressed by the slot that means them - the " +
                "headword among them (D6), and the text of a form is this entry's and never another " +
                "entry's at the same slot, which is what the key of `word_form` says a form is"
        formsOf(entries[0]) == FORM_ROWS.collectEntries { slot, pair -> [(slot): pair[0]] }
        formsOf(entries[1]) == [word: 'pic', infinitive: 'pic']

        and: "and each with the slots of the paradigm that describes its part of speech: the vocabulary " +
                "as the database holds it, with the keys a client joins into a label and the order the " +
                "paradigm asks its forms in (F3)"
        def slots = slotsOfTheVocabularyFor('CONJUGATION_I')
        slotsOf(entries[0]) == slots
        slotsOf(entries[1]) == slots
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "writing an entry with no paradigm leaves its headword row and nothing else"() {
        given: "an entry with that paradigm"
        createEntry(entryBody(PARADIGM))
        rowsOf(1L) == FORM_ROWS

        when: "the same entry is written with an empty paradigm"
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/1"), entryBody([:])))
                .andExpect(status().isOk())

        then: "nothing of the old paradigm is left behind, and the entry still has the form it is named by"
        rowsOf(1L) == ["word": ["robiec", "robiec"]]
        variationOf(1) == [:]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an entry keeps the headword row of the word it has, not of the word it had"() {
        given: "an entry with that paradigm"
        createEntry(entryBody(PARADIGM))
        rowsOf(1L)["word"] == ["robiec", "robiec"]

        when: "its word is corrected"
        def renamed = entryBody(PARADIGM).replace('"word":"robiec"', '"word":"robic"')
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/1"), renamed))
                .andExpect(status().isOk())

        then: "the `word` row is the new word: the columns are the source, and this row is written from " +
                "the same draft, so the two cannot drift apart"
        rowsOf(1L)["word"] == ["robic", "robic"]
        and: "and the entry is found by a prefix only that row answers - no form of its paradigm starts " +
                "with the new word"
        foundByForm("robic") == ["robic"]
        and: "the old word still reaches it, through the infinitive form it genuinely holds - which is the " +
                "point of the rows: a form is a lookup key even when it is also the word an entry used to have"
        foundByForm("robiec") == ["robic"]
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

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an entry is found by a form it holds, and one entry is one result however many of its forms matched"() {
        given: "two entries: one with a paradigm, one with a bare infinitive"
        createEntry(entryBody(PARADIGM))
        createEntry(entryBody("pic", [infinitive: "pic"]))

        when: "a reader types an inflected form - the spellings inside the old blob were not reachable at all (F1)"
        then: "the entry that holds that form is found"
        foundByForm("robił") == ["robiec"]

        when: "the term is a prefix of the headword and of several forms of that one entry"
        then: "the answer is one entry: the total counts entries, not the rows that matched, and a page " +
                "does not repeat what its own page of ids did not repeat (F6)"
        def page = searchPaged([wordForms: [normalizedForm: [BY_NORMALIZED: "rob"]]])
        page.select.collect { it.word } == ["robiec"]
        page.total == 1

        when: "the term is a word rather than an inflection"
        then: "the headword row answers it, so one criterion covers both searches (D6)"
        foundByForm("pic") == ["pic"]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a form of one entry is not a form of another"() {
        given: "two entries, each holding its own paradigm"
        createEntry(entryBody(PARADIGM))
        createEntry(entryBody("pic", [infinitive: "pic", gerundium: "picie"]))

        when: "the search asks for a form only the first entry has"
        then: "the join is on the row's own entry, not on any entry holding a form like it"
        foundByForm("robieni") == ["robiec"]
        and: "and the same for a form only the second has"
        foundByForm("picie") == ["pic"]
    }

    /** What the read model answers for the forms and the paradigm slots of both entries at once. */
    private List formsAndSlotsOf() {
        def query = '{ findAllKashubianEntries(page: {start: 0, limit: 10}) { select { id(orderBy: ASC) ' +
                'wordForms { slot form } wordFormSlots { slot labelKey renderKind ordering } } } }'
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), JsonOutput.toJson([query: query])))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        assert parsed.errors == null: "the entries were refused: $body"
        def select = parsed.data.findAllKashubianEntries.select as List
        assert select.size() == 2: "both entries were asked for: $body"
        return select
    }

    private static Map formsOf(Map entry) {
        entry.wordForms.collectEntries { [(it.slot): it.form] }
    }

    private static List slotsOf(Map entry) {
        entry.wordFormSlots.collect { [it.slot, it.labelKey, it.renderKind, it.ordering as int] }.sort { it[0] }
    }

    /** The vocabulary of one sub type as the database holds it: the other side of that comparison. */
    private List slotsOfTheVocabularyFor(String subType) {
        jdbc.queryForList("""
            select slot, label_key, render_kind, ordering
              from applicable_form_slot
             where sub_type = ?
        """, subType).collect { [it.slot, it.label_key, it.render_kind, it.ordering as int] }.sort { it[0] }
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
        entryBody("robiec", paradigm)
    }

    private String entryBody(String word, Map paradigm) {
        def body = new JsonSlurper().parseText(asJsonString(ENTRY_BODY))
        body.word = word
        body.variation = paradigm
        return JsonOutput.toJson(body)
    }

    /** The words of the entries the `wordForms` criterion found, in the order the query answers them. */
    private List foundByForm(String term) {
        searchPaged([wordForms: [normalizedForm: [BY_NORMALIZED: term]]]).select.collect { it.word }
    }

    /** The paged answer of an entry search, `total` and `pages` included — the count is part of what is pinned. */
    private Map searchPaged(Map where) {
        def query = "{ findAllKashubianEntries(page: {start: 0, limit: 10}, where: ${asGraphQlInput(where)}) " +
                "{ total pages select { id(orderBy: ASC) word } } }"
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), JsonOutput.toJson([query: query])))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        assert parsed.errors == null: "the search was refused: $body"
        return parsed.data.findAllKashubianEntries as Map
    }

    /**
     * A criteria map as a GraphQL input literal. Inline rather than in a `graphQL/` fixture: the
     * term is what each of these specs varies, and a fixture file would mean one file per term.
     */
    private static String asGraphQlInput(Object value) {
        if (value instanceof Map) {
            return "{${value.collect { key, nested -> "$key: ${asGraphQlInput(nested)}" }.join(', ')}}"
        }
        return value instanceof String ? "\"$value\"" : value.toString()
    }

    private static Map deepCopy(Map source) {
        new JsonSlurper().parseText(JsonOutput.toJson(source)) as Map
    }
}
