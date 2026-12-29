package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.web.context.annotation.RequestScope
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.FILE_NOT_EXISTS
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.VALUE_PARAMETER
import kotlin.reflect.KClass


@MustBeDocumented
@Constraint(validatedBy = [FileExistsIdValidator::class])
@Target(allowedTargets = [VALUE_PARAMETER])
@Retention(RUNTIME)
annotation class FileExists(
    val message: String = FILE_NOT_EXISTS,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class FileExistsIdValidator : ConstraintValidator<FileExists, Long?> {

    @Autowired
    private lateinit var repository: KashubianEntrySoundFileStore

    override fun isValid(entryId: Long?, context: ConstraintValidatorContext?): Boolean {
        return entryId?.let(repository::existsFileByEntryId) ?: true
    }

}
