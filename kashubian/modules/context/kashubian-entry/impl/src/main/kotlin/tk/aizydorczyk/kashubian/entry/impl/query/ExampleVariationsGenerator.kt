package tk.aizydorczyk.kashubian.entry.impl.query

import tools.jackson.databind.ObjectMapper
import tools.jackson.databind.node.ObjectNode
import org.jeasy.random.EasyRandom
import org.springframework.stereotype.Component
import tk.aizydorczyk.kashubian.entry.out.values.AdjectivePronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdjectiveVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdverbVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounPronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NumeralVariation
import tk.aizydorczyk.kashubian.entry.out.values.VerbVariation
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADJECTIVE_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADVERB
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADVERB_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_I
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_II
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_III
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_IV
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUNCTION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.FEMININE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_NUMERAL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INTERJECTION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NEUTER
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NON_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NOUN_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NUMERAL_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PARTICLE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PLURAL_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PREPOSITION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_NUMERAL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType.ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType.NOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType.NUMERAL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType.PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechType.VERB

@Component
internal class ExampleVariationsGenerator(val objectMapper: ObjectMapper) {
    private final val variations: Array<Triple<ObjectNode?, PartOfSpeechSubType, PartOfSpeechType>>
    private final val exampleBySubtype: Map<String, ObjectNode?>
    private final val variationsGenerator = EasyRandom()

    init {
        variations = listOf(
                prepareVariationJsonWithTypes(NounVariation::class.java,
                        NEUTER,
                        NOUN),
                prepareVariationJsonWithTypes(NounVariation::class.java,
                        MASCULINE,
                        NOUN),
                prepareVariationJsonWithTypes(NounVariation::class.java,
                        FEMININE,
                        NOUN),
                prepareVariationJsonWithTypes(NounVariation::class.java,
                        PLURAL_MASCULINE,
                        NOUN),
                prepareVariationJsonWithTypes(NounVariation::class.java,
                        NON_MASCULINE,
                        NOUN),
                prepareVariationJsonWithTypes(VerbVariation::class.java,
                        CONJUGATION_I,
                        VERB),
                prepareVariationJsonWithTypes(VerbVariation::class.java,
                        CONJUGATION_II,
                        VERB),
                prepareVariationJsonWithTypes(VerbVariation::class.java,
                        CONJUGATION_III,
                        VERB),
                prepareVariationJsonWithTypes(VerbVariation::class.java,
                        CONJUGATION_IV,
                        VERB),
                prepareVariationJsonWithTypes(AdjectiveVariation::class.java,
                        INFLECTIV_ADJECTIVE,
                        ADJECTIVE),
                prepareVariationJsonWithTypes(AdjectiveVariation::class.java,
                        UNINFLECTIV_ADJECTIVE,
                        ADJECTIVE),
                prepareVariationJsonWithTypes(NumeralVariation::class.java,
                        INFLECTIV_NUMERAL,
                        NUMERAL),
                prepareVariationJsonWithTypes(NumeralVariation::class.java,
                        UNINFLECTIV_NUMERAL,
                        NUMERAL),
                prepareVariationJsonWithTypes(NounPronounVariation::class.java,
                        NOUN_PRONOUN,
                        PRONOUN),
                prepareVariationJsonWithTypes(AdjectivePronounVariation::class.java,
                        ADJECTIVE_PRONOUN,
                        PRONOUN),
                Triple(null, NUMERAL_PRONOUN, PRONOUN),
                Triple(null, ADVERB_PRONOUN, PRONOUN),
                prepareVariationJsonWithTypes(AdverbVariation::class.java,
                        ADVERB,
                        PartOfSpeechType.ADVERB),
                Triple(null, PREPOSITION, PartOfSpeechType.PREPOSITION),
                Triple(null, CONJUNCTION, PartOfSpeechType.CONJUNCTION),
                Triple(null, INTERJECTION, PartOfSpeechType.INTERJECTION),
                Triple(null, PARTICLE, PartOfSpeechType.PARTICLE),
        ).toTypedArray()

        exampleBySubtype = variations
            .groupBy { it.second.name }
            .mapValues { it.value.first().first }
    }

    private final fun prepareVariationJsonWithTypes(variationClass: Class<*>,
        partOfSpeechSubType: PartOfSpeechSubType,
        partOfSpeechType: PartOfSpeechType) = variationsGenerator.nextObject(variationClass)
        .let { objectMapper.convertValue(it, ObjectNode::class.java) }
        .let { Triple(it, partOfSpeechSubType, partOfSpeechType) }

    fun variationsExamples(): Array<Triple<ObjectNode?, PartOfSpeechSubType, PartOfSpeechType>> = variations
    fun exampleBySubtype(): Map<String, ObjectNode?> = exampleBySubtype
}