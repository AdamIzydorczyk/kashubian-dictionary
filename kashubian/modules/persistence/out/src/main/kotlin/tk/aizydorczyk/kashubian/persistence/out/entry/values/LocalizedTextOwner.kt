package tk.aizydorczyk.kashubian.persistence.out.entry.values

/**
 * Which table a row of `localized_text` belongs to.
 *
 * A foreign key cannot name an optional *which table* it points at, and nine tables own this
 * text, so the owner is named by value instead of referenced. That has two consequences this
 * enum is the answer to: writing one of these strings is the store's only way to say which row
 * a text belongs to, and the `<table>_delete_localized_text_trigger` triggers of
 * `V1_0_8__localized_text.sql` are what keep such a row from outliving its owner.
 *
 * The values are the table names themselves, so adding an owner means a table, a trigger, and an
 * entry here - and renaming a table means restating the stored rows in a migration.
 */
enum class LocalizedTextOwner(val table: String) {
    KASHUBIAN_ENTRY("kashubian_entry"),
    // the definition belongs to the sense, not to the entry's link to it (SENSE_PLAN.md D1);
    // since V1_0_18 no table named `meaning` owns any text
    SENSE("sense"),
    OTHER("other"),
    IDIOM("idiom"),
    PROVERB("proverb"),
    QUOTE("quote"),
    SYNONYM("synonym"),
    ANTONYM("antonym"),
    EXAMPLE("example")
}
