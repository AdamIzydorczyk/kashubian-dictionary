package tk.aizydorczyk.kashubian.shared.rest

/**
 * What a write of the kashubian-entry aggregate answers with: the ids it produced.
 *
 * `senseIds` is what a client needs since D8 to keep editing what it just wrote: a meaning is a
 * link, and a shared sense can only be edited, forked or assigned to another entry by its id.
 *
 * `sensesWithTheSameDefinition` is D11's `SenseAlreadyExists`: the ids of senses that *already*
 * say what this write just described, verbatim or once case and spacing are folded. It is not an
 * error and it does not stop the write — an editor may mean a new sense that reads like an old
 * one — it is the "did you mean one of these?" the editor shows beside the create-new affordance,
 * and it is asked before the write so that it never names the senses this write is making.
 *
 * A create and an update answer the same way, because the editor writes both: the edit page adds a
 * meaning by PUTting the entry with a description at a position it did not have. An update leaves
 * the senses this entry already links out of the answer — the editor is not told they might mean
 * the meaning they are editing (D7) — so what it can name is a sense elsewhere in the dictionary:
 * the one a new description duplicates, or the one an edit has just been rewritten into.
 */
data class ResponseDto(
    val entryId: Long,
    val meaningIds: List<Long>,
    val senseIds: List<Long>,
    val sensesWithTheSameDefinition: List<Long> = emptyList()
)
