package tk.aizydorczyk.kashubian.entry.out.validators
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryHierarchyStore
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IN_UPDATED_ENTRY_MEANINGS_HYPONIMS
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass
@MustBeDocumented
@Constraint(validatedBy = [NotInUpdatedEntryMeaningsHyponimsValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class NotInUpdatedEntryMeaningsHyponims(
    val message: String = IN_UPDATED_ENTRY_MEANINGS_HYPONIMS,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])
@Component
@RequestScope
class NotInUpdatedEntryMeaningsHyponimsValidator : ConstraintValidator<NotInUpdatedEntryMeaningsHyponims, Long?> {
    @Autowired
    private lateinit var request: HttpServletRequest
    @Autowired
    private lateinit var kashubianEntryRepository: KashubianEntryHierarchyStore
    @Transactional(readOnly = true)
    override fun isValid(entryId: Long?, context: ConstraintValidatorContext?): Boolean {
        return entryId?.let(this::isNotInUpdatedEntryMeaningsHyponims) ?: true
    }
    @Suppress("UNCHECKED_CAST")
    private fun isNotInUpdatedEntryMeaningsHyponims(newHyperonimId: Long): Boolean {
        val patchVariables =
            request.getAttribute(URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val updatedEntryId = patchVariables[ENTRY_ID]?.toLong() ?: 0
        val hyponimIds = kashubianEntryRepository.findMeaningIdsByEntryId(updatedEntryId)
            .map { kashubianEntryRepository.findHyponyms(it) }
            .flatten().map { it.meaningId }
        return newHyperonimId !in hyponimIds
    }
}
