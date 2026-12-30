package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryQuestions
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.SENSE_NOT_EXISTS
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.annotation.AnnotationTarget.VALUE_PARAMETER
import kotlin.reflect.KClass

/**
 * The sense a payload addresses exists (D8). This is `MeaningExists` re-expressed against
 * senses: before P1 a hyperonym or synonym field addressed a *meaning* id, which silently *was*
 * a sense id; after P1 the payload addresses the sense itself, and the id no longer exists on
 * the other side of the pair.
 */
@MustBeDocumented
@Constraint(validatedBy = [SenseExistsValidator::class])
@Target(allowedTargets = [FIELD, VALUE_PARAMETER])
@Retention(RUNTIME)
annotation class SenseExists(
    val message: String = SENSE_NOT_EXISTS,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class SenseExistsValidator : ConstraintValidator<SenseExists, Long?> {

    @Autowired
    private lateinit var questions: KashubianEntryQuestions

    override fun isValid(senseId: Long?, context: ConstraintValidatorContext?): Boolean =
        senseId?.let(questions::existsSenseById) ?: true
}
