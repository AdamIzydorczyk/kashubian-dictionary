package tk.aizydorczyk.kashubian.persistence.impl.entry.query

import org.jooq.Condition
import org.jooq.DSLContext
import org.jooq.Field
import org.jooq.impl.DSL
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryQuestions
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.LOCALIZED_TEXT
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SENSE

/** The validators' yes/no questions — each one a `fetch exists` over the tables the
 *  command is about to write. */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryQuestionsImpl(private val dsl: DSLContext) : KashubianEntryQuestions {

    override fun existsEntryById(entryId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)))

    override fun existsSenseById(senseId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(SENSE).where(SENSE.ID.eq(senseId)))

    override fun notExistsEntriesByWord(word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.WORD.eq(word)))

    override fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY)
                    .where(KASHUBIAN_ENTRY.WORD.eq(word).and(KASHUBIAN_ENTRY.ID.ne(entryId))))

    override fun isSenseLinkedToEntry(entryId: Long, senseId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(MEANING)
                    .where(MEANING.SENSE_ID.eq(senseId).and(MEANING.ENTRY_ID.eq(entryId))))

    /** The links are the rows that say an entry means a sense; meaning.entry_id and
     *  meaning.sense_id are their two ends, so this is the same read the store makes when it pairs
     *  a payload's positions with the links it has. */
    override fun senseIdsLinkedByEntry(entryId: Long): List<Long> =
            dsl.select(MEANING.SENSE_ID)
                    .from(MEANING)
                    .where(MEANING.ENTRY_ID.eq(entryId))
                    .orderBy(MEANING.SENSE_ID)
                    .fetch(MEANING.SENSE_ID)

    /**
     * D11's question, asked of the rows a definition lives in: one `localized_text` row per sense
     * and language, so the answer is the owner id of the Polish row whose text is the same once
     * case and spacing are folded.
     *
     * A create asks with no exclusions; an update passes the senses it already links, because an
     *  answer naming the sense the editor is editing is not a question (D7).
     *
     * It is a sequential scan over the definition rows — at this corpus's 41 316 distinct texts
     * that is an editor's keystroke, and if it ever stops being one, the index for it belongs with
     * the definition search P5 gives `findAllSenses`, not here.
     */
    override fun senseIdsByDefinitionText(definitionText: String): List<Long> =
            dsl.select(LOCALIZED_TEXT.OWNER_ID)
                    .from(LOCALIZED_TEXT)
                    .where(LOCALIZED_TEXT.OWNER_TABLE.eq(LocalizedTextOwner.SENSE.table)
                            .and(LOCALIZED_TEXT.FIELD.eq(LocalizedTextField.DEFINITION.column))
                            .and(LOCALIZED_TEXT.LANGUAGE.eq(DictionaryTextLanguage.POLISH.code))
                            .and(sameTextIgnoringCaseAndSpacing(LOCALIZED_TEXT.CONTENT,
                                    definitionText)))
                    .orderBy(LOCALIZED_TEXT.OWNER_ID)
                    .fetch(LOCALIZED_TEXT.OWNER_ID)

    /** D2's tier-2 comparison: the same text once case and runs of whitespace are folded. Accents
     *  stay — the question is whether the same thing was written twice, not whether two words look
     *  alike. */
    private fun sameTextIgnoringCaseAndSpacing(stored: Field<String>, asked: String): Condition {
        fun fold(text: Field<String>) = DSL.field(
                "lower(regexp_replace({0}, {1}, {2}, {3}))", String::class.java,
                text, DSL.inline("""\s+"""), DSL.inline(" "), DSL.inline("g"))
        return fold(stored).eq(fold(DSL.inline(asked)))
    }
}
