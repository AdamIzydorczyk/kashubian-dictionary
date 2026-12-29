package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.IS_NULL
import tk.aizydorczyk.kashubian.shared.ValidationMessages.Companion.LENGTH_150_EXCEED
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size

data class ExampleDto(
    @field:NotNull(message = IS_NULL, groups = [OnCreate::class, OnUpdate::class])
    @field:Size(max = 150, message = LENGTH_150_EXCEED, groups = [OnCreate::class, OnUpdate::class])
    val example: String?,
    val note: LocalizedTextDto?
)
