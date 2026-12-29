package tk.aizydorczyk.kashubian.entry.out.graph.model

/**
 * One slot of a paradigm — what a form *is*, as opposed to the text of one (`WordFormGraphQL`).
 * Generated into `form_slot` by `scripts/generate-form-slots.sh` from the model classes
 * (VARIATION_PLAN.md D3), so a client that renders a paradigm renders these instead of keeping a
 * copy of the field tables: `labelKey` is the chain of i18n keys to join into its label, empty when
 * the form needs no label because the entry's word is it (the headword row, D6).
 */
data class WordFormSlotGraphQL(
    val slot: String?,
    val labelKey: String?,
    val renderKind: String?,
    val ordering: Int?,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is WordFormSlotGraphQL) return false
        if (slot != other.slot) return false
        return true
    }

    override fun hashCode(): Int {
        return slot?.hashCode() ?: 0
    }
}
