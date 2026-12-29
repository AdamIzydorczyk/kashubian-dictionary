package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.LENGTH_100_EXCEED
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size

data class TranslationDto(
    @field:NotNull(message = ValidationMessages.IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val polish: String?,
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val english: String?,
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val german: String?,
    @field:Size(max = 100, message = LENGTH_100_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val ukrainian: String?
)