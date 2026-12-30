package tk.aizydorczyk.kashubian.eventlog

import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.DefaultApplicationArguments
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.ApplicationEventPublisher
import org.springframework.mock.web.MockMultipartFile
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryCreator
import tk.aizydorczyk.kashubian.entry.impl.command.SeedKashubianEntries
import tk.aizydorczyk.kashubian.entry.impl.mapping.KashubianEntryMapper
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.events.CreateEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.DeleteEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.KashubianEntryApplicationEvent
import tk.aizydorczyk.kashubian.infrastructure.TransactionSupport
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryEventStore
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import tools.jackson.databind.ObjectMapper

import java.time.LocalDateTime

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

/**
 * The event log is the only recovery path, so recording an operation is part of performing
 * it. These specs pin what that means (P1 of EVENT_LOG_PLAN.md): the event row is a fact as
 * soon as the write it records has returned, a rolled back write leaves no event, and an
 * event that cannot be recorded rolls the write back.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class EventLogRecordingTest extends BaseTest {

    private static final byte[] SOUND_BYTES = "generated tone, not a real pronunciation".bytes

    @Autowired
    private KashubianEntryEventStore eventStore

    @Autowired
    private KashubianEntryStore entryStore

    @Autowired
    private KashubianEntryCreator entryCreator

    @Autowired
    private KashubianEntryMapper entryMapper

    @Autowired
    private TransactionSupport transactionSupport

    @Autowired
    private ApplicationEventPublisher eventPublisher

    @Autowired
    private ObjectMapper objectMapper

    @Autowired
    private SeedKashubianEntries seeder

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the event of every kind of write is a fact as soon as that write has returned"() {
        given:
        def entryId = null

        when: "an entry is created through the REST contract"
        entryId = createdEntryId()
        then: "no waiting for an asynchronous append: it committed with the write"
        eventTypes() == ["CREATE_ENTRY"]

        when: "the entry is updated"
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/$entryId"),
                asJsonString("json/post_entry_single_all_fields.json")))
                .andExpect(status().isOk())
        then:
        eventTypes() == ["CREATE_ENTRY", "UPDATE_ENTRY"]

        when: "a sound file is uploaded"
        mockMvc.perform(multipart("$KASHUBIAN_ENTRY_PATH/$entryId/file")
                .file(new MockMultipartFile("soundFile", "generated-tone.mp3", "audio/mpeg", SOUND_BYTES))
                .header("Authorization", authToken))
                .andExpect(status().isCreated())
        then:
        eventTypes() == ["CREATE_ENTRY", "UPDATE_ENTRY", "UPLOAD_SOUND_FILE"]

        when: "the sound file is removed"
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/$entryId/file")
                .header("Authorization", authToken))
                .andExpect(status().isNoContent())
        then:
        eventTypes() == ["CREATE_ENTRY", "UPDATE_ENTRY", "UPLOAD_SOUND_FILE", "DELETE_SOUND_FILE"]

        when: "the entry is deleted"
        mockMvc.perform(delete("$KASHUBIAN_ENTRY_PATH/$entryId")
                .header("Authorization", authToken))
                .andExpect(status().isNoContent())
        then: "the log reads back in the order the writes committed, which is what a replay needs"
        eventTypes() == ["CREATE_ENTRY", "UPDATE_ENTRY", "UPLOAD_SOUND_FILE", "DELETE_SOUND_FILE",
                         "DELETE_ENTRY"]
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the recorded event carries the audit of the request that made the write"() {
        when:
        createdEntryId()

        then:
        def event = eventStore.findAllEvents().first()
        event.eventType == "CREATE_ENTRY"
        and: "the audit columns come from the request; they are never left null"
        event.invokedBy == "admin"
        event.invokedAt >= LocalDateTime.now().minusMinutes(1)
        and: "the payload is the operation the contract was given"
        event.payload.get("entryDto").get("word").asText() == "ąčéëłńó ?ôœǫřšž!"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a rolled back write records nothing: the append is part of the write transaction"() {
        given: "a write that records its event and then fails inside the same transaction"
        def entry = entryFixture()
        def audit = new AuditingInformation("tester", LocalDateTime.now())
        def failure = null

        when:
        try {
            transactionSupport.executeInTransaction {
                def written = entryCreator.create(entryMapper.toDraft(entry), audit)
                eventPublisher.publishEvent(new CreateEntryEvent(entry, written.entryId,
                        written.meaningIds, written.senseIds, written.homographNumber, audit))
                throw new IllegalStateException("the write fails after its event was recorded")
            }
        } catch (Exception expected) {
            failure = expected
        }

        then:
        failure != null
        and: "neither the aggregate nor its event survives the rollback"
        entryStore.countAllEntries() == 0L
        eventStore.countEvents() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an event that cannot be recorded rolls the write it records back"() {
        given: "a probe event the event table cannot hold, and a write that would be recorded with it"
        def entry = entryFixture()
        def audit = new AuditingInformation("tester", LocalDateTime.now())
        def failure = null

        when:
        try {
            transactionSupport.executeInTransaction {
                eventPublisher.publishEvent(new UnrecordableEvent(audit))
                entryCreator.create(entryMapper.toDraft(entry), audit)
            }
        } catch (Exception expected) {
            failure = expected
        }

        then: "the append really did fail"
        failure != null
        and: "and the write did not survive it"
        entryStore.countAllEntries() == 0L
        eventStore.countEvents() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a create is recorded with the ids its write produced, under the current contract version"() {
        when: "an entry with two meanings is created"
        def created = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH),
                asJsonString("json/post_entry_single_all_fields.json")))
        created.andExpect(status().isCreated())
        def response = new groovy.json.JsonSlurper()
                .parseText(created.andReturn().response.getContentAsString())

        then: "the event carries exactly what the response answered - recovery reads the log, not the response"
        def event = eventStore.findAllEvents().first()
        event.eventType == "CREATE_ENTRY"
        event.eventVersion == 6
        event.payload.get("entryId").asLong() == (response.entryId as long)
        event.payload.get("meaningIds").collect { it.asLong() } == response.meaningIds.collect { it as long }
        and: "and the senses those links point at, which a replay has to hand back (D8)"
        event.payload.get("senseIds").collect { it.asLong() } == response.senseIds.collect { it as long }
        and: "and the sense number the store assigned, which no client could have typed (D4/D5)"
        event.payload.get("homographNumber").asInt() == 1
        and: "and the payload still carries the operation itself"
        event.payload.get("entryDto").get("meanings").size() == 2
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_legacy_v1_event.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a row recorded before the version column existed reads back as version 1"() {
        when: "the store reads a log written by the previous contract"
        def events = eventStore.findAllEvents()

        then: "the migration's default marks it, and its payload is still handed over as it is"
        events.size() == 1
        events.first().eventType == "CREATE_ENTRY"
        events.first().eventVersion == 1
        events.first().invokedBy == "seeded"
        events.first().payload.get("entryDto").get("word").asText() == "legacy-word"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_legacy_v1_event.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "data recreation refuses a legacy log by name instead of half-replaying it"() {
        given: "a log of the previous contract and no entries"
        def failure = null

        when: "the startup recreation runs"
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "it says what is wrong and what to do about it"
        failure != null
        failure.message.contains("legacy event log")
        failure.message.contains("contract version 1")
        failure.message.contains("recreate the data from the seed")
        and: "nothing was replayed into the database"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_legacy_v2_event.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "data recreation refuses the log whose texts were one untyped string"() {
        given: "a version 2 log: its notes and definitions name no language, so they cannot be read here"
        def failure = null

        when: "the startup recreation runs"
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "the version that stopped it is named, not guessed at"
        failure != null
        failure.message.contains("legacy event log")
        failure.message.contains("contract version 2")
        and: "and the log's data stayed out of the database"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_legacy_v3_event.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "data recreation refuses the log recorded before the sense number existed"() {
        given: "a version 3 log: its creates name no sense number, and re-deriving one would be guessing (D5)"
        def failure = null

        when: "the startup recreation runs"
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "the v3 row is refused with the existing message, not replayed under an invented number"
        failure != null
        failure.message.contains("legacy event log")
        failure.message.contains("contract version 3")
        and: "and the log's data stayed out of the database"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_legacy_v4_event.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "data recreation refuses the log recorded before a meaning was a link to a sense"() {
        given: "a version 4 log: its meanings are senses and links at once (D8), and no row of it names a sense"
        def failure = null

        when: "the startup recreation runs"
        try {
            seeder.run(new DefaultApplicationArguments(new String[0]))
        } catch (Exception expected) {
            failure = expected
        }

        then: "it is refused by version, not half-mapped: D9 says no version 4 payload is read here"
        failure != null
        failure.message.contains("legacy event log")
        failure.message.contains("contract version 4")
        and: "and the log's data stayed out of the database"
        entryStore.countAllEntries() == 0L
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the audit is never written into the payload: one row, one audit, in its own columns"() {
        when: "a create, an update and a sound-file upload are recorded"
        def entryId = createdEntryId()
        mockMvc.perform(prepareRequest(put("$KASHUBIAN_ENTRY_PATH/$entryId"),
                asJsonString("json/post_entry_single_all_fields.json")))
                .andExpect(status().isOk())
        mockMvc.perform(multipart("$KASHUBIAN_ENTRY_PATH/$entryId/file")
                .file(new MockMultipartFile("soundFile", "generated-tone.mp3", "audio/mpeg", SOUND_BYTES))
                .header("Authorization", authToken))
                .andExpect(status().isCreated())

        then: "no payload carries an audit of its own (R9)..."
        eventStore.findAllEvents().each { event ->
            event.payload.get("auditingInformation") == null
        }
        and: "...and the audit of every operation is still in the row that recorded it"
        eventStore.findAllEvents().each { event ->
            event.invokedBy == "admin"
            event.invokedAt >= LocalDateTime.now().minusMinutes(1)
        }
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "an operation outside a transaction records nothing: the contract `fallbackExecution = false` states"() {
        given: "the event of a write, published while no transaction is running"
        def audit = new AuditingInformation("tester", LocalDateTime.now())

        when:
        eventPublisher.publishEvent(new DeleteEntryEvent(1L, audit))

        then: "the append joins no transaction, so nothing is recorded (R11); every write path must run in one, and the REST adapter of P1 is built that way"
        eventStore.countEvents() == 0L
    }

    private List<String> eventTypes() {
        return eventStore.findAllEvents().collect { it.eventType }
    }

    private Long createdEntryId() {
        def createResult = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH),
                asJsonString("json/post_entry_single_all_fields.json")))
        createResult.andExpect(status().isCreated())
        createResult.andExpect(jsonPath('$.entryId').value(1))
        return new groovy.json.JsonSlurper()
                .parseText(createResult.andReturn().response.getContentAsString()).entryId as Long
    }

    /** A whole aggregate as the REST contract takes it: the specs write through the mapper and
     *  the create command, never through a hand-built draft. */
    private KashubianEntryDto entryFixture() {
        return objectMapper.readValue(asJsonString("json/post_entry_single_all_fields.json"),
                KashubianEntryDto.class)
    }

    /** A probe: an event the event table cannot hold, to see what a failed append does. */
    static class UnrecordableEvent implements KashubianEntryApplicationEvent {
        private final AuditingInformation audit

        UnrecordableEvent(AuditingInformation audit) {
            this.audit = audit
        }

        @Override
        AuditingInformation getAuditingInformation() {
            return audit
        }

        @Override
        String eventType() {
            return "AN_EVENT_TYPE_FAR_LONGER_THAN_THE_EVENT_TYPE_COLUMN_ALLOWS_" + "x" * 100
        }
    }
}
