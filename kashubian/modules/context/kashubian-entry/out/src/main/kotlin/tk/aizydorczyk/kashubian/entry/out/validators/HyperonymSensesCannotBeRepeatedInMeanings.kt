package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.HYPERONYM_SENSE_REPEATED_IN_MEANINGS
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * The hypernym senses of one entry's meanings are distinct (D8, `HyperonimIdsCannotRepeatedIn-
 * Meanings` re-expressed against senses): an entry classifying the same class twice states one
 * hierarchy edge twice. The ids are now the senses' own — before P1 they were meaning ids that
 * happened to pair them, and this validator read those.
 */
@MustBeDocumented
@Constraint(validatedBy = [HyperonymSensesCannotBeRepeatedInMeaningsValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class HyperonymSensesCannotBeRepeatedInMeanings(
    val message: String = HYPERONYM_SENSE_REPEATED_IN_MEANINGS,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class HyperonymSensesCannotBeRepeatedInMeaningsValidator :
    ConstraintValidator<HyperonymSensesCannotBeRepeatedInMeanings, List<MeaningDto>> {

    override fun isValid(dtos: List<MeaningDto>, context: ConstraintValidatorContext?): Boolean {
        val hyperonymSenses = dtos.mapNotNull { it.sense?.hyperonym }
        return hyperonymSenses.distinct().size == hyperonymSenses.size
    }
}
