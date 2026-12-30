package tk.aizydorczyk.kashubian.persistence.out.entry.store

/**
 * The yes/no questions the command validators ask before a write is accepted (does this entry or
 * sense exist, is this word unique, is this sense one of this entry's). They are their own port
 * because their only consumers are the validators — the write model never asks them.
 *
 * Since D8 the questions a payload raises are about *senses*: what a hypernym, a synonym or an
 * antonym names is a sense, and so is what a meaning link points at. The meaning-shaped questions
 * these replace asked about ids that were only ever sense ids under another name (P1).
 */
interface KashubianEntryQuestions {

    fun existsEntryById(entryId: Long): Boolean

    fun existsSenseById(senseId: Long): Boolean

    fun notExistsEntriesByWord(word: String): Boolean

    fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean

    /** Is this sense one of the senses that entry links? A hypernym or a synonym edge between an
     *  entry and its own sense would make it its own class or its own synonym. */
    fun isSenseLinkedToEntry(entryId: Long, senseId: Long): Boolean

    /** The senses this entry links right now, as ids. D11 asks with them: an update that describes
     *  a definition again is describing it at a position this entry may already link, and the sense
     *  there is the one being edited — telling an editor they might mean the meaning they are
     *  editing is not a question (D7). What is worth answering is the *other* sense the same words
     *  now match, whether this link is editing one or writing a new one. */
    fun senseIdsLinkedByEntry(entryId: Long): List<Long>

    /** The senses that already state this definition text — verbatim, or once case and runs of
     *  whitespace are folded (D2's tier-2 key), which is what "the same thing written twice" means
     *  to an editor and to a reader. Accents are not folded: `sen` and `sén` are different words.
     *  D11 asks this of a create before it writes, and answers with ids, because the use of the
     *  answer is to link one of them instead of making another. */
    fun senseIdsByDefinitionText(definitionText: String): List<Long>
}
