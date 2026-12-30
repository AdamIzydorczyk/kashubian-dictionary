package tk.aizydorczyk.kashubian.entry.out.validators

import org.springframework.beans.factory.annotation.Autowired
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.context.annotation.RequestScope
import org.springframework.web.servlet.HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE
import tk.aizydorczyk.kashubian.entry.out.command.MeaningDto
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryHierarchyStore
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.HYPERONYM_SENSE_SKIPS_UPDATED_ENTRY_CHAIN
import jakarta.servlet.http.HttpServletRequest
import jakarta.validation.Constraint
import jakarta.validation.ConstraintValidator
import jakarta.validation.ConstraintValidatorContext
import jakarta.validation.Payload
import kotlin.annotation.AnnotationRetention.RUNTIME
import kotlin.annotation.AnnotationTarget.FIELD
import kotlin.reflect.KClass

/**
 * A payload updating an entry may not re-parent one of its senses onto an ancestor *above* the
 * class that sense sits in today (D8, the guard `HyperonimIdNotInUpdatedEntryMeaningsHyperonims`
 * was, asked of senses). Skipping a generation is how a hierarchy quietly loses a level: the entry
 * stops being a kind of what it is a kind of, and nothing below it notices.
 *
 * Stated as the rule is checked: take the stored chain of each sense this entry links — its direct
 * hypernym, then everything above that. A payload is accepted when it either keeps those direct
 * hypernyms (stating them is how an editor says the level stays), or asks for no hypernym that is
 * one of the deeper ancestors. A link that only names a sense (D8's relink) states no hypernym, so
 * it is not what this rule is about; and a sense may be linked by other entries, so the chain is
 * read from the sense, not from this entry's row.
 */
@MustBeDocumented
@Constraint(validatedBy = [HyperonymSenseNotSkippingUpdatedEntryChainValidator::class])
@Target(allowedTargets = [FIELD])
@Retention(RUNTIME)
annotation class HyperonymSenseNotSkippingUpdatedEntryChain(
    val message: String = HYPERONYM_SENSE_SKIPS_UPDATED_ENTRY_CHAIN,
    val groups: Array<KClass<*>> = [],
    val payload: Array<KClass<out Payload>> = [])

@Component
@RequestScope
class HyperonymSenseNotSkippingUpdatedEntryChainValidator :
    ConstraintValidator<HyperonymSenseNotSkippingUpdatedEntryChain, List<MeaningDto>> {

    @Autowired
    private lateinit var hierarchy: KashubianEntryHierarchyStore

    @Autowired
    private lateinit var request: HttpServletRequest

    @Transactional(readOnly = true)
    override fun isValid(dtos: List<MeaningDto>, context: ConstraintValidatorContext?): Boolean =
            dtos.mapNotNull { it.sense?.hyperonym }.let(this::doesNotSkipTheStoredChain)

    @Suppress("UNCHECKED_CAST")
    private fun doesNotSkipTheStoredChain(askedHyperonymSenses: List<Long>): Boolean {
        val pathVariables = request.getAttribute(URI_TEMPLATE_VARIABLES_ATTRIBUTE) as Map<String, String>
        val updatedEntryId = pathVariables[ENTRY_ID]?.toLong() ?: return true
        val chains = hierarchy.findSenseIdsOfEntry(updatedEntryId).map { senseId ->
            val hyperonyms = hierarchy.findHyperonymSenses(senseId).map { it.senseId }
            val directHypernym = hyperonyms.firstOrNull()
            val deeperAncestors =
                if (hyperonyms.isNotEmpty()) hyperonyms.subList(1, hyperonyms.size) else emptyList()
            directHypernym to deeperAncestors
        }
        val directHypernyms = chains.map { it.first }
        val ancestors = chains.map { it.second }.flatten()
        return directHypernyms.all { it == null || it in askedHyperonymSenses } ||
                askedHyperonymSenses.all { it !in ancestors }
    }
}
