package tk.aizydorczyk.kashubian.sense

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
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
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.ENTRY_ID_PATH

/**
 * A sense is shared, the link to it is not (SENSE_PLAN.md D1), and the write path says which of
 * the two an edit touches (D8): a link naming a sense reuses that sense, a link describing one
 * writes content into the sense at that position. These specs pin what the write path owes those
 * two readings, because both are invisible in the response and one of them is easy to get wrong:
 *
 * <ul>
 *   <li>linking an existing sense adds no sense row, and the link's id is its own — the one id
 *       serving both rows is what made a shared sense unrepresentable (D8 ends it);</li>
 *   <li>a create that *describes* a sense still makes its own sense: D11 warns about a definition
 *       that already exists, it never silently reuses one;</li>
 *   <li>D7's two different acts: editing a sense an entry links changes it for every entry that
 *       links it (it is one row, no copy-on-write), while naming another sense moves this entry's
 *       link and leaves the sense it came from to the others;</li>
 *   <li>a payload's position pairs with the stored link at that position, so a write neither moves
 *       a reader's numbering nor re-creates a link that exists; a link the payload omits goes, and
 *       its sense goes only if it was the last link (the deferred trigger's rule).</li>
 * </ul>
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class SenseLinkingTest extends BaseTest {

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a link naming a sense points at that sense, under an id of its own"() {
        given: "an entry describing a sense"
        def first = createEntry(entryBody("mòrze", [described("mòrze", "sea")]))

        when: "a second entry links that same sense by id"
        def second = createEntry(entryBody("mòrze", [named(first.senseIds[0])]))

        then: "the second entry's link points at the sense it named, and no second copy was made"
        second.senseIds == first.senseIds
        senseRows() == 1
        linkRows() == 2
        sensesOf(second.entryId) == first.senseIds
        and: "the link's id is its own, not the sense's: one row per half (D8)"
        second.meaningIds != first.meaningIds
        and: "both entries read the one definition"
        sensesOf(first.entryId) == sensesOf(second.entryId)
        definitionOf(first.senseIds[0]) == "mòrze"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a create that describes a sense makes its own sense: the warning never reuses one"() {
        given: "one entry describing a definition"
        def first = createEntry(entryBody("słowo", [described("to samo znaczenie", "same")]))

        when: "another entry describes exactly that definition, without naming a sense"
        def second = createEntry(entryBody("słowo", [described("to samo znaczenie", "same")]))

        then: "it is a second sense — the store does not decide identity from text (D11's warning " +
              "offers, it does not reuse)"
        second.senseIds != first.senseIds
        senseRows() == 2
        definitionOf(second.senseIds[0]) == "to samo znaczenie"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "editing a sense two entries link changes it for both: it is one row (D7's shared edit)"() {
        given: "two entries linking one sense"
        def first = createEntry(entryBody("mòrze", [described("mòrze", "sea")]))
        def second = createEntry(entryBody("mòrze", [named(first.senseIds[0])]))

        when: "the second entry writes that sense again, with another definition and another word"
        updateEntry(second.entryId, entryBody("mòrze", [described("morze Bałtyckie", "baltic sea")]))

        then: "the sense is the same row it was, edited in place — no copy for the editor who forked nothing"
        sensesOf(second.entryId) == first.senseIds
        senseRows() == 1
        and: "and the entry that never touched it reads the new text: the definition is not per entry"
        definitionOf(first.senseIds[0]) == "morze Bałtyckie"
        translationWords(first.senseIds[0]) == ["baltic sea"]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "naming another sense moves this entry's link and leaves the sense it came from (D7's fork)"() {
        given: "two entries sharing one sense, and a second sense of its own"
        def first = createEntry(entryBody("mòrze", [described("mòrze", "sea")]))
        def second = createEntry(entryBody("mòrze", [named(first.senseIds[0])]))
        def other = createEntry(entryBody("jezoro", [described("jezoro", "lake")]))

        when: "the second entry's link is moved to the other sense"
        updateEntry(second.entryId, entryBody("mòrze", [named(other.senseIds[0])]))

        then: "the link points at the sense it named, and the sense it left keeps its other link"
        sensesOf(second.entryId) == other.senseIds
        sensesOf(first.entryId) == first.senseIds
        and: "no content was written into either sense by a link that only names one"
        definitionOf(first.senseIds[0]) == "mòrze"
        definitionOf(other.senseIds[0]) == "jezoro"
        and: "the link itself is the row it was — moving a sense is not re-creating a link"
        linkRows() == 3
        senseRows() == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a link the payload leaves out goes, and so does a sense whose last link went with it"() {
        given: "one entry with two senses, the second of them shared with another entry"
        def first = createEntry(entryBody("kòl", [described("kòło", "wheel"),
                                                  described("koło zębate", "gear")]))
        def shared = first.senseIds[1]
        def other = createEntry(entryBody("kółko", [named(shared)]))

        when: "the first entry is saved with one meaning: the payload names only position 1"
        updateEntry(first.entryId, entryBody("kòl", [described("kòło", "wheel")]))

        then: "the link at position 2 is gone, and the sense it pointed at is not: the other entry " +
              "still means it, and that is the only reason it survives (D1)"
        sensesOf(first.entryId) == [first.senseIds[0]]
        sensesOf(other.entryId) == [shared]
        linkRows() == 2
        definitionOf(shared) == "koło zębate"

        when: "the entry that was the last to link it is deleted"
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH$ENTRY_ID_PATH", other.entryId)
                .header("Authorization", authToken))
                .andExpect(status().isNoContent())

        then: "the sense with no links left is removed with it, definition rows and all — the schema's " +
              "rule, not a choice made in the store"
        senseIds() == [first.senseIds[0]]
        definitionRowsOf(shared) == 0
        senseRows() == 1
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "detaching a shared sense is two saves: describe the copy, then move the link to it (D7)"() {
        given: "two entries linking one sense"
        def first = createEntry(entryBody("mòrze", [described("mòrze", "sea")]))
        def shared = first.senseIds[0]
        def second = createEntry(entryBody("mòrze", [named(shared)]))

        when: "the first entry writes its own copy of that sense at a new position"
        def withCopy = updateEntry(first.entryId, entryBody("mòrze",
                [named(shared), described("morze Bałtyckie", "baltic sea")]))
        def own = withCopy.senseIds[1]

        then: "the new position is a new sense, and the shared one is untouched — a position the entry " +
              "did not have cannot edit anything"
        withCopy.senseIds == [shared, own]
        sensesOf(first.entryId) == [shared, own]
        definitionOf(own) == "morze Bałtyckie"
        definitionOf(shared) == "mòrze"

        when: "and it moves its original link onto that copy, leaving the extra position out"
        updateEntry(first.entryId, entryBody("mòrze", [named(own)]))

        then: "the entry means only its own sense now, and the sense it left stays for the entry that " +
              "still links it — D7's fork, whose whole point is that the others keep their meaning"
        sensesOf(first.entryId).size() == 1
        sensesOf(second.entryId) == [shared]
        definitionOf(shared) == "mòrze"
        and: "the extra link is gone and no sense was orphaned by the move"
        linkRows() == 2
        senseRows() == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "moving a link off the only entry that meant a sense leaves no sense behind (D11's link-one-instead)"() {
        given: "an entry meaning one thing with two senses of its own, and another entry stating one of them too"
        def mine = createEntry(entryBody("fish", [described("to co pływa", "it swims"),
                                                  described("ryba (łac. Pisces)", "fish")]))
        def ownCopy = mine.senseIds[1]
        def other = createEntry(entryBody("rëba", [described("ryba (łac. Pisces)", "fish")]))

        when: "the editor answers their own copy by linking the sense that was already there"
        updateEntry(mine.entryId, entryBody("fish", [described("to co pływa", "it swims"),
                                                     named(other.senseIds[0])]))

        then: "the entry means the other entry's sense at that position now"
        sensesOf(mine.entryId) == [mine.senseIds[0], other.senseIds[0]]
        and: "and the copy nobody means any more is gone — its id, its row, its definition text. " +
             "The move is the other half of the rule a deleted link already followed (V1_0_25)"
        !senseIds().contains(ownCopy)
        definitionRowsOf(ownCopy) == 0
        senseIds() == [mine.senseIds[0], other.senseIds[0]]
        and: "the shared sense is untouched, and the other entry still means it"
        sensesOf(other.entryId) == [other.senseIds[0]]
        definitionOf(other.senseIds[0]) == "ryba (łac. Pisces)"
        and: "three links and the two senses they mean: nothing else went with the move"
        linkRows() == 3
        senseRows() == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a payload position pairs with the stored link at that position (D8)"() {
        given: "an entry with one meaning"
        def first = createEntry(entryBody("kòl", [described("kòło", "wheel")]))

        when: "it is saved with two meanings, the first one the same position"
        def rewritten = updateEntry(first.entryId, entryBody("kòl",
                [described("kòło (1.)", "wheel"), described("koło zębate", "gear")]))

        then: "the link at position 1 is the row it was, keeping its sense: an editor changing the " +
              "first meaning does not move or re-create it"
        rewritten.meaningIds[0] == first.meaningIds[0]
        rewritten.senseIds[0] == first.senseIds[0]
        and: "the position the entry did not have becomes a new link to a new sense"
        sensesOf(first.entryId) == [first.senseIds[0], rewritten.senseIds[1]]
        sensesOf(first.entryId)[1] == rewritten.senseIds[1]
        definitionOf(rewritten.senseIds[1]) == "koło zębate"
        and: "and the numbering the reader counts is the payload's, unchanged in place"
        positionsOf(first.entryId) == [1, 2]
        definitionOf(first.senseIds[0]) == "kòło (1.)"
    }

    /** The ids of a write, as `Long`: what the database answers with, so the specs compare numbers
     *  without tripping on the `Integer` a small JSON number parses to. */
    private Map readIds(String json) {
        def response = new JsonSlurper().parseText(json) as Map
        return [entryId                    : response.entryId as Long,
                meaningIds                 : asIds(response.meaningIds),
                senseIds                   : asIds(response.senseIds),
                sensesWithTheSameDefinition: asIds(response.sensesWithTheSameDefinition)]
    }

    private static List<Long> asIds(List ids) {
        return (ids ?: []).collect { it as Long }
    }

    private Map createEntry(String body) {
        def created = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), body))
        created.andExpect(status().isCreated())
        return readIds(created.andReturn().response.contentAsString)
    }

    private Map updateEntry(Long entryId, String body) {
        def updated = mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH$ENTRY_ID_PATH", entryId), body))
        updated.andExpect(status().isOk())
        return readIds(updated.andReturn().response.contentAsString)
    }

    /** A whole entry as the contract takes it, its meanings being what each spec varies. The
     *  positions are the list's order, dense from 1 — which is what the contract's
     *  `PositionDenseFromOne` asks for, and what the store pairs stored links by (D8). */
    private static String entryBody(String word, List<Map> meanings) {
        return JsonOutput.toJson([
                word               : word,
                partOfSpeech       : "NOUN",
                partOfSpeechSubType: "NEUTER",
                meanings           : meanings.withIndex().collect { link, index ->
                    [position: index + 1] + link
                },
        ])
    }

    /** A meaning that describes a sense: content only, no id (D8 — a content object never names itself). */
    private static Map described(String definition, String translation) {
        return [sense: [definition: [polish: definition],
                        translations: [[language: "pl", text: translation]]]]
    }

    /** A meaning that names a sense the dictionary already has. */
    private static Map named(Long senseId) {
        return [senseId: senseId]
    }

    private List<Long> sensesOf(Long entryId) {
        jdbc.queryForList("""
            select m.sense_id from meaning m where m.entry_id = ? order by m.position
        """, Long, entryId)
    }

    private List<Integer> positionsOf(Long entryId) {
        jdbc.queryForList("select position from meaning where entry_id = ? order by position",
                Integer, entryId)
    }

    private String definitionOf(Long senseId) {
        jdbc.queryForObject("""
            select content from localized_text
             where owner_table = 'sense' and owner_id = ? and field = 'definition' and language = 'pl'
        """, String, senseId)
    }

    private List<String> translationWords(Long senseId) {
        jdbc.queryForList("select text from translation where sense_id = ? order by id", String, senseId)
    }

    private int definitionRowsOf(Long senseId) {
        jdbc.queryForObject("""
            select count(*) from localized_text
             where owner_table = 'sense' and owner_id = ? and field = 'definition'
        """, Integer, senseId)
    }

    private long senseRows() {
        jdbc.queryForObject("select count(*) from sense", Long)
    }

    private long linkRows() {
        jdbc.queryForObject("select count(*) from meaning", Long)
    }

    private List<Long> senseIds() {
        jdbc.queryForList("select id from sense order by id", Long)
    }
}
