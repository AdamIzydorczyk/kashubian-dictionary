package tk.aizydorczyk.kashubian.eventlog

import groovy.json.JsonSlurper
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.DefaultApplicationArguments
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.mock.web.MockMultipartFile
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.entry.impl.command.SeedKashubianEntries
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore

import static tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEventKt.EVENT_CONTRACT_VERSION

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.GRAPH_QL_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

/**
 * The event log is the recovery path, so replaying it has to reproduce the data it recorded -
 * ids included, because cross-entry references are ids (P3 of EVENT_LOG_PLAN.md). These specs
 * record a scenario through the REST contract, wipe the entries and the sequences they came
 * from, and let the startup recreation run from the log alone.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class EventLogReplayTest extends BaseTest {

    private static final byte[] SOUND_BYTES_A = "the first generated tone".bytes
    private static final byte[] SOUND_BYTES_B = "the second generated tone".bytes

    @Autowired
    private SeedKashubianEntries seeder

    @Autowired
    private KashubianEntryEventStore eventStore

    @Autowired
    private KashubianEntryStore entryStore

    @Autowired
    private JdbcTemplate jdbc

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "replaying the log recreates the recorded data exactly, ids and all"() {
        given: "a scenario recorded through the REST contract, and the state it left"
        def entryIdWithSound = recordScenario()
        def stateBeforeRecovery = wholeState()
        def eventsBeforeRecovery = eventStore.countEvents()

        when: "the entries are gone and so are the sequences they were written with"
        wipeEntriesAndSequences()
        entryStore.countAllEntries() == 0L

        and: "the startup recreation runs from the log alone"
        seeder.run(new DefaultApplicationArguments(new String[0]))

        then: "the read models answer exactly as they did before the loss"
        def stateAfterRecovery = wholeState()
        stateAfterRecovery == stateBeforeRecovery
        and: "the sound file is byte for byte what was uploaded"
        mockMvc.perform(get("$KASHUBIAN_ENTRY_PATH/$entryIdWithSound/file"))
                .andExpect(status().isOk())
                .andExpect(content().contentType("audio/mpeg"))
                .andExpect(content().bytes(SOUND_BYTES_A))
        and: "replaying the log did not record the operations a second time"
        eventStore.countEvents() == eventsBeforeRecovery
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "after a recovery the next write continues past the ids the log restored"() {
        given: "a recorded scenario, recovered from its log"
        recordScenario()
        wipeEntriesAndSequences()
        seeder.run(new DefaultApplicationArguments(new String[0]))

        when: "an editor creates another entry"
        def created = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH),
                entryBody("written-after-the-recovery")))
                .andExpect(status().isCreated())

        then: "its ids follow the restored data instead of colliding with it"
        def restored = new JsonSlurper().parseText(created.andReturn().response.contentAsString)
        restored.entryId > 2
        and: "and the recovered entries are still there"
        entryStore.countAllEntries() == 3L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an event of a type this build does not know stops the recovery instead of being skipped"() {
        given: "a real write, and a log that goes on to name an operation this build has never heard of"
        createEntry(entryFixtureBody())
        // the version of the fixtures below is named, not typed: they are logs this build would
        // write itself, so they cannot state by hand the number that build writes (D2 of EVENT_LOG_PLAN.md)
        jdbc.execute("""
            insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
            values (nextval('event_id_sequence'), 'RENAME_ENTRY',
                    '{"entryId": 1, "newWord": "whatever"}',
                    'tester', timestamp '2026-01-01 00:00:00', ${EVENT_CONTRACT_VERSION})
        """)

        when: "the entries are gone and the startup recreation runs"
        wipeEntriesAndSequences()
        def failure = null
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "it says what it could not replay"
        failure != null
        failure.message.contains("RENAME_ENTRY")
        failure.message.contains("no operation this build knows")
        and: "and it leaves nothing half-recreated behind"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a recovery that fails partway leaves no half-recreated data and fails loudly"() {
        given: "a log that cannot be applied: it updates an entry that was never created"
        createEntry(entryFixtureBody())
        jdbc.execute("""
            insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
            values (nextval('event_id_sequence'), 'UPDATE_ENTRY',
                    '{"entryId": 999, "senseIds": [12], "entryDto": {"word": "an-entry-of-nothing",
                       "priority": false, "partOfSpeech": "NOUN", "partOfSpeechSubType": "NEUTER",
                       "meanings": [{"position": 1, "sense": {
                           "translations": [{"language": "pl", "text": "nic"}],
                           "definition": {"polish": "nic"}}}]}}',
                    'tester', timestamp '2026-01-01 00:00:00', ${EVENT_CONTRACT_VERSION})
        """)

        when:
        wipeEntriesAndSequences()
        def failure = null
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "the failure reaches the startup, which is what makes it loud"
        failure != null
        and: "and the first operation of the replay was rolled back with it, not left behind"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a row whose payload still embeds an audit replays with the columns as its audit"() {
        given: "a create whose payload still embeds an audit, while the row's columns carry another"
        jdbc.execute("""
            insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
            values (nextval('event_id_sequence'), 'CREATE_ENTRY',
                    '{"entryDto": {"word": "a-row-from-p2", "priority": false,
                       "partOfSpeech": "NOUN", "partOfSpeechSubType": "NEUTER",
                       "meanings": [{"position": 1, "sense": {
                           "translations": [{"language": "pl", "text": "słowo"}],
                           "definition": {"polish": "słowo"}}}]},
                       "entryId": 7, "meaningIds": [7], "senseIds": [7], "homographNumber": 1,
                       "auditingInformation": {"userName": "inside-the-payload",
                                              "executionTime": "2025-01-01T00:00:00"}}',
                    'in-the-columns', timestamp '2026-01-01 00:00:00', ${EVENT_CONTRACT_VERSION})
        """)

        when: "the startup recreation runs"
        seeder.run(new DefaultApplicationArguments(new String[0]))

        then: "the entry is restored..."
        entryStore.countAllEntries() == 1L
        and: "...and it is the audit of the row's columns that the restored data carries, not the one the payload embedded"
        jdbc.queryForObject("select created_by from kashubian_entry where id = 7", String)
                == "in-the-columns"
    }

    /**
     * Two entries that reference each other's meanings, an update, a sound file kept, a sound
     * file removed, and an entry that was created and deleted again: the kinds of operations a
     * recovery has to reproduce, through the ordinary REST contract.
     */
    private Long recordScenario() {
        def first = createEntry(entryBody("the-first-entry"))
        def second = createEntry(asJsonString("json/post_entry_all_fields_two_meanings_related_to_existed_entry.json"))

        uploadSoundFile(first.entryId, "first-tone.mp3", SOUND_BYTES_A)
        uploadSoundFile(second.entryId, "second-tone.mp3", SOUND_BYTES_B)
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/$second.entryId/file")
                .header("Authorization", authToken))
                .andExpect(status().isNoContent())

        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/${first.entryId}"),
                entryBody("the-first-entry")
                        .replace('"polish": "test"', '"polish": "test, updated"')))
                .andExpect(status().isOk())

        // the row-level operations (D8.1) recorded against the sense itself: recovery has to
        // reproduce the word that remains and the trace of the one the log says was undone
        def senseOfFirst = first.senseIds[0]
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/sense/$senseOfFirst/translation"),
                '{"language":"en","text":"the-recorded-word"}'))
                .andExpect(status().isOk())
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/sense/$senseOfFirst/translation"),
                '{"language":"en","text":"the-undone-word"}'))
                .andExpect(status().isOk())
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/sense/$senseOfFirst/translation" +
                "?language=en&text=the-undone-word").header("Authorization", authToken))
                .andExpect(status().isNoContent())

        def removed = createEntry(entryBody("an-entry-deleted-again"))
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/${removed.entryId}")
                .header("Authorization", authToken))
                .andExpect(status().isNoContent())

        return first.entryId
    }

    /** Everything the read model knows, as data: compared before and after the recovery. */
    private Map wholeState() {
        def result = mockMvc.perform(prepareRequest(post(GRAPH_QL_PATH),
                asJsonQueryString("graphQL/find_all_entries_all_fields.graphql")))
        result.andExpect(status().isOk())
        def body = result.andReturn().response.contentAsString
        def parsed = new JsonSlurper().parseText(body)
        def entries = parsed.data.findAllKashubianEntries
        assert entries.select: "the read model found nothing: $body"
        return [total: entries.total, entries: entries.select]
    }

    /** The entries and the sequences they were written with; the event log stays. */
    private void wipeEntriesAndSequences() {
        // a sense is not below an entry any more (`V1_0_18__sense.sql`): the cascade from
        // `kashubian_entry` takes the links, not the senses their links point at
        jdbc.execute("TRUNCATE sense CASCADE")
        jdbc.execute("TRUNCATE kashubian_entry CASCADE")
        // `localized_text` is not reached by that cascade: its rows name their owner instead of
        // referencing it, and TRUNCATE does not fire the triggers that clean them up
        jdbc.execute("TRUNCATE localized_text")
        jdbc.execute("""
            select setval(c.oid, 1, false)
              from pg_class c join pg_namespace n on n.oid = c.relnamespace
             where c.relkind = 'S' and n.nspname = 'public'
               and c.relname <> 'event_id_sequence'
        """)
    }

    private Map createEntry(String body) {
        def created = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), body))
        created.andExpect(status().isCreated())
        def ids = new JsonSlurper().parseText(created.andReturn().response.contentAsString)
        return [entryId: ids.entryId as Long, meaningIds: ids.meaningIds.collect { it as Long },
                senseIds: ids.senseIds.collect { it as Long }]
    }

    private void uploadSoundFile(Long entryId, String fileName, byte[] bytes) {
        mockMvc.perform(multipart("$KASHUBIAN_ENTRY_PATH/$entryId/file")
                .file(new MockMultipartFile("soundFile", fileName, "audio/mpeg", bytes))
                .header("Authorization", authToken))
                .andExpect(status().isCreated())
    }

    /** A whole aggregate as the REST contract takes it, under a word of the spec's choosing. */
    private String entryFixtureBody() {
        return entryBody("the-entry-under-test")
    }

    private String entryBody(String word) {
        return asJsonString("json/post_entry_single_all_fields.json")
                .replace('ąčéëłńó ?ôœǫřšž!', word)
    }
}
