package tk.aizydorczyk.kashubian.entry.out.values

data class NumeralVariation(
    val numeralVariation: VariationByCasesAllGenderTypes?,
    val inAssemblies: String?,
    val base: String?,
    val comparative: String?,
    val superlative: String?
)
