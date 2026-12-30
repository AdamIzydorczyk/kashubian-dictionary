package tk.aizydorczyk.kashubian.entry.out.validators

import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.SENSE_ADDRESSED_BOTH_OR_NEITHER
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.CLASS
import kotlin.reflect.KClass

/**
 * A meaning link addresses its sense exactly one way (D8): `senseId` or an inline `sense`, never
 * both and never neither. A payload with both would say “link that sense” and “write this
 * content” at once, and the two diverge the moment the linked sense is not empty; a payload with
 * neither has no meaning to make.
 */
@MustBeDocumented
@Constraint(validatedBy = [SenseAddressedExactlyOneWayValidator::class])
@Target(allowedTargets = [CLASS])
@Retention(RUNTIME)
annotation class SenseAddressedExactlyOneWay(
    val message: String = SENSE_ADDRESSED_BOTH_OR_NEITHER,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

class SenseAddressedExactlyOneWayValidator :
    ConstraintValidator<SenseAddressedExactlyOneWay, MeaningDto> {

    override fun isValid(meaning: MeaningDto, context: ConstraintValidatorContext?): Boolean =
        (meaning.senseId != null) xor (meaning.sense != null)
}
