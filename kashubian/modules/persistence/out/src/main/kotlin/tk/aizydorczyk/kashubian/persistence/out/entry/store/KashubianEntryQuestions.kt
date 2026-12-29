package tk.aizydorczyk.kashubian.persistence.out.entry.store

/**
 * The yes/no questions the command validators ask before a write is accepted (does this
 * entry/meaning exist, is this word unique, is this meaning one of this entry's). They are
 * their own port because their only consumers are the validators — the write model never
 * asks them.
 */
interface KashubianEntryQuestions {

    fun existsEntryById(entryId: Long): Boolean

    fun existsMeaningById(meaningId: Long): Boolean

    fun notExistsEntriesByWord(word: String): Boolean

    fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean

    fun notExistsMeaningByEntryIdAndMeaningId(entryId: Long, meaningId: Long): Boolean
}
