package tk.aizydorczyk.kashubian.entry.out.validators

import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.SAME_SENSE_LINKED_TWICE_TO_ENTRY
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * One entry links one sense at most once (D8): the same sense at two positions would make the
 * entry say the same thing twice, which is exactly the duplicate P2 just spent a migration
 * removing. The schema agrees — `meaning_entry_id_sense_id_unique_index` — and a payload asking
 * for it is refused here, where the message can still name the positions.
 */
@MustBeDocumented
@Constraint(validatedBy = [SameSenseNotLinkedTwiceToEntryValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class SameSenseNotLinkedTwiceToEntry(
    val message: String = SAME_SENSE_LINKED_TWICE_TO_ENTRY,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

class SameSenseNotLinkedTwiceToEntryValidator :
    ConstraintValidator<SameSenseNotLinkedTwiceToEntry, List<MeaningDto>> {

    override fun isValid(dtos: List<MeaningDto>, context: ConstraintValidatorContext?): Boolean =
        dtos.mapNotNull { it.senseId }.distinct().size == dtos.count { it.senseId != null }
}
