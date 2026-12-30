package tk.aizydorczyk.kashubian.entry.out.command

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage

/**
 * What writing one target word on one sense answers with — the pair of [TranslationDto], which is
 * what such a write is asked with.
 *
 * `entryIds` names the articles whose meanings point at that sense: a sense is shared (D7 of
 * SENSE_PLAN.md), so a word written on it belongs to every one of them, and a caller that came
 * from one entry has to be told it also changed another.
 *
 * `made` is false when the sense already stated that word (or never stated it, for a removal):
 * the write changed nothing, and the answer says so instead of pretending to have worked. That is
 * what makes re-applying a translated batch after an interrupted run safe — the second run does
 * nothing and can be seen doing nothing.
 *
 * `words` is every word the sense states in that language afterwards, in the order the rows were
 * made: what a reader of that entry would see.
 */
data class SenseTranslationDto(
    val senseId: Long,
    val entryIds: List<Long>,
    val language: DictionaryTextLanguage,
    val text: String,
    val made: Boolean,
    val words: List<String>
)
