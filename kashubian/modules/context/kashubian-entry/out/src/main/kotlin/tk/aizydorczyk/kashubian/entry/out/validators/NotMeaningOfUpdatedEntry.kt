package tk.aizydorczyk.kashubian.entry.out.validators
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.KashubianEntryRepository
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.MEANING_OF_UPDATED_ENTRY
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass
@MustBeDocumented
@Constraint(validatedBy = [NotMeaningOfUpdatedEntryValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class NotMeaningOfUpdatedEntry(
    val message: String = MEANING_OF_UPDATED_ENTRY,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])
@Component
@RequestScope
class NotMeaningOfUpdatedEntryValidator : ConstraintValidator<NotMeaningOfUpdatedEntry, Long?> {
    @Autowired
    private lateinit var repository: KashubianEntryRepository
    @Autowired
    private lateinit var request: HttpServletRequest
    override fun isValid(meaningId: Long?, context: ConstraintValidatorContext?): Boolean {
        return meaningId?.let(this::isMeaningOfUpdatedEntry) ?: true
    }
    @Suppress("UNCHECKED_CAST")
    private fun isMeaningOfUpdatedEntry(meaningId: Long): Boolean {
        val patchVariables =
            request.getAttribute(URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val entryId = patchVariables[ENTRY_ID]?.toLong() ?: 0
        return repository.notExistsMeaningByEntryIdAndMeaningId(entryId, meaningId)
    }
}
