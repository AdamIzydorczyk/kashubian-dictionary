package tk.aizydorczyk.kashubian.entry.out.values

data class AdjectiveVariation(
    val adjectiveVariation: VariationByCasesAllGenderTypes?,
    val inAssemblies: String?,
    val base: String?,
    val comparative: String?,
    val superlative: String?,
)
