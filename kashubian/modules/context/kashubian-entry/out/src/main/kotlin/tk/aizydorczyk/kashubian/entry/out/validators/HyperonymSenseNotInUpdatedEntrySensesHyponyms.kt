package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryHierarchyStore
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.HYPERONYM_SENSE_IS_IN_UPDATED_ENTRY_SENSES_HYPONIMS
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * The sense an updated entry makes its hypernym is not one of the senses *below* that entry
 * (D8, the guard `NotInUpdatedEntryMeaningsHyponims` was, asked of senses): a class cannot be
 * both above an entry and below it, and the hierarchy walk is a sense walk — the entry's senses
 * through its links, and everything under them.
 *
 * The ids are sense ids, which is what a hypernym addresses now; the comparison is sense to sense,
 * where it used to be a sense id against the meaning id the walk returned — the same number only
 * while the pair was created under one id (D8 ends that).
 */
@MustBeDocumented
@Constraint(validatedBy = [HyperonymSenseNotInUpdatedEntrySensesHyponymsValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class HyperonymSenseNotInUpdatedEntrySensesHyponyms(
    val message: String = HYPERONYM_SENSE_IS_IN_UPDATED_ENTRY_SENSES_HYPONIMS,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class HyperonymSenseNotInUpdatedEntrySensesHyponymsValidator :
    ConstraintValidator<HyperonymSenseNotInUpdatedEntrySensesHyponyms, Long?> {

    @Autowired
    private lateinit var hierarchy: KashubianEntryHierarchyStore

    @Autowired
    private lateinit var request: HttpServletRequest

    @Transactional(readOnly = true)
    override fun isValid(hyperonymSenseId: Long?, context: ConstraintValidatorContext?): Boolean =
            hyperonymSenseId?.let(this::isNotBelowTheUpdatedEntry) ?: true

    @Suppress("UNCHECKED_CAST")
    private fun isNotBelowTheUpdatedEntry(senseId: Long): Boolean {
        val pathVariables = request.getAttribute(URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val updatedEntryId = pathVariables[ENTRY_ID]?.toLong() ?: return true
        val sensesBelow = hierarchy.findSenseIdsOfEntry(updatedEntryId)
                .flatMap { hierarchy.findHyponymSenses(it) }
                .map { it.senseId }
        return senseId !in sensesBelow
    }
}
