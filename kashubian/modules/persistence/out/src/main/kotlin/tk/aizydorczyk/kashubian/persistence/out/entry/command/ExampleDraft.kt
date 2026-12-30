package tk.aizydorczyk.kashubian.persistence.out.entry.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedText

/**
 * One example of a sense — see ProverbDraft for why no row id or parent appears here. The text
 * stays nullable because that is what the payload and the table allow; whether an example without
 * text is a fact worth keeping is the schema's decision, not this type's.
 */
data class ExampleDraft(
        val example: String?,
        val note: LocalizedText?
)
