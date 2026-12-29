package tk.aizydorczyk.kashubian.persistence.out.entry.values

/**
 * Which text of an owner row is being carried: its `note`, or — the case only a meaning has —
 * its `definition`.
 *
 * Together with [LocalizedTextOwner] this is the address a text row is stored under, matching
 * the `chk_localized_text_field` constraint of `localized_text`; the two enums are the program's
 * copy of that constraint, and a migration that widens it widens them.
 */
enum class LocalizedTextField(val column: String) {
    NOTE("note"),
    DEFINITION("definition")
}
