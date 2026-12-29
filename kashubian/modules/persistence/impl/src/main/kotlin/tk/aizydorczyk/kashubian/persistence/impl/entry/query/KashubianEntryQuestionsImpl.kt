package tk.aizydorczyk.kashubian.persistence.impl.entry.query

import org.jooq.DSLContext
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryQuestions
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING

/** The validators' yes/no questions — each one a `fetch exists` over the tables the
 *  command is about to write. */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntryQuestionsImpl(private val dsl: DSLContext) : KashubianEntryQuestions {

    override fun existsEntryById(entryId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.ID.eq(entryId)))

    override fun existsMeaningById(meaningId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(MEANING).where(MEANING.ID.eq(meaningId)))

    override fun notExistsEntriesByWord(word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY).where(KASHUBIAN_ENTRY.WORD.eq(word)))

    override fun notExistsEntriesByWordExcludeEntryId(entryId: Long, word: String): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(KASHUBIAN_ENTRY)
                    .where(KASHUBIAN_ENTRY.WORD.eq(word).and(KASHUBIAN_ENTRY.ID.ne(entryId))))

    override fun notExistsMeaningByEntryIdAndMeaningId(entryId: Long, meaningId: Long): Boolean =
            !dsl.fetchExists(dsl.selectOne().from(MEANING)
                    .where(MEANING.ID.eq(meaningId).and(MEANING.KASHUBIAN_ENTRY_ID.eq(entryId))))
}
