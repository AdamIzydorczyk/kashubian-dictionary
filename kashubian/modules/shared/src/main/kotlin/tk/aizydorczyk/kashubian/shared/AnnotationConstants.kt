package tk.aizydorczyk.kashubian.shared

class AnnotationConstants {
    companion object {
        const val KASHUBIAN_ENTRY_PATH = "/kashubian-entry"
        const val GRAPH_QL_PATH = "/graphql"
        const val ENTRY_ID = "entryId"
        const val ENTRY_ID_PATH = "/{${ENTRY_ID}}"
        const val FILE_PATH = "/{${ENTRY_ID}}/file"
        const val MEANING_ID = "meaningId"
        // a sense's id, and the one row of one sense addressed by it: a target word in one
        // language (TRANSLATION_PLAN.md P7). Distinct from ENTRY_ID_PATH on purpose: the entry
        // path writes the whole aggregate, this one writes the row it names.
        const val SENSE_ID = "senseId"
        const val SENSE_TRANSLATION_PATH = "/sense/{${SENSE_ID}}/translation"
    }
}