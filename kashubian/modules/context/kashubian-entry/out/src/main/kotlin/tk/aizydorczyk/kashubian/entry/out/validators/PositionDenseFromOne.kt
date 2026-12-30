package tk.aizydorczyk.kashubian.entry.out.validators

import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.POSITIONS_NOT_DENSE_FROM_ONE
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * A payload states its meanings' positions dense from 1 (D8): `1, 2, …, n` exactly once. The
 * schema's unique index on `(entry_id, position)` already forbids a gap-less-but-duplicated or
 * doubled set, but it is silent on a payload that skips `1` or leaves a hole — and a reader's
 * “meaning 2” must be well-defined, so the sequence of positions is a contract, not a detail.
 */
@MustBeDocumented
@Constraint(validatedBy = [PositionDenseFromOneValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class PositionDenseFromOne(
    val message: String = POSITIONS_NOT_DENSE_FROM_ONE,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

class PositionDenseFromOneValidator : ConstraintValidator<PositionDenseFromOne, List<MeaningDto>> {

    override fun isValid(dtos: List<MeaningDto>, context: ConstraintValidatorContext?): Boolean {
        val positions = dtos.map { it.position }
        if (positions.any { it == null }) return false
        val sorted = positions.map { it!! }.sorted()
        return sorted == (1..dtos.size).toList()
    }
}
