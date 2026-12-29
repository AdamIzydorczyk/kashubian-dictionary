package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import tk.aizydorczyk.kashubian.entry.out.command.LocalizedTextDto
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.NO_TEXT_IN_ANY_LANGUAGE
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * A localized text that must exist in *some* language — the definition of a meaning is such a
 * text. It replaces the `definition text not null` of `V1_0_0__initdb.sql`: a column cannot be
 * not-null once its content moved into rows per language, so the requirement that a meaning means
 * something lives here, in the write contract, next to the `@NotNull` that still says the field
 * itself was sent. (The schema asks the same question at commit time, as
 * `validate_meaning_definition_exists`.)
 */
@MustBeDocumented
@Constraint(validatedBy = [AnyLanguageFilledValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class AnyLanguageFilled(
    val message: String = NO_TEXT_IN_ANY_LANGUAGE,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class AnyLanguageFilledValidator : ConstraintValidator<AnyLanguageFilled, LocalizedTextDto?> {

    override fun isValid(text: LocalizedTextDto?, context: ConstraintValidatorContext?): Boolean =
            text?.hasAnyLanguageFilled() ?: true
}
