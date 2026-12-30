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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.ENTRY_ID_PATH

/**
 * The sense is the read model's node (SENSE_PLAN.md P5): a `Sense` answers its own definition, its
 * translation rows, its relations and its reach (`usedByEntries`); a `MeaningLink` answers only the
 * numbering it carries. These specs pin the contract as the reader and the editor will use it:
 *
 * <ul>
 *   <li>one sense, read once, however many entries link it — and `usedByEntries` counts them
 *       without a second query per row (D11);</li>
 *   <li>`findAllSenses` is the assignment picker: it searches by definition text and by translation
 *       (the two ways an author knows a meaning), pre-filters by the part of speech of the linking
 *       entries (D11), pages senses — never links — and answers their reach with the page;</li>
 *   <li>the reverse dictionary (`findEntriesByTranslation`) reaches entries through the translated
 *       word, by the normalized rule and only inside the language named (D9);</li>
 *   <li>`meanings` is answered in the numbering the reader counts — the link's `position` — and a
 *       re-link moves what a number means, not the number (D1);</li>
 *   <li>what P5 retired stays retired: `findMeaning`, `findAllMeanings`, and the wide
 *       four-language `translation` node are refused, not answered empty.</li>
 * </ul>
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class SenseReadModelTest extends BaseTest {

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a sense is read as the node it is: its text, its translation rows, and how far it reaches"() {
        given: "one entry describing a sense with two words, and a second entry linking it"
        def first = createEntry(entryBody("mòrze", [senseWith(
                [polish: "zbiornik wodny"],
                [[language: "pl", text: "morze"], [language: "de", text: "Meer"]])]))
        def second = createEntry(entryBody("mòrze", [named(first.senseIds[0])]))

        when: "the sense itself is asked for, not one entry's copy of it"
        def answered = ask("""
            { findSense(id: ${first.senseIds[0]}) {
                id origin usedByEntries
                definition { polish english }
                translations { id language text normalizedText }
                hyperonym { id }
                hyperonyms hyponyms
                synonyms { id } antonyms { id } examples { id } idioms { id }
                proverbs { id } quotes { id }
            } }
        """).data.findSense

        then: "its own fields, its two words as the two rows they are, each keyed by the rule the " +
              "search matches — and nothing invented where the dictionary is silent"
        answered.id == first.senseIds[0]
        answered.definition.polish == "zbiornik wodny"
        answered.definition.english == null
        answered.translations.size() == 2
        answered.translations.collect { [it.language, it.text, it.normalizedText] } ==
                [["pl", "morze", "morze"], ["de", "Meer", "meer"]]
        answered.hyperonym == null
        [answered.hyperonyms, answered.hyponyms, answered.synonyms, answered.antonyms,
         answered.examples, answered.idioms, answered.proverbs, answered.quotes].every { it == [] }

        and: "the reach the picker shows (D11): both entries mean it, counted over the links"
        answered.usedByEntries == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the picker searches senses by definition and by translation in one query, paged and counted as senses"() {
        given: "three senses, one of them meant by two entries"
        def palka = createEntry(entryBody("palka", [senseWith(
                [polish: "długi przedmiot z drewna"],
                [[language: "pl", text: "pałka"], [language: "pl", text: "pałka baseballowa"]])]))
        def patyk = createEntry(entryBody("patyk", [senseWith(
                [polish: "kawałek gałęzi"], [[language: "pl", text: "patyk"]])]))
        createEntry(entryBody("kij", [named(palka.senseIds[0])]))
        def unrelated = createEntry(entryBody("kòl", [senseWith(
                [polish: "element pojazdu"], [[language: "de", text: "Rad"]])]))

        when: "the picker searches a definition fragment"
        def byDefinition = findAllSenses('{ definition: { polish: { _LIKE: "drewna" } } }')

        then: "the sense whose definition says it — and only it, once, though two entries link it"
        byDefinition.total == 1
        byDefinition.select*.id == [palka.senseIds[0]]

        when: "the picker searches the translated word instead — typing Polish to find Kashubian meanings"
        def byTranslation = findAllSenses("""
            { translation: { language: { EQ: "pl" }, normalizedText: { BY_NORMALIZED: "PAŁKA" } } }
        """)

        then: "both rows of that sense lead to the one sense (D4 rows do not split it), and the other " +
              "sense's own Polish word does not reach it"
        byTranslation.total == 1
        byTranslation.select*.id == [palka.senseIds[0]]

        when: "the author states both halves of what they know: this definition, translated thus"
        def combined = findAllSenses("""
            { definition: { polish: { _LIKE: "przedmiot" } },
              translation: { language: { EQ: "pl" }, normalizedText: { BY_NORMALIZED: "pat" } } }
        """)

        then: "a sense matches only when both hold of it — the one search, not the union of two"
        combined.total == 0

        when: "and the picker pages everything that has a Polish word"
        def page = ask("""
            { findAllSenses(page: {start: 0, limit: 2}, where: {
                    translation: { language: { EQ: "pl" }, normalizedText: { BY_NORMALIZED: "" } }
                }) { total pages select { id usedByEntries } } }
        """).data.findAllSenses

        then: "the count is of senses — two, though three Polish rows and three links lead to " +
              "them — and every row carries its reach, answered with the page and not in a second " +
              "query per row (D11)"
        page.total == 2
        page.pages == 1
        page.select.size() == 2
        page.select.find { it.id == palka.senseIds[0] }.usedByEntries == 2
        page.select.find { it.id == patyk.senseIds[0] }.usedByEntries == 1
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the reverse dictionary finds entries by the word their sense means, in the language named"() {
        given: "one sense translated into Polish (two words) and German, meant by one entry"
        def entry = createEntry(entryBody("palka", [senseWith(
                [polish: "długi przedmiot"],
                [[language: "pl", text: "pałka"], [language: "pl", text: "palik"],
                 [language: "de", text: "Stock"]])]))

        when: "a reader types the Polish word without its diacritics"
        def found = findEntriesByTranslation("pl", "pal")

        then: "the entry whose sense means it — found through the index, by one prefix, both rows " +
              "of the language leading to the one entry"
        found.total == 1
        found.select*.id == [entry.entryId]

        when: "the same letters are searched in another language"
        def otherLanguage = findEntriesByTranslation("de", "pal")

        then: "they reach nothing: a row answers only for the language it is (D9)"
        otherLanguage.total == 0

        and: "and the German word reaches the entry, in German"
        findEntriesByTranslation("de", "stock").total == 1
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an entry's senses are answered in the reader's numbering, and re-linking moves the sense, not the number"() {
        given: "an entry with three senses"
        def entry = createEntry(entryBody("kòl", [
                senseWith([polish: "pierwszy"], [[language: "pl", text: "jeden"]]),
                senseWith([polish: "drugi"], [[language: "pl", text: "dwa"]]),
                senseWith([polish: "trzeci"], [[language: "pl", text: "trzy"]])]))

        when: "the editor re-links it — the same positions now name other senses — and the entry is read"
        updateEntry(entry.entryId, entryBody("kòl", [
                named(entry.senseIds[2]), named(entry.senseIds[0]), named(entry.senseIds[1])]))
        def answered = ask("""
            { findKashubianEntry(id: ${entry.entryId}) {
                meaningsCount
                meanings { id position sense { id definition { polish } } }
            } }
        """).data.findKashubianEntry

        then: "the list is the numbering: positions dense from 1, each link carrying the sense that " +
              "number now means — order is `position`, never the order the rows were created in (D1)"
        answered.meaningsCount == 3
        answered.meanings*.position == [1, 2, 3]
        answered.meanings*.sense*.id == [entry.senseIds[2], entry.senseIds[0], entry.senseIds[1]]
        answered.meanings*.sense*.definition.polish == ["trzeci", "pierwszy", "drugi"]
        and: "the links themselves are the rows they were — renumbering a list is not re-creating it"
        answered.meanings*.id.sort() == entry.meaningIds.sort()
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an entry is searched by what it means through the `senses` criteria, once per entry"() {
        given: "one entry meaning the same thing twice, and one that does not mean it"
        def both = createEntry(entryBody("kòl", [
                senseWith([polish: "koło zębate 1"], [[language: "pl", text: "jedno"]]),
                senseWith([polish: "koło zębate 2"], [[language: "pl", text: "dwa"]])]))
        createEntry(entryBody("inkszi", [senseWith([polish: "cos zowsiym"],
                [[language: "pl", text: "trzeci"]])]))

        when: "entries are searched by a fragment of a sense definition"
        def found = ask("""
            { findAllKashubianEntries(page: {start: 0, limit: 10}, where:
                    ${asGraphQlInput([senses: [definition: [polish: [_LIKE: "zębate"]]]])})
                { total pages select { id word } } }
        """).data.findAllKashubianEntries

        then: "two matching senses match the entry, and the entry — not the match — is counted"
        found.total == 1
        found.select*.id == [both.entryId]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the picker pre-filters by the part of speech of the entries that mean a sense (D11)"() {
        given: "one sense a noun means, the same sense also meant by a verb, and one only verbs mean"
        def shared = createEntry(entryBody("słowò", [senseWith([polish: "mówić słowa"],
                [[language: "pl", text: "mówić"]])]))
        createEntry(verbBody("rzec", [named(shared.senseIds[0])]))
        def verbOnly = createEntry(verbBody("mòc", [senseWith([polish: "miec mòc"],
                [[language: "pl", text: "moc"]])]))

        when: "the picker searches Polish words pre-filtered to nouns — a synonym of a noun " +
              "shouldn't lead with verb senses (§5)"
        def asNouns = findAllSenses("""
            { translation: { language: { EQ: "pl" }, normalizedText: { BY_NORMALIZED: "" } },
              kashubianEntry: { partOfSpeech: { EQ: "NOUN" } } }
        """)

        then: "a sense some noun means is offered; a sense only verbs mean is not. A shared sense " +
              "has no part of speech of its own — the filter reaches it through its links (D1)"
        asNouns.select*.id == [shared.senseIds[0]]

        when: "the same search is pre-filtered to verbs"
        def asVerbs = findAllSenses("""
            { translation: { language: { EQ: "pl" }, normalizedText: { BY_NORMALIZED: "" } },
              kashubianEntry: { partOfSpeech: { EQ: "VERB" } } }
        """)

        then: "every sense a verb means answers, shared or not"
        asVerbs.select*.id.sort() == [shared.senseIds[0], verbOnly.senseIds[0]].sort()
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "what P5 retired is refused, not answered empty"() {
        given: "an entry with one meaning, so a retired query could answer something"
        def entry = createEntry(entryBody("słowo", [senseWith([polish: "bedit"],
                [[language: "pl", text: "jest"]])]))

        expect: "each retired shape fails the query rather than quietly answering nothing"
        refused("""{ findMeaning(id: ${entry.senseIds[0]}) { id } }""")
        refused("""{ findAllMeanings(page: {start: 0, limit: 1}) { total } }""")
        refused("""{ findKashubianEntry(id: ${entry.entryId}) {
                       meanings { translation { polish } } } }""")
        refused("""{ findKashubianEntry(id: ${entry.entryId}) {
                       senses { id } } }""")
        refused("""{ findAllKashubianEntries(where:
                       { meanings: { translation: { normalizedPolish: { BY_NORMALIZED: "jest" } } } })
                       { total } }""")
    }

    /** A query GraphQL must reject — a retired field is an unknown field, and that is how the
     *  contract says “no such thing”. */
    private boolean refused(String query) {
        ask(query).errors != null
    }

    private Map findAllSenses(String where) {
        def found = ask("""
            { findAllSenses(page: {start: 0, limit: 10}, where: $where)
                { total pages select { id definition { polish } translations { language text }
                                       usedByEntries } } }
        """)
        assert found.errors == null: "the sense search was refused: ${JsonOutput.toJson(found)}"
        found.data.findAllSenses as Map
    }

    private Map findEntriesByTranslation(String language, String text) {
        def found = ask("""
            { findEntriesByTranslation(page: {start: 0, limit: 10}, language: "$language", text: "$text")
                { total pages select { id word } } }
        """)
        assert found.errors == null: "the reverse search was refused: ${JsonOutput.toJson(found)}"
        found.data.findEntriesByTranslation as Map
    }

    private Map ask(String query) {
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH), JsonOutput.toJson([query: query])))
        result.andExpect(status().isOk())
        new JsonSlurper().parseText(result.andReturn().response.contentAsString) as Map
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

    private Map readIds(String json) {
        def response = new JsonSlurper().parseText(json) as Map
        return [entryId   : response.entryId as Long,
                meaningIds: asIds(response.meaningIds),
                senseIds  : asIds(response.senseIds)]
    }

    private static List<Long> asIds(List ids) {
        return (ids ?: []).collect { it as Long }
    }

    /** The write shape P4 established: meanings are positions, a position names or describes a
     *  sense (D8). Positions are the list's order, dense from 1. */
    private static String entryBody(String word, List<Map> meanings) {
        return entryBody(word, meanings, "NOUN", "NEUTER")
    }

    /** The same shape with a verb's part of speech — the picker pre-filter (§5) is about the
     *  entry's part of speech, so a spec of it needs entries of more than one. */
    private static String verbBody(String word, List<Map> meanings) {
        return entryBody(word, meanings, "VERB", "CONJUGATION_I")
    }

    private static String entryBody(String word, List<Map> meanings, String partOfSpeech,
                                   String partOfSpeechSubType) {
        return JsonOutput.toJson([
                word               : word,
                partOfSpeech       : partOfSpeech,
                partOfSpeechSubType: partOfSpeechSubType,
                meanings           : meanings.withIndex().collect { link, index ->
                    [position: index + 1] + link
                },
        ])
    }

    /** A sense described with the definition text and the translation rows the spec varies. */
    private static Map senseWith(Map definition, List<Map> translations) {
        return [sense: [definition: definition, translations: translations]]
    }

    /** A meaning that names a sense the dictionary already has. */
    private static Map named(Long senseId) {
        return [senseId: senseId]
    }

    /** A criteria map as a GraphQL input literal (the way WordFormsTest writes them). */
    private static String asGraphQlInput(Object value) {
        if (value instanceof Map) {
            return "{${value.collect { key, nested -> "$key: ${asGraphQlInput(nested)}" }.join(', ')}}"
        }
        return value instanceof String ? "\"$value\"" : value.toString()
    }
}
