package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * One dictionary text, in every language it is written in — the read side of
 * `LocalizedTextDto`. A client picks the language it shows (and falls back to another when this
 * text does not exist in the reader's interface language); the server never chooses for it.
 */
data class LocalizedTextGraphQL(
    val polish: String?,
    val english: String?,
    val german: String?,
    val ukrainian: String?,
    val kashubian: String?
)
