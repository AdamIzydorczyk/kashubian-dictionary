package tk.aizydorczyk.kashubian.entry.out.values

data class AdjectivePronounVariation(
    val adjectivePronounVariation: VariationByCasesAllGenderTypes,

    /** The other spellings this word is written by (SENSE_PLAN.md D5): a form of the
     *  word, so it belongs to this paradigm as much as any case table does. */
    val variant: VariantSpellings?,
)
