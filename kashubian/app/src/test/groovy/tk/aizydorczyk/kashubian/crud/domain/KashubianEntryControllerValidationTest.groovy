package tk.aizydorczyk.kashubian.crud.domain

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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.ENTRY_ID_PATH
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.ENTRY_NOT_EXISTS
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.HYPERONYM_SENSE_REPEATED_IN_MEANINGS
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.HYPERONYM_SENSE_SKIPS_UPDATED_ENTRY_CHAIN
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_ADVERB_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_NOUN_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_NUMERAL_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_VERB_VARIATION_JSON_FORMAT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.IN_UPDATED_ENTRY_BASES
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.IN_UPDATED_ENTRY_DERIVATIVES
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.HYPERONYM_SENSE_IS_IN_UPDATED_ENTRY_SENSES_HYPONIMS
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.IS_UPDATED_ENTRY
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.POSITIONS_NOT_DENSE_FROM_ONE
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.SAME_SENSE_LINKED_TWICE_TO_ENTRY
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.SENSE_ADDRESSED_BOTH_OR_NEITHER
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.SENSE_NOT_EXISTS
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.SENSE_OF_UPDATED_ENTRY
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.NOT_CONTAINS_AT_LEAST_ONE_MEANING
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.PART_OF_SPEECH_AND_SUBTYPE_INCONSISTENT
import static tk.aizydorczyk.kashubian.shared.ValidationMessages.INCORRECT_LEMMA_VARIATION_JSON_FORMAT

