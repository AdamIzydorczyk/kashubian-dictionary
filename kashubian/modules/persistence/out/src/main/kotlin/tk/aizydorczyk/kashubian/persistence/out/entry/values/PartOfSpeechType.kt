package tk.aizydorczyk.kashubian.persistence.out.entry.values

import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADJECTIVE_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.ADVERB_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_I
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_II
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_III
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.CONJUGATION_IV
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.FEMININE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.INFLECTIV_NUMERAL
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NEUTER
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NON_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NOUN_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.NUMERAL_PRONOUN
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.PLURAL_MASCULINE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_ADJECTIVE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType.UNINFLECTIV_NUMERAL

enum class PartOfSpeechType(val subTypes: List<PartOfSpeechSubType>) {
    NOUN(listOf(NEUTER,
            MASCULINE,
            FEMININE,
            PLURAL_MASCULINE,
            NON_MASCULINE)),
    VERB(listOf(CONJUGATION_I,
            CONJUGATION_II,
            CONJUGATION_III,
            CONJUGATION_IV)),
    ADJECTIVE(listOf(INFLECTIV_ADJECTIVE,
            UNINFLECTIV_ADJECTIVE)),
    NUMERAL(listOf(INFLECTIV_NUMERAL,
            UNINFLECTIV_NUMERAL)),
    PRONOUN(listOf(NOUN_PRONOUN,
            ADJECTIVE_PRONOUN,
            NUMERAL_PRONOUN,
            ADVERB_PRONOUN)),
    ADVERB(listOf(PartOfSpeechSubType.ADVERB)),
    PREPOSITION(listOf(PartOfSpeechSubType.PREPOSITION)),
    CONJUNCTION(listOf(PartOfSpeechSubType.CONJUNCTION)),
    INTERJECTION(listOf(PartOfSpeechSubType.INTERJECTION)),
    PARTICLE(listOf(PartOfSpeechSubType.PARTICLE))
}

enum class PartOfSpeechSubType {
    NEUTER,
    MASCULINE,
    FEMININE,
    PLURAL_MASCULINE,
    NON_MASCULINE,
    CONJUGATION_I,
    CONJUGATION_II,
    CONJUGATION_III,
    CONJUGATION_IV,
    INFLECTIV_ADJECTIVE,
    UNINFLECTIV_ADJECTIVE,
    INFLECTIV_NUMERAL,
    UNINFLECTIV_NUMERAL,
    NOUN_PRONOUN,
    ADJECTIVE_PRONOUN,
    NUMERAL_PRONOUN,
    ADVERB_PRONOUN,
    ADVERB,
    PREPOSITION,
    CONJUNCTION,
    INTERJECTION,
    PARTICLE
}