package tk.aizydorczyk.kashubian.entry.out.values

data class VerbVariation(
    val presentVariations: VariationByPersons?,
    val pastVariations: VariationByPersonsAllGenderTypesExtended?,
    val archaicPastVariations: VariationByPersonsAllGenderTypesExtended?,
    val descriptivePresentVariations: VariationByPersonsAllGenderTypes?,
    val pastSecondVariations: VariationByPersonsAllGenderTypesExtended?,
    val prePastFirstVariations: VariationByPersonsAllGenderTypesExtended?,
    val prePastSecondVariations: VariationByPersonsAllGenderTypesExtended?,
    val prePastThirdVariations: VariationByPersonsAllGenderTypesExtended?,
    val prePastImpersonal: String?,
    val futureSimpleVariations: VariationByPersonsAllGenderTypes?,
    val futureComplexVariationsFirst: VariationByPersonsAllGenderTypesExtended?,
    val futureComplexVariationsSecond: VariationByPersonsAllGenderTypesExtended?,
    val imperativeModeVariations: VariationByPersons?,
    val conditionalModeVariations: VariationByPersonsAllGenderTypesExtended?,
    val conditionalModeImpersonal: String?,
    val infinitive: String?,
    val aspectEquivalent: String?,
    val contemporaryAdverbialParticiple: String?,
    val priorAdverbialParticiple: String?,
    val gerundium: String?,
    val gerundiumGrammaticalType: GerundiumGrammaticalType?,
    val gerundiumVariations: VariationByCases?,
    val activeAdjectivalParticiple: String?,
    val activeAdjectivalParticipleVariations: VariationByCasesAllGenderTypes?,
    val passiveAdjectiveParticipleFirst: String?,
    val passiveAdjectiveParticipleVariationsFirst: VariationByCasesAllGenderTypes?,
    val passiveAdjectiveParticipleSecond: String?,
    val passiveAdjectiveParticipleVariationsSecond: VariationByCasesAllGenderTypes?,

    /** The other spellings this word is written by (SENSE_PLAN.md D5): a form of the
     *  word, so it belongs to this paradigm as much as any case table does. */
    val variant: VariantSpellings?,
)

enum class GerundiumGrammaticalType {
    PERFECT, IMPERFECTIVE
}
