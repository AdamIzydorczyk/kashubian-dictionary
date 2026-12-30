package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryQuestions
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.SENSE_OF_UPDATED_ENTRY
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * A sense this entry links is no target of its own edges (D8, re-expressing
 * `NotMeaningOfUpdatedEntry` against senses): a hypernym of a sense of the updated entry, or a
 * synonym/antonym edge between the entry and a sense of its own, would make the entry its own
 * hierarchy or its own synonym. Deeper cycles cross entries and were never guarded; this rule
 * guards exactly the case the payload itself can see.
 */
@MustBeDocumented
@Constraint(validatedBy = [NotSenseOfUpdatedEntryValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class NotSenseOfUpdatedEntry(
    val message: String = SENSE_OF_UPDATED_ENTRY,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class NotSenseOfUpdatedEntryValidator : ConstraintValidator<NotSenseOfUpdatedEntry, Long?> {

    @Autowired
    private lateinit var questions: KashubianEntryQuestions

    @Autowired
    private lateinit var request: HttpServletRequest

    override fun isValid(senseId: Long?, context: ConstraintValidatorContext?): Boolean =
        senseId?.let(this::isNotLinkedToUpdatedEntry) ?: true

    @Suppress("UNCHECKED_CAST")
    private fun isNotLinkedToUpdatedEntry(senseId: Long): Boolean {
        val pathVariables =
            request.getAttribute(URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val entryId = pathVariables[ENTRY_ID]?.toLong() ?: return true
        return !questions.isSenseLinkedToEntry(entryId, senseId)
    }
}
