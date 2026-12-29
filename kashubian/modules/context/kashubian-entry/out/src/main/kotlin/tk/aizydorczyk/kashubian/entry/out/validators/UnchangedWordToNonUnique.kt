package tk.aizydorczyk.kashubian.entry.out.validators
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.KashubianEntryRepository
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.WORD_CHANGED_TO_NON_UNIQUE
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass
@MustBeDocumented
@Constraint(validatedBy = [UnchangedWordValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class UnchangedWordToNonUnique(
    val message: String = WORD_CHANGED_TO_NON_UNIQUE,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])
@Component
@RequestScope
class UnchangedWordValidator : ConstraintValidator<UnchangedWordToNonUnique, String?> {
    @Autowired
    private lateinit var repository: KashubianEntryRepository
    @Autowired
    private lateinit var request: HttpServletRequest
    override fun isValid(word: String?, context: ConstraintValidatorContext?): Boolean {
        return word?.let(this::isChangedWordUnique) ?: true
    }
    @Suppress("UNCHECKED_CAST")
    private fun isChangedWordUnique(word: String): Boolean {
        val patchVariables =
            request.getAttribute(HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val entryId = patchVariables[ENTRY_ID]?.toLong() ?: 0
        return repository.notExistsEntriesByWordExcludeEntryId(entryId, word)
    }
}
