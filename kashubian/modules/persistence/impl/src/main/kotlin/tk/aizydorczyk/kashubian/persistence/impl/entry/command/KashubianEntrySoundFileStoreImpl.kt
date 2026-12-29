package tk.aizydorczyk.kashubian.persistence.impl.entry.command

import org.jooq.DSLContext
import org.springframework.stereotype.Repository
import org.springframework.transaction.annotation.Propagation.SUPPORTS
import org.springframework.transaction.annotation.Transactional
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore
import tk.aizydorczyk.kashubian.persistence.out.entry.view.SoundFileRecord
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables.SOUND_FILE
import tk.aizydorczyk.kashubian.shared.AuditingInformation

/** The sound file of an entry — one row keyed by the entry id, replaced as a whole. */
@Repository
@Transactional(propagation = SUPPORTS)
internal class KashubianEntrySoundFileStoreImpl(private val dsl: DSLContext) : KashubianEntrySoundFileStore {

    override fun saveSoundFile(entryId: Long, fileName: String, type: String, file: ByteArray,
        auditingInformation: AuditingInformation) {
        dsl.insertInto(SOUND_FILE)
                .set(SOUND_FILE.ID, entryId)
                .set(SOUND_FILE.CREATED_AT, auditingInformation.executionTime)
                .set(SOUND_FILE.CREATED_BY, auditingInformation.userName)
                .set(SOUND_FILE.FILE_NAME, fileName)
                .set(SOUND_FILE.TYPE, type)
                .set(SOUND_FILE.FILE, file)
                .set(SOUND_FILE.KASHUBIAN_ENTRY_ID, entryId)
                .onConflict(SOUND_FILE.ID)
                .doUpdate()
                .set(SOUND_FILE.CREATED_AT, auditingInformation.executionTime)
                .set(SOUND_FILE.CREATED_BY, auditingInformation.userName)
                .set(SOUND_FILE.FILE_NAME, fileName)
                .set(SOUND_FILE.TYPE, type)
                .set(SOUND_FILE.FILE, file)
                .set(SOUND_FILE.KASHUBIAN_ENTRY_ID, entryId)
                .execute()
    }

    override fun findSoundFileByEntryId(entryId: Long): SoundFileRecord =
            dsl.select(SOUND_FILE.KASHUBIAN_ENTRY_ID, SOUND_FILE.FILE_NAME, SOUND_FILE.TYPE, SOUND_FILE.FILE)
                    .from(SOUND_FILE)
                    .where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId))
                    .fetchOne {
                        SoundFileRecord(entryId = it.get(SOUND_FILE.KASHUBIAN_ENTRY_ID),
                                fileName = it.get(SOUND_FILE.FILE_NAME),
                                type = it.get(SOUND_FILE.TYPE),
                                file = it.get(SOUND_FILE.FILE))
                    }
                    ?: throw IllegalStateException("no sound file for entry $entryId")

    override fun removeSoundFileByEntryId(entryId: Long) {
        dsl.deleteFrom(SOUND_FILE).where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId)).execute()
    }

    override fun existsFileByEntryId(entryId: Long): Boolean =
            dsl.fetchExists(dsl.selectOne().from(SOUND_FILE).where(SOUND_FILE.KASHUBIAN_ENTRY_ID.eq(entryId)))
}
