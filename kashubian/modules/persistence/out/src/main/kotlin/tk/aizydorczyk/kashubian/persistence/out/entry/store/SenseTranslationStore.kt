package tk.aizydorczyk.kashubian.persistence.out.entry.store

import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage

/**
 * One translation row, addressed by the sense it belongs to (TRANSLATION_PLAN.md P7).
 *
 * The aggregate store writes the whole graph as one unit, and that is right for an editor: a
 * person editing a word means the entry, paradigms and all. A dictionary-production pipeline is
 * not editing an entry — it is answering a question that was already asked (what English word
 * stands for this Polish gloss of this sense), and the honest shape of that write is the row the
 * answer is. Sending a whole entry through the aggregate path to add one row would put every
 * paradigm, example and note of that entry at the mercy of whatever the sender failed to carry;
 * measured on one 39-row batch, that would be 639 word forms, 332 examples and 45 notes re-sent
 * by a client that only wanted to say one word.
 *
 * So this port exists beside the aggregate store, named by the one use case that uses it, the way
 * the sound-file, event-log and hierarchy ports are. What it does *not* do is bypass the rules:
 * the key it writes under is the unique index the reverse dictionary reads through, the search key
 * is derived by the caller with the application's own rule (this store persists what it is given,
 * exactly as the aggregate store does), and every write here is recorded in the event log like
 * every other write.
 */
interface SenseTranslationStore {

    /** Is there a sense with this id — the question asked before a word is written under an id no
     *  reader can reach. */
    fun senseExists(senseId: Long): Boolean

    /** Every entry whose meanings point at this sense, in id order. A sense is shared (D7 of
     *  SENSE_PLAN.md), so a word written on it is a fact about all of its entries, and the record
     *  of the write names them rather than leaving a replay to guess. */
    fun entryIdsOfSense(senseId: Long): List<Long>

    /** Adds one target word to one sense under `(sense_id, language, text)` — the index
     *  `V1_0_20__translation_rows.sql` put on those three columns. Asking twice for a word the
     *  sense already states is not an error and changes nothing; the answer says so, which is what
     *  makes a re-run of a translated batch idempotent. */
    fun addTranslation(senseId: Long, language: DictionaryTextLanguage, text: String,
        normalizedText: String): Boolean

    /** Removes one target word by the same key. False where no row says that. */
    fun removeTranslation(senseId: Long, language: DictionaryTextLanguage, text: String): Boolean

    /** The words one sense states in one language, in the order the rows were made — what the
     *  write answers with, so a caller can see what a sense says now. */
    fun translationsOf(senseId: Long, language: DictionaryTextLanguage): List<String>
}
