package tk.aizydorczyk.kashubian.entry.out.validators

import tools.jackson.databind.DatabindException
import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.values.AdjectivePronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdjectiveVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdverbVariation
import tk.aizydorczyk.kashubian.entry.out.values.LemmaVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounPronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NumeralVariation
import tk.aizydorczyk.kashubian.entry.out.values.VerbVariation
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADJECTIVE_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADVERB
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADVERB_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_I
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_II
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_III
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_IV
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUNCTION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.FEMININE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_NUMERAL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INTERJECTION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NEUTER
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NON_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NOUN_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NUMERAL_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PARTICLE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PLURAL_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PREPOSITION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_NUMERAL
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_ADVERB_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_LEMMA_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_NOUN_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_NUMERAL_VARIATION_JSON_FORMAT
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.INCORRECT_VERB_VARIATION_JSON_FORMAT

import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.CLASS
import kotlin.reflect.KClass


@MustBeDocumented
@Constraint(validatedBy = [CorrectVariationJsonFormatByPartOfSpeechSubTypeValidator::class])
@Target(allowedTargets = [CLASS])
@Retention(RUNTIME)
annotation class CorrectVariationJsonFormatByPartOfSpeechSubType(
    val message: String = "INCORRECT_JSON_FORMAT",
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class CorrectVariationJsonFormatByPartOfSpeechSubTypeValidator :
    ConstraintValidator<CorrectVariationJsonFormatByPartOfSpeechSubType, KashubianEntryDto> {

    @Autowired
    private lateinit var objectMapper: ObjectMapper

    override fun isValid(dto: KashubianEntryDto, context: ConstraintValidatorContext): Boolean {
        context.disableDefaultConstraintViolation()
        return dto.partOfSpeechSubType?.let {
            return when (it) {
                MASCULINE,
                FEMININE,
                NEUTER,
                PLURAL_MASCULINE,
                NON_MASCULINE -> isVariationValid(
                        context,
                        dto.variation,
                        NounVariation::class.java,
                        INCORRECT_NOUN_VARIATION_JSON_FORMAT)

                CONJUGATION_I,
                CONJUGATION_II,
                CONJUGATION_III,
                CONJUGATION_IV -> isVariationValid(
                        context,
                        dto.variation,
                        VerbVariation::class.java,
                        INCORRECT_VERB_VARIATION_JSON_FORMAT)

                INFLECTIV_ADJECTIVE,
                UNINFLECTIV_ADJECTIVE -> isVariationValid(
                        context,
                        dto.variation,
                        AdjectiveVariation::class.java,
                        INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT)

                INFLECTIV_NUMERAL,
                UNINFLECTIV_NUMERAL -> isVariationValid(
                        context,
                        dto.variation,
                        NumeralVariation::class.java,
                        INCORRECT_NUMERAL_VARIATION_JSON_FORMAT)

                NOUN_PRONOUN -> isVariationValid(
                        context,
                        dto.variation,
                        NounPronounVariation::class.java,
                        INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT)

                ADJECTIVE_PRONOUN -> isVariationValid(
                        context,
                        dto.variation,
                        AdjectivePronounVariation::class.java,
                        INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT)

                ADVERB -> isVariationValid(
                        context,
                        dto.variation,
                        AdverbVariation::class.java,
                        INCORRECT_ADVERB_VARIATION_JSON_FORMAT)

                // D5 split what this branch used to say in one word. Such an entry has no inflection,
                // and that is not the same as its word having no forms: the lemma paradigm is the word
                // itself, and an entry of any part of speech may be spelled more than one way. So this
                // is read as a class like every other part of speech is, and the class is what says a
                // case table does not belong here.
                NUMERAL_PRONOUN,
                ADVERB_PRONOUN,
                PREPOSITION,
                CONJUNCTION,
                INTERJECTION,
                PARTICLE -> isVariationValid(
                        context,
                        dto.variation,
                        LemmaVariation::class.java,
                        INCORRECT_LEMMA_VARIATION_JSON_FORMAT)
            }
        } ?: true
    }


    private fun <T> isVariationValid(context: ConstraintValidatorContext,
        variation: ObjectNode?,
        jsonModelType: Class<T>,
        message: String): Boolean = variation?.let { value ->
        value.let {
            try {
                objectMapper.treeToValue(it, jsonModelType)
                true
            } catch (ex: DatabindException) {
                context.buildConstraintViolationWithTemplate(message)
                    .addConstraintViolation()
                false
            }
        }
    } ?: true

}
