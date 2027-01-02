package tk.aizydorczyk.kashubian.homograph

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.DefaultApplicationArguments
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.entry.impl.command.SeedKashubianEntries
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore

import static tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEventKt.EVENT_CONTRACT_VERSION

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.ENTRY_ID_PATH

/**
 * Homographs (HOMOGRAPH_PLAN.md P2, P3): a word may name several articles, the store numbers the
 * senses, and the read model says how many there are. These specs pin what that means:
 * creating one word twice is not a rejection but a second article (the deleted `UniqueWord`
 * validator used to answer 400 — that rejection is exactly what pushed the numeral into the word
 * string, F2); the number is the store's, never the client's (D4); an entry's number is stable
 * while its word is, and a rename takes the next free one (D6); the replay restores recorded
 * numbers instead of re-deriving them (D5); and the read model answers `homographTotal` and
 * `wordMeaningsCount` as correlated counts — senses of the word, not of one entry (D9) — with
 * paging still counting entries (the F6 trap). Since D10 (owner ruling 2027-01-02) the word a
 * group shares is that string ignoring case: the numbers and counts fold `a` and `A` together,
 * while the headwords stay exactly as written.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class HomographsTest extends BaseTest {

    private static final String WORD = "kaszëbsczi"

    @Autowired
    private SeedKashubianEntries seeder

    @Autowired
    private KashubianEntryStore entryStore

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "creating one word a second time is not a rejection: it takes the next sense number"() {
        when: "the same exact word is created three times"
        def first = createEntry(entryBody(WORD))
        def second = createEntry(entryBody(WORD))
        def third = createEntry(entryBody(WORD))

        then: "all three survived, numbered 1, 2, 3 beside an untouched headword (D1, D4)"
        numbersOf(first, second, third) == [1, 2, 3]
        and: "no headword ever grew a numeral — the word is exactly what was sent (F1)"
        jdbc.queryForList("select word from kashubian_entry order by id", String) ==
                [WORD, WORD, WORD]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an entry keeps its number while its word is, and takes the next free one when renamed"() {
        given: "two articles, one word each; the second is numbered 1 of its own word"
        def kept = createEntry(entryBody("słowò"))
        def target = createEntry(entryBody(WORD))
        def renamed = createEntry(entryBody("coś-innego"))

        when: "the third is renamed onto the first one's word"
        updateEntry(renamed, entryBody("słowò"))
        then: "it joins that word as its next sense, and nothing else moved"
        numbersOf(kept, renamed) == [1, 2]
        numberOf(target) == 1

        when: "an ordinary update repeats the same word"
        updateEntry(renamed, entryBody("słowò"))
        then: "the number is stable — an entry's number belongs to its word, not to the update (D6)"
        numberOf(renamed) == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the read model answers the senses of the word, not of one entry, and pages entries still"() {
        given: "two articles under one word, carrying two definitions and one between them"
        def wide = createEntry(entryBody(WORD, 2))
        def thin = createEntry(entryBody(WORD, 1))
        def lone = createEntry(entryBody("samò", 3))

        when: "a reader asks the word"
        def page = entriesForWord(WORD)

        then: "the page is still entries: both articles, counted as themselves (the F6 trap)"
        page.total == 2
        page.select.id.sort() == [wide, thin].sort()
        and: "every row says its number and the size of its group (D7)"
        page.select.find { it.id == wide }.homographNumber == 1
        page.select.find { it.id == thin }.homographNumber == 2
        page.select.every { it.homographTotal == 2 }
        and: "and the badge is the definitions of the word — 2 + 1, not of one article (D9)"
        page.select.every { it.wordMeaningsCount == 3 }

        when: "a lone word is asked"
        def single = entriesForWord("samò").select.first()
        then: "homographTotal is 1 and wordMeaningsCount equals what meaningsCount says today"
        single.homographTotal == 1
        single.homographNumber == 1
        single.wordMeaningsCount == 3
        single.wordMeaningsCount == single.meaningsCount
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a word is that string ignoring case: `A` joins `a` as its next article (D10)"() {
        when: "an article of `a` with one meaning is created, then one of `A` with two"
        def lower = createEntry(entryBody("a"))
        def upper = createEntry(entryBody("A", 2))

        then: "the case-folded group numbers densely, and no headword changed its spelling (D1, D10)"
        numbersOf(lower, upper) == [1, 2]
        jdbc.queryForList("select word from kashubian_entry order by id", String) == ["a", "A"]

        when: "a reader asks either spelling"
        def asLower = entriesForWord("a").select
        def asUpper = entriesForWord("A").select

        then: "every row counts the whole word — the article answering only tells its own spelling (D7, D9, D10)"
        asLower.find { it.id == lower }.homographTotal == 2
        asLower.find { it.id == lower }.wordMeaningsCount == 3
        asUpper.find { it.id == upper }.homographNumber == 2
        asUpper.find { it.id == upper }.homographTotal == 2
        asUpper.find { it.id == upper }.wordMeaningsCount == 3

        when: "a read that names the word — a sense panel, an editor's same-word check — asks it"
        def folded = entriesForWordFolded("a")

        then: "the whole group answers, whatever case its articles are spelled in (D10)"
        folded.total == 2
        folded.select.id.sort() == [lower, upper].sort()

        when: "an editor edits only the case of the first article"
        updateEntry(lower, entryBody("A"))
        then: "the article keeps its number — the word it belongs to did not change (D6, D10)"
        numberOf(lower) == 1
        numberOf(upper) == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a replay restores the recorded numbers, in their recorded order (D5)"() {
        given: "three articles of one word, and the numbers their writes were assigned"
        def first = createEntry(entryBody(WORD))
        def second = createEntry(entryBody(WORD))
        def third = createEntry(entryBody(WORD))
        def before = [first, second, third].collectEntries { [(it): numberOf(it)] }

        when: "the entries are gone and the startup recreation runs from the log alone"
        // a sense is not below an entry any more (`V1_0_18__sense.sql`): the senses go by name
        jdbc.execute("TRUNCATE sense CASCADE")
        jdbc.execute("TRUNCATE kashubian_entry CASCADE")
        jdbc.execute("TRUNCATE localized_text")
        seeder.run(new DefaultApplicationArguments(new String[0]))

        then: "the read model numbers the restored articles exactly as the live ones were"
        // the id comes back as a JSON number; the map is keyed by the Long the create answered
        def restored = entriesForWord(WORD).select
        restored.every { it.homographNumber == before[(it.id as Long)] }
        restored.collect { it.homographNumber }.sort() == [1, 2, 3]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a recovery does not derive a number: it reads the one the log recorded (D5)"() {
        given: "a log row whose create was assigned number 2 of a word nothing else has"
        // an empty table would answer 1 here; only the log knows that write took 2. That is the
        // case the migrated groups are: their numbers came from the migration, not from the order
        // of creates, so re-deriving at recovery would quietly renumber the dictionary.
        recordCreateEvent(entryId: 5L, meaningIds: [5L], senseIds: [7L], homographNumber: 2,
                word: WORD)

        when: "the startup recreation runs from the log alone"
        seeder.run(new DefaultApplicationArguments(new String[0]))

        then: "the restored article carries the recorded number"
        numberOf(5L) == 2
        def row = entriesForWord(WORD).select.first()
        row.homographNumber == 2
        and: "and the group stays exactly as large as the log said it was"
        row.homographTotal == 1
        and: "and its sense came back under the id the log recorded, not a new one (D8)"
        jdbc.queryForObject("select sense_id from meaning where entry_id = 5", Long) == 7L
    }

    private void recordCreateEvent(Map args) {
        def payload = [entryDto: new JsonSlurper().parseText(entryBody(args.word)),
                       entryId: args.entryId, meaningIds: args.meaningIds,
                       senseIds: args.senseIds, homographNumber: args.homographNumber,
                       auditingInformation: [userName: "seeded",
                                            executionTime: "2026-12-20T00:00:00"]]
        // the version is named, not typed: this fixture is a log this build itself would write,
        // and only its payload is what the spec is about (D5)
        jdbc.update("""insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
                       values (nextval('event_id_sequence'), 'CREATE_ENTRY', ?::jsonb,
                               'seeded', timestamp '2026-12-20 00:00:00', ?)""",
                JsonOutput.toJson(payload), EVENT_CONTRACT_VERSION)
    }

    private List<Integer> numbersOf(Long... ids) {
        ids.collect { numberOf(it) }
    }

    private Integer numberOf(Long id) {
        jdbc.queryForObject("select homograph_number from kashubian_entry where id = ?",
                Integer, id)
    }

    private Map entriesForWord(String word) {
        return entriesWordQuery('''{ word: { EQ: "WORD" } }''', word)
    }

    /** The same page asked with the case-folded word operator (D10). */
    private Map entriesForWordFolded(String word) {
        return entriesWordQuery('''{ word: { EQ_IGNORE_CASE: "WORD" } }''', word)
    }

    private Map entriesWordQuery(String whereJson, String word) {
        def query = '''
            { findAllKashubianEntries(page: {start: 0, limit: 10}, where: WHERE) {
                total
                select {
                    id
                    word
                    homographNumber
                    homographTotal
                    wordMeaningsCount
                    meaningsCount
                }
            } }
        '''.replaceAll(/\s+/, " ").replace("WHERE", whereJson.replace("WORD", word))
        def result = mockMvc.perform(post(GRAPH_QL_PATH)
                .content(JsonOutput.toJson([query: query]))
                .header("Authorization", authToken)
                .contentType("application/json"))
        result.andExpect(status().isOk())
        def body = new JsonSlurper().parseText(result.andReturn().response.contentAsString)
        assert !body.errors: "the query failed: ${body.errors}"
        return body.data.findAllKashubianEntries
    }

    private Long createEntry(String body) {
        def created = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), body))
        created.andExpect(status().isCreated())
        return new JsonSlurper().parseText(created.andReturn().response.contentAsString).entryId as Long
    }

    private void updateEntry(Long id, String body) {
        mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, id), body))
                .andExpect(status().isOk())
    }

    /** A whole aggregate under a chosen word, with a chosen number of meanings — every field
     *  that has no sense number in it is the shared fixture's; no `(n)` suffix is ever typed
     *  into a word (F12: the numeral comes from data, never from the fixture). Each meaning is a
     *  link at its position with a sense of its own (D8): the definitions differ, which is what
     *  the specs count on. */
    private String entryBody(String word, int meanings = 1) {
        def body = new JsonSlurper().parseText(asJsonString("json/post_entry_single_all_fields.json"))
        body.word = word
        body.note = null
        def sample = body.meanings[0]
        body.meanings = (1..meanings).collect {
            def link = new LinkedHashMap(sample)
            link.position = it
            link.sense = new LinkedHashMap(link.sense) + [
                    definition  : ["polish": "znaczenie ${it}"],
                    translations: [[language: "pl", text: "bedeutung ${it}"]]]
            return link
        }
        return JsonOutput.toJson(body)
    }
}
