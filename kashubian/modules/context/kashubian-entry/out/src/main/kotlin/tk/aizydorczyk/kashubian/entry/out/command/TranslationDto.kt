package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.LENGTH_100_EXCEED
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size

/**
 * One target word in one language (D8, and the row shape `V1_0_20__translation_rows.sql`
 * gave the table): a sense's translations are a *list* of these, not four wide fields, because
 * one sense translates one word many times — the comma-packed cells the migration split are
 * this list, and D9 retires the wide shape from the contract too. `language` speaks the codes
 * of `DictionaryTextLanguage` (the enum answers its own `@JsonValue` code), and the search key
 * is not the writer's to state: `DraftNormalization` derives `normalizedText` by the one rule.
 */
data class TranslationDto(
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    val language: DictionaryTextLanguage?,
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val text: String?
)
