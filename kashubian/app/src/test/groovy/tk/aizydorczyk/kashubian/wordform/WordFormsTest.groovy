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
 * A paradigm is rows (VARIATION_PLAN.md P1, P2 and P4): one `word_form` row per (entry, slot), the
 * headword among them as the `word` slot (D6), and the read model answering those rows — a form by
 * the slot that means it, the vocabulary of a part of speech by `findFormSlots`. Since P4 the
 * composed `variation` JSON is gone, so these specs pin what replaced it and what the move could
 * break: that writing a paradigm and reading it back is a round trip through rows, that every row
 * keeps the full path that places it (which is what lets a client nest them without guessing, the
 * job `word_forms_json` used to do in SQL), that the headword row is written and rewritten with the
 * entry's word, that a form is a lookup key — the `wordForms` criterion finds an entry by a form it
 * holds and counts the entries it found, not the rows that matched (F6).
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

    /**
     * The same paradigm as the tree a client renders. Note the difference from what `variation` used to
     * answer: the headword row is now in it. Skipping the `word` row was the composed JSON's rule
     * (V1_0_12, so that P1-P3 changed no contract, D5), and it died with that function — a client that
     * nests the rows decides for itself what to do with the entry's own word.
     */
    private static final Map COMPOSED_PARADIGM = [
            word                    : "robiec",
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
    def "a paradigm written through the REST contract is one row per form and reads back as those rows"() {
        when: "an entry carrying that paradigm is created"
        createEntry(entryBody(PARADIGM))

        then: "every form that exists is a row of `word_form`, addressed by (entry, slot)"
        rowsOf(1L) == FORM_ROWS
        and: "and the read model answers exactly those rows - a form is asked for by the slot that means " +
                "it, because a slot is the only identity a form has (D3)"
        readModelFormsOf(1) == FORM_ROWS.collectEntries { slot, pair -> [(slot): pair[0]] }
        and: "nesting them by their own path is the paradigm that was written, empty forms absent - which " +
                "is what a client does since the composed JSON retired, and what proves nothing was lost"
        nestByPath(readModelFormsOf(1)) == COMPOSED_PARADIGM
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
        and: "which is what the read model answers, one entry's own forms and no form of the old paradigm"
        readModelFormsOf(1) == [
                word                                : "robiec",
                gerundium                           : "robieni",
                gerundiumGrammaticalType            : "IMPERFECTIVE",
                "gerundiumVariations.nominative"    : "robieni",
                "gerundiumVariations.instrumental"  : "robieniama",
                infinitive                          : "robiec",
                "pastVariations.firstPersonMasculine": "robił jem",
                "pastVariations.thirdPersonPluralMasculine": "robili",
        ]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the forms of two entries are answered by one query, each entry with its own"() {
        given: "an entry with a paradigm, and a second entry of the same part of speech"
        createEntry(entryBody(PARADIGM))
        createEntry(entryBody('pic', [infinitive: 'pic']))

        when: "both are read asking for their forms"
        def entries = entriesWithFormsOf()

        then: "each entry is answered with its own forms, addressed by the slot that means them - the " +
                "headword among them (D6), and the text of a form is this entry's and never another " +
                "entry's at the same slot, which is what the key of `word_form` says a form is"
        formsOf(entries[0]) == FORM_ROWS.collectEntries { slot, pair -> [(slot): pair[0]] }
        formsOf(entries[1]) == [word: 'pic', infinitive: 'pic']
    }

    def "the vocabulary of a part of speech is a query of its own, and only its own"() {
        when: "a client asks what forms a verb of the first conjugation has"
        def slots = vocabularyOf('CONJUGATION_I')

        then: "it is the vocabulary as the database holds it: the keys a client joins into a label and the " +
                "order the paradigm asks its forms in - the third copy of these tables, in the frontend, " +
                "is what P4 deletes (F3)"
        slots == slotsOfTheVocabularyFor('CONJUGATION_I')
        and: "the group rows are among them, so a client can render the sections and not only their fields"
        slots.any { it[0] == 'pastVariations' && it[2] == 'section' }
        and: "and the one enum-valued slot says it is a choice"
        slots.find { it[0] == 'gerundiumGrammaticalType' }[2] == 'choice'

        when: "the same question is asked of a part of speech described by another paradigm"
        def adverbSlots = vocabularyOf('ADVERB')

        then: "the answer is that paradigm's, and nothing of the verb's is in it"
        adverbSlots == slotsOfTheVocabularyFor('ADVERB')
        adverbSlots.findAll { it[0] == 'infinitive' || it[0] == 'pastVariations' } == []
        and: "while the one slot every entry has - its own word, which is a form too (D6) - is in both, " +
                "because it is not part of any paradigm: it is what an entry is called"
        ['word'].every { s -> adverbSlots.any { it[0] == s } && slots.any { it[0] == s } }
        and: "and so is the spelling-variant family, exactly once (SENSE_PLAN.md D5). Every model class " +
                "declares the family, because the API accepts it for any part of speech; the vocabulary " +
                "states it under `lemma`, the paradigm every part of speech has, because that is where " +
                "a family of the word itself belongs - attached to the inflection paradigms as well, " +
                "this query would answer every inflected part of speech twice for it"
        def family = ['variant', 'variant.spelling', 'variant.spellingSecond', 'variant.spellingThird']
        family.every { s -> slots.count { it[0] == s } == 1 && adverbSlots.count { it[0] == s } == 1 }
    }

    def "asking for the vocabulary without a part of speech is the whole vocabulary"() {
        when: "no sub type is given"
        def all = vocabularyOf(null)

        then: "every row the resolved view holds is answered, of more than one paradigm - the client that " +
                "wants to cache the vocabulary once can do exactly that"
        all.size() == jdbc.queryForObject("select count(*) from public.applicable_form_slot", int)
        ['infinitive', 'nounVariation.nominative', 'base'].every { s -> all.any { it[0] == s } }
        and: "a part of speech the vocabulary describes by no inflection has its word, the variant " +
                "family, and nothing else (D6, D5)"
        vocabularyOf('PREPOSITION') == slotsOfTheVocabularyFor('PREPOSITION')
        vocabularyOf('PREPOSITION').collect { it[0] } ==
                ['variant', 'variant.spelling', 'variant.spellingSecond', 'variant.spellingThird', 'word']
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a spelling variant is a form of the word: one row, the same normalization, and the other spelling reaches the entry that states it"() {
        when: "an entry states another spelling of its word in the variant family (SENSE_PLAN.md D5), " +
                "and a second spelling spelled empty - which is no row, as nowhere else in this schema"
        createEntry(entryBody("żóden", [variant: [spelling: "żôden", spellingSecond: ""]]))

        then: "the family is rows of the entry addressed by their slots, like any other form"
        rowsOf(1L) == [
                "word"            : ["żóden", "zoden"],
                "variant.spelling": ["żôden", "zoden"],
        ]
        and: "the read model answers it under its slot"
        readModelFormsOf(1) == [word: "żóden", "variant.spelling": "żôden"]
        and: "a reader typing either spelling reaches the article that states it - the normalization the " +
                "variant row carries is the headword's own, so this is the one predicate the form " +
                "search already builds, and the entry is still one result though two of its rows match (F6)"
        def page = searchPaged([wordForms: [normalizedForm: [BY_NORMALIZED: "żôden"]]])
        page.select.collect { it.word } == ["żóden"]
        page.total == 1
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
        readModelFormsOf(1) == [word: "robiec"]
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
    def "every row keeps the path that places it, so nesting them by that path is the paradigm"() {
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
            jdbc.update("insert into word_form (kashubian_entry_id, slot, form, normalized_form) " +
                    "values (1, ?, ?, public.normalize_text(?))", slot, form, form)
        }

        when: "the forms are read the way the read model answers them"
        def answered = readModelFormsOf(1)

        then: "each one under its full path: the slot is what places a form, and nothing about the tree is " +
                "left to be guessed"
        answered == [
                "gerundiumVariations.nominative"                          : "robieni",
                "gerundiumVariations.genitivePlural"                     : "robieniow",
                "activeAdjectivalParticipleVariations.nominativeMasculine": "robiący",
                "infinitive"                                             : "robic",
                "aspectEquivalent"                                       : "pic",
        ]
        and: "grouping them by their own path is the tree the composed JSON used to answer with - every " +
                "sibling of a parent there, not the last one written. Since P4 that nesting is the " +
                "client's job, and this is the proof the rows are enough for it"
        nestByPath(answered) == [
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
        // the senses of those entries are not below them any more (`V1_0_18__sense.sql`)
        jdbc.execute("TRUNCATE sense CASCADE")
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

    /** What the read model answers for the forms of both entries at once. */
    private List entriesWithFormsOf() {
        def query = '{ findAllKashubianEntries(page: {start: 0, limit: 10}) { select { id(orderBy: ASC) ' +
                'wordForms { slot form } } } }'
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

    /**
     * The vocabulary as `findFormSlots` answers it, sorted by slot so that it can be compared with the
     * rows of the view: `ordering` is the order *within* a group, which no single flat order expresses.
     */
    private List vocabularyOf(String subType) {
        def of = subType == null ? '' : "(subType: $subType)"
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), JsonOutput.toJson(
                [query: "{ findFormSlots$of { slot labelKey renderKind ordering } }"])))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        assert parsed.errors == null: "the vocabulary was refused: $body"
        return (parsed.data.findFormSlots as List).collect {
            [it.slot, it.labelKey, it.renderKind, it.ordering as int]
        }.sort { it[0] }
    }

    /** The vocabulary of one sub type as the database holds it: the other side of that comparison. */
    private List slotsOfTheVocabularyFor(String subType) {
        jdbc.queryForList("""
            select slot, label_key, render_kind, ordering
              from applicable_form_slot
             where sub_type = ?
        """, subType).collect { [it.slot, it.label_key, it.render_kind, it.ordering as int] }.sort { it[0] }
    }

    /**
     * Rows grouped by their own dotted path: what a client does with `wordForms` to render a paradigm,
     * and therefore what retiring `word_forms_json` moved out of the database.
     */
    private static Map nestByPath(Map formsByPath) {
        def nested = [:]
        formsByPath.each { path, form ->
            def parts = path.tokenize('.')
            def at = nested
            if (parts.size() > 1) {
                parts[0..-2].each { parent ->
                    if (at[parent] == null) {
                        at[parent] = [:]
                    }
                    at = at[parent]
                }
            }
            at[parts[-1]] = form
        }
        return nested
    }

    /** The forms of one entry as the database holds them, keyed by the slot that addresses them. */
    private Map rowsOf(long entryId) {
        jdbc.queryForList("""
            select slot, form, normalized_form
              from word_form
             where kashubian_entry_id = ?
        """, entryId).collectEntries { row -> [(row.slot): [row.form, row.normalized_form]] }
    }

    /** What the GraphQL read model answers for one entry's forms, keyed by the slot that means each. */
    private Map readModelFormsOf(long entryId) {
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH),
                asJsonQueryString("graphQL/find_entry_word_forms.graphql")))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        assert parsed.errors == null: "the entry was refused: $body"
        assert parsed.data.findKashubianEntry: "the entry was not found: $body"
        return parsed.data.findKashubianEntry.wordForms.collectEntries { [(it.slot): it.form] }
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
