package tk.aizydorczyk.kashubian.crud.exception

import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.validation.FieldError
import org.springframework.validation.ObjectError
import org.springframework.web.bind.MethodArgumentNotValidException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestControllerAdvice
import org.springframework.web.multipart.MaxUploadSizeExceededException
import tk.aizydorczyk.kashubian.crud.model.dto.ValidationErrorDto
import javax.naming.SizeLimitExceededException
import jakarta.validation.ConstraintViolationException

@RestControllerAdvice
class ControllerExceptionHandler {
    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler(MethodArgumentNotValidException::class)
    fun handleValidationExceptions(
        ex: MethodArgumentNotValidException): ValidationErrorDto {
        // Spring 7 dropped the ViolationFieldError/ViolationObjectError impl classes that
        // grouping by simple name used to key on; split by type instead (FieldError extends
        // ObjectError, so the global-error branch must exclude it).
        val allErrors = ex.bindingResult.allErrors
        val objectErrors = allErrors.filter { it is ObjectError && it !is FieldError }
            .map { mapOf("message" to it.defaultMessage.toString(), "name" to it.objectName) }
        val fieldErrors = allErrors.filterIsInstance<FieldError>()
            .map { mapOf("message" to it.defaultMessage.toString(), "name" to it.field) }
        val errorDto = ValidationErrorDto(
                objectErrors = objectErrors.toSortedSet(compareBy { it.hashCode() }),
                fieldErrors = fieldErrors.toSortedSet(compareBy { it.hashCode() })
        )
        logger.info("Validation failed with errors: $errorDto")
        return errorDto
    }

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler(ConstraintViolationException::class)
    fun handleConstraintViolationException(
        ex: ConstraintViolationException): ValidationErrorDto {
        val paramErrors = ex.constraintViolations.map {
            mapOf("message" to it.message.toString(),
                    "name" to it.propertyPath.toString().split(".", limit = 2).last())
        }
        val errorDto = ValidationErrorDto(
                paramErrors = paramErrors.toSortedSet(compareBy { it.hashCode() }))
        logger.info("Validation failed with errors: $errorDto")
        return errorDto
    }

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler(SizeLimitExceededException::class)
    fun handleSizeLimitExceededException(
        ex: SizeLimitExceededException): ValidationErrorDto {
        val errorDto = ValidationErrorDto(
                paramErrors = setOf(mapOf(
                        "message" to "512_KB_LIMIT_EXCEEDED",
                        "name" to "soundFile")))
        logger.info("Validation failed with errors: $errorDto")
        return errorDto
    }

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler(MaxUploadSizeExceededException::class)
    fun handleMaxUploadSizeExceededException(
        ex: MaxUploadSizeExceededException): ValidationErrorDto {
        val errorDto = ValidationErrorDto(
                paramErrors = setOf(mapOf("message" to "512_KB_LIMIT_EXCEEDED",
                        "name" to "soundFile")))
        logger.info("Validation failed with errors: $errorDto")
        return errorDto
    }
}
