package tk.aizydorczyk.kashubian.persistence.impl.entry.command

import org.jooq.DSLContext
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.impl.entry.nextIdField
import tk.aizydorczyk.kashubian.persistence.out.entry.store.SenseTranslationStore
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Sequences.TRANSLATION_ID_SEQUENCE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SENSE
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.TRANSLATION

/**
 * One row of `translation`, written without going through the entry aggregate
 * (`SenseTranslationStore` says why the port exists). The row is the same row the aggregate
 * writes — same columns, same key, same sequence for the id — and the conflict target is the
 * unique index `V1_0_20` built, so the same word asked for twice is one row and the answer says
 * whether a row was made.
 */
@Repository
@Transactional(propagation = SUPPORTS)
internal class SenseTranslationStoreImpl(private val dsl: DSLContext) : SenseTranslationStore {

    override fun senseExists(senseId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(SENSE).where(SENSE.ID.eq(senseId)))

    override fun entryIdsOfSense(senseId: Long): List<Long> =
            dsl.select(MEANING.ENTRY_ID).from(MEANING)
                    .where(MEANING.SENSE_ID.eq(senseId))
                    .orderBy(MEANING.ENTRY_ID)
                    .fetch(MEANING.ENTRY_ID)

    override fun addTranslation(senseId: Long, language: DictionaryTextLanguage, text: String,
        normalizedText: String): Boolean =
            dsl.insertInto(TRANSLATION)
                    .set(TRANSLATION.ID, nextIdField(TRANSLATION_ID_SEQUENCE))
                    .set(TRANSLATION.SENSE_ID, senseId)
                    .set(TRANSLATION.LANGUAGE, language.code)
                    .set(TRANSLATION.TEXT, text)
                    .set(TRANSLATION.NORMALIZED_TEXT, normalizedText)
                    .onConflict(TRANSLATION.SENSE_ID, TRANSLATION.LANGUAGE, TRANSLATION.TEXT)
                    .doNothing()
                    .execute() == 1

    override fun removeTranslation(senseId: Long, language: DictionaryTextLanguage,
        text: String): Boolean =
            dsl.deleteFrom(TRANSLATION)
                    .where(TRANSLATION.SENSE_ID.eq(senseId))
                    .and(TRANSLATION.LANGUAGE.eq(language.code))
                    .and(TRANSLATION.TEXT.eq(text))
                    .execute() == 1

    override fun translationsOf(senseId: Long, language: DictionaryTextLanguage): List<String> =
            dsl.select(TRANSLATION.TEXT).from(TRANSLATION)
                    .where(TRANSLATION.SENSE_ID.eq(senseId))
                    .and(TRANSLATION.LANGUAGE.eq(language.code))
                    .orderBy(TRANSLATION.ID)
                    .fetch(TRANSLATION.TEXT)
}
