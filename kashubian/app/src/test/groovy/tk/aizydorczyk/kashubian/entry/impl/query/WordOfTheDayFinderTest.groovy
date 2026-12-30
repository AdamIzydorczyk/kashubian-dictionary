package tk.aizydorczyk.kashubian.entry.impl.query

import java.time.Clock
import java.time.Instant
import java.time.ZoneId
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import spock.lang.Specification
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.persistence.out.entry.store.WordOfTheDayStore
import tk.aizydorczyk.kashubian.infrastructure.TransactionSupport


import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD

@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class WordOfTheDayFinderTest extends Specification {

    @Autowired
    private WordOfTheDayStore repository

    @Autowired
    private TransactionSupport transactionSupport

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    // Expected entries below are the deterministic result of find_word_of_the_day's
    // setseed(seed)+random() sequence on PostgreSQL 18 (the pinned postgres:18.6-alpine
    // test image). PG <= 17's older PRNG produced different picks (4 / 3 / 2).
    def "should find word of day for 2012-12-12"() {
        given:
        def wordOfTheDayFinder = new WordOfTheDayFinder(repository, () -> Clock.fixed(Instant.parse("2012-12-12T23:59:59.59Z"), ZoneId.of("UTC")))

        when:
        def wordOfTheDay = transactionSupport.executeInTransaction(() -> wordOfTheDayFinder.find())

        then:
        wordOfTheDay.entryId == 3
        wordOfTheDay.word == "test_word_3"
        and: "every fixture word stands alone, so the card names a lone sense of a lone article (F11)"
        wordOfTheDay.homographNumber == 1
        wordOfTheDay.homographTotal == 1
        and: "and it numbers the sense it quotes — the same number the entry page counts its senses " +
             "by, which is what `find_word_of_the_day` now answers the rows ordered by (P5 §4)"
        wordOfTheDay.senses*.position == [1]
        wordOfTheDay.senses[0].definition.polish == "def5"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should find word of day for 2012-12-13 before noon"() {
        given:
        def wordOfTheDayFinder = new WordOfTheDayFinder(repository, () -> Clock.fixed(Instant.parse("2012-12-13T00:00:00.00Z"), ZoneId.of("UTC")))

        when:
        def wordOfTheDay = transactionSupport.executeInTransaction(() -> wordOfTheDayFinder.find())

        then:
        wordOfTheDay.entryId == 5
        wordOfTheDay.word == "test_word_5"
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should find word of day for 2012-12-13 after noon"() {
        given:
        def wordOfTheDayFinder = new WordOfTheDayFinder(repository, () -> Clock.fixed(Instant.parse("2012-12-13T12:00:00.00Z"), ZoneId.of("UTC")))

        when:
        def wordOfTheDay = transactionSupport.executeInTransaction(() -> wordOfTheDayFinder.find())

        then:
        wordOfTheDay.entryId == 2
        wordOfTheDay.word == "test_word_2"
    }
}
