package tk.aizydorczyk.kashubian.sense

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.ENTRY_ID_PATH

/**
 * D11's `SenseAlreadyExists`: a create that describes a definition the dictionary already has is
 * not refused — it answers with the ids of the senses that say it, so the editor's "did you mean
 * one of these?" can offer them to link instead. These specs pin the boundary of a thing that is
 * a warning and not a validator, because both readings look the same in one screenshot:
 *
 * <ul>
 *   <li>the write happens: an editor may mean a new sense that reads like an old one (P2 measured
 *       that identical text is not proof of identity — 759 groups match on definition alone);</li>
 *   <li>it is asked before the write, so it never names the senses this very create is making, and
 *       only on creates: an update editing a sense it links is what sharing one means (D7);</li>
 *   <li>a link that *names* a sense chose one on purpose — never asked about;</li>
 *   <li>the key is the Polish definition text, verbatim or folded for case and spacing only:
 *       accents are not folded, and a sense written in another language only has no key (D2's
 *       tier 2).</li>
 * </ul>
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class SenseAlreadyExistsWarningTest extends BaseTest {

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a create describing a definition another sense states answers with that sense, and writes anyway"() {
        given: "a sense the dictionary already has"
        def existing = createEntry(entryBody("rëba", [described("ryba (łac. Pisces)", "fish")]))

        when: "an editor types exactly that definition again"
        def created = createEntry(entryBody("rëba", [described("ryba (łac. Pisces)", "fish")]))

        then: "the create is not refused — D11 is a warning, not a validator"
        created.entryId > existing.entryId
        and: "the ids offered are the senses that already say it"
        created.sensesWithTheSameDefinition == existing.senseIds
        and: "and the entry the editor wrote is its own sense: nothing was reused without being asked"
        created.senseIds != existing.senseIds
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the match folds case and spacing, and stops there (the D2 tier-2 key)"() {
        given: "a definition with the spacing and case an editor types without looking"
        createEntry(entryBody("rëba", [described("Rëba   je   ryba.", "fish")]))

        expect: "the same text typed in another case and spacing is found"
        sensesOffered(described("rëba je RYBA.", "fish")) == [1L]

        and: "but an accent is not noise: two different words are two different definitions"
        sensesOffered(described("rëba jest ryba", "fish")) == []
        sensesOffered(described("Reba je ryba.", "fish")) == []
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a link naming a sense is not asked about: it already chose one"() {
        given: "a sense the dictionary has"
        def existing = createEntry(entryBody("rëba", [described("ryba (łac. Pisces)", "fish")]))

        when: "another entry links that sense by id"
        def linked = createEntry(entryBody("rëba", [named(existing.senseIds[0])]))

        then: "no warning — and the ids the create answers with are the sense it named"
        linked.sensesWithTheSameDefinition == []
        linked.senseIds == existing.senseIds
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the answer never names the senses this create is making"() {
        when: "one entry's two meanings state the same definition — 187 such pairs exist in the corpus"
        def madeBoth = createEntry(entryBody("kòl", [described("to samo", "same"),
                                                     described("to samo", "same")]))

        then: "nothing existed before this write, so nothing is offered: the editor is not told about " +
              "its own keystroke"
        madeBoth.sensesWithTheSameDefinition == []
        and: "the create still wrote two senses, as D11 never reuses one"
        madeBoth.senseIds.size() == 2

        when: "a later entry states that definition"
        def later = createEntry(entryBody("kòło", [described("to samo", "same")]))

        then: "both earlier senses are offered once each, in the order their ids go"
        later.sensesWithTheSameDefinition == madeBoth.senseIds
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a definition written in another language has no key to ask with, and an update is never asked"() {
        given: "a sense whose definition is German only"
        def german = createEntry(entryBody("See", [[sense: [definition: [german: "das Meer"],
                                                             translations: [[language: "pl", text: "morze"]]]]]))

        expect: "the warning asks in Polish, the one language the corpus and the editor share: guessing " +
                "across languages would be a different claim"
        sensesOffered([sense: [definition: [german: "das Meer"]]]) == []
        and: "a Polish definition matching a sense that has none is not a match either"
        sensesOffered(described("das Meer", "sea")) == []

        when: "the entry that owns the German sense writes it again, in another case"
        def edited = updateEntry(german.entryId, entryBody("See",
                [[sense: [definition: [german: "Das MEER"]]]]))

        then: "an update editing a sense it links is not asked about (D7): the answer stays empty"
        edited.sensesWithTheSameDefinition == []
    }

    private List<Long> sensesOffered(Map meaning) {
        return asIds(createEntry(entryBody("słowo", [meaning])).sensesWithTheSameDefinition)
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

    /** The ids of a write, as `Long`: the JSON number a small id parses to is an `Integer`, and the
     *  database answers with a `Long`. */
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

    private static Map described(String definition, String translation) {
        return [sense: [definition: [polish: definition],
                        translations: [[language: "pl", text: translation]]]]
    }

    private static Map named(Long senseId) {
        return [senseId: senseId]
    }
}