@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class KashubianEntryControllerValidationTest extends BaseTest {

    // the WORD_NOT_UNIQUE / WORD_CHANGED_TO_NON_UNIQUE specs are gone with their validators:
    // a repeated word is no longer a rejection, it is a numbered second article
    // (HOMOGRAPH_PLAN.md P2)

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and PART_OF_SPEECH_AND_SUBTYPE_INCONSISTENT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_inconsistent_types.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(PART_OF_SPEECH_AND_SUBTYPE_INCONSISTENT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_NOUN_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_noun_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_NOUN_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_VERB_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_verb_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_VERB_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_adjective_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_NUMERAL_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_numeral_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_NUMERAL_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_noun_pronoun_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_adjective_pronoun_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and INCORRECT_ADVERB_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_adverb_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_ADVERB_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    // D5 retired VARIATION_IS_NOT_NULL: an entry of a part of speech that does not inflect is read
    // as the lemma paradigm like every other part of speech is, and the class says what is refused -
    // here, a case table, which the word itself never has
    def "should return status 400 and INCORRECT_LEMMA_VARIATION_JSON_FORMAT message"() {
        given:
        def requestBody = asJsonString("json/post_entry_incorrect_lemma_variation.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.objectErrors[0].message').value(INCORRECT_LEMMA_VARIATION_JSON_FORMAT))
        result.andExpect(jsonPath('$.objectErrors[0].name').value("kashubianEntryDto"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and ENTRY_NOT_EXISTS message"() {
        given:
        def requestBody = asJsonString("json/post_entry_base_not_exists.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(ENTRY_NOT_EXISTS))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("base"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SENSE_NOT_EXISTS message"() {
        given:
        def requestBody = asJsonString("json/post_entry_hyperonym_not_exists.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SENSE_NOT_EXISTS))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0].sense.hyperonym"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SENSE_NOT_EXISTS message for a link naming no sense"() {
        given:
        def requestBody = asJsonString("json/post_entry_sense_of_link_not_exists.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SENSE_NOT_EXISTS))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0].senseId"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SENSE_ADDRESSED_BOTH_OR_NEITHER message for a link naming and describing"() {
        given:
        def requestBody = asJsonString("json/post_entry_sense_addressed_both_ways.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SENSE_ADDRESSED_BOTH_OR_NEITHER))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0]"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SENSE_ADDRESSED_BOTH_OR_NEITHER message for a link addressing nothing"() {
        given:
        def requestBody = asJsonString("json/post_entry_sense_addressed_neither.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SENSE_ADDRESSED_BOTH_OR_NEITHER))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0]"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and POSITIONS_NOT_DENSE_FROM_ONE message"() {
        given: "a payload whose meanings are numbered 1 and 3 — the order a reader counts has no holes"
        def requestBody = asJsonString("json/post_entry_positions_not_dense.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(POSITIONS_NOT_DENSE_FROM_ONE))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SAME_SENSE_LINKED_TWICE_TO_ENTRY message"() {
        given: "two positions of one entry naming the same sense"
        def requestBody = asJsonString("json/post_entry_same_sense_linked_twice.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SAME_SENSE_LINKED_TWICE_TO_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and NOT_CONTAINS_AT_LEAST_ONE_MEANING message"() {
        given:
        def requestBody = asJsonString("json/post_entry_no_meanigs.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(NOT_CONTAINS_AT_LEAST_ONE_MEANING))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and HYPERONYM_SENSE_REPEATED_IN_MEANINGS message"() {
        given:
        def requestBody = asJsonString("json/post_entry_hyperonyms_repeated.json")

        when:
        def result = mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(HYPERONYM_SENSE_REPEATED_IN_MEANINGS))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_2_entries.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and SENSE_OF_UPDATED_ENTRY message"() {
        given:
        def requestBody = asJsonString("json/put_entry_self_assign_meaning.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 2L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(SENSE_OF_UPDATED_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0].sense.antonyms[0].senseId"))
        result.andExpect(jsonPath('$.fieldErrors[1].message').value(SENSE_OF_UPDATED_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[1].name').value("meanings[0].sense.synonyms[0].senseId"))
        result.andExpect(jsonPath('$.fieldErrors[2].message').value(SENSE_OF_UPDATED_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[2].name').value("meanings[0].sense.hyperonym"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_entry.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and IS_UPDATED_ENTRY message"() {
        given:
        def requestBody = asJsonString("json/put_entry_self_assign.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 1L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(IS_UPDATED_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("base"))
        result.andExpect(jsonPath('$.fieldErrors[1].message').value(IS_UPDATED_ENTRY))
        result.andExpect(jsonPath('$.fieldErrors[1].name').value("others[0].entryId"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and IN_UPDATED_ENTRY_DERIVATIVES message"() {
        given:
        def requestBody = asJsonString("json/put_entry_assign_to_derivative.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 3L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(IN_UPDATED_ENTRY_DERIVATIVES))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("base"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and IN_UPDATED_ENTRY_BASES message"() {
        given:
        def requestBody = asJsonString("json/put_entry_assign_to_base.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 3L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(IN_UPDATED_ENTRY_BASES))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("base"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and HYPERONYM_SENSE_SKIPS_UPDATED_ENTRY_CHAIN message"() {
        given:
        def requestBody = asJsonString("json/put_meaning_assign_to_hyperonym.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 3L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(HYPERONYM_SENSE_SKIPS_UPDATED_ENTRY_CHAIN))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings"))
    }

    @SqlGroup([
            @Sql(scripts = "/sql/insert_5_entries_with_assigned_bases_and_derivatives.sql"),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "should return status 400 and HYPERONYM_SENSE_IS_IN_UPDATED_ENTRY_SENSES_HYPONIMS message"() {
        given:
        def requestBody = asJsonString("json/put_meaning_assign_to_hyponym.json")

        when:
        def result = mockMvc.perform(prepareRequest(put(KASHUBIAN_ENTRY_PATH + ENTRY_ID_PATH, 3L), requestBody))

        then:
        result.andExpect(status().isBadRequest())
        and:
        result.andExpect(jsonPath('$.fieldErrors[0].message').value(HYPERONYM_SENSE_IS_IN_UPDATED_ENTRY_SENSES_HYPONIMS))
        result.andExpect(jsonPath('$.fieldErrors[0].name').value("meanings[0].sense.hyperonym"))
    }
}