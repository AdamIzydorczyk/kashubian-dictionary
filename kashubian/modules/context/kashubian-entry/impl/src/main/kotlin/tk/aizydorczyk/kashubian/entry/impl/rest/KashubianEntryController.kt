package tk.aizydorczyk.kashubian.entry.impl.rest

import io.swagger.v3.oas.annotations.tags.Tag
import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.context.ApplicationEventPublisher
import org.springframework.http.HttpHeaders.CONTENT_DISPOSITION
import org.springframework.http.HttpStatus.CREATED
import org.springframework.http.HttpStatus.NO_CONTENT
import org.springframework.http.MediaType
import org.springframework.http.MediaType.APPLICATION_OCTET_STREAM
import org.springframework.http.ResponseEntity
import org.springframework.security.access.prepost.PreAuthorize
import org.springframework.validation.annotation.Validated
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.multipart.MultipartFile
import tk.aizydorczyk.kashubian.entry.out.events.AddSenseTranslationEvent
import tk.aizydorczyk.kashubian.entry.out.events.CreateEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.DeleteEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.DeleteSoundFileEvent
import tk.aizydorczyk.kashubian.entry.out.events.RemoveSenseTranslationEvent
import tk.aizydorczyk.kashubian.entry.out.events.UpdateEntryEvent
import tk.aizydorczyk.kashubian.entry.out.events.UploadSoundFileEvent
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.command.TranslationDto
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.shared.rest.ResponseDto
import tk.aizydorczyk.kashubian.entry.out.command.SenseTranslationDto
import tk.aizydorczyk.kashubian.entry.impl.mapping.KashubianEntryMapper
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.ENTRY_ID_PATH
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.FILE_PATH
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.KASHUBIAN_ENTRY_PATH
import tk.aizydorczyk.kashubian.shared.AnnotationConstants.Companion.SENSE_TRANSLATION_PATH
import tk.aizydorczyk.kashubian.entry.out.validators.AudioType
import tk.aizydorczyk.kashubian.entry.out.validators.EntryExists
import tk.aizydorczyk.kashubian.entry.out.validators.FileExists
import tk.aizydorczyk.kashubian.entry.out.validators.OnCreate
import tk.aizydorczyk.kashubian.entry.out.validators.OnUpdate
import tk.aizydorczyk.kashubian.entry.out.validators.SenseExists
import tk.aizydorczyk.kashubian.shared.AuditingInformation
import tk.aizydorczyk.kashubian.infrastructure.TransactionSupport
import org.springframework.http.HttpStatus.BAD_REQUEST
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.server.ResponseStatusException
import java.util.Base64.getEncoder
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryCreator
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryUpdater
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryRemover
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileUploader
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileDownloader
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileRemover
import tk.aizydorczyk.kashubian.entry.impl.command.SenseTranslationWriter
import tk.aizydorczyk.kashubian.entry.impl.command.SenseAlreadyExists


@RestController
@RequestMapping(KASHUBIAN_ENTRY_PATH)
@Validated
@Tag(name = "Kashubian Entry")
internal class KashubianEntryController(
    val kashubianMapper: KashubianEntryMapper,
    val creator: KashubianEntryCreator,
    val updater: KashubianEntryUpdater,
    val remover: KashubianEntryRemover,
    val uploader: KashubianEntrySoundFileUploader,
    val downloader: KashubianEntrySoundFileDownloader,
    val fileRemover: KashubianEntrySoundFileRemover,
    val senseAlreadyExists: SenseAlreadyExists,
    val senseTranslationWriter: SenseTranslationWriter,
    val eventPublisher: ApplicationEventPublisher,
    val transactionSupport: TransactionSupport) {

    val logger: Logger = LoggerFactory.getLogger(javaClass.simpleName)

    @PostMapping
    @ResponseStatus(CREATED)
    fun create(@Validated(OnCreate::class) @RequestBody entryDto: KashubianEntryDto,
        auditingInformation: AuditingInformation): ResponseDto {
        logger.info("Entry creating with payload: $entryDto")
        return transactionSupport.executeInTransaction {
            val draft = kashubianMapper.toDraft(entryDto)
            // D11 asks before the write: an answer naming a sense this very write made would be
            // the editor being told about its own keystroke
            val alreadyStatingIt = senseAlreadyExists.senseIdsAlreadyStating(draft)
            // the write: what it produces (the ids) belongs to the record of it
            val ids = creator.create(draft, auditingInformation)
            eventPublisher.publishEvent(CreateEntryEvent(entryDto, ids.entryId, ids.meaningIds,
                    ids.senseIds, ids.homographNumber, auditingInformation))
            ResponseDto(ids.entryId, ids.meaningIds, ids.senseIds, alreadyStatingIt)
        }
    }

    @PostMapping(FILE_PATH)
    @ResponseStatus(CREATED)
    fun uploadSoundFile(@EntryExists @PathVariable entryId: Long,
        @AudioType @RequestPart(required = true) soundFile: MultipartFile,
        auditingInformation: AuditingInformation) {
        logger.info("File uploading with name: ${soundFile.name}")
        transactionSupport.executeInTransaction {
            uploader.upload(entryId,
                    soundFile.originalFilename.toString(),
                    soundFile.contentType.toString(),
                    soundFile.bytes,
                    auditingInformation)
            eventPublisher.publishEvent(UploadSoundFileEvent(
                    entryId,
                    soundFile.originalFilename.toString(),
                    soundFile.contentType.toString(),
                    getEncoder().encodeToString(soundFile.bytes),
                    auditingInformation))
        }
    }

    @GetMapping(FILE_PATH)
    fun downloadSoundFile(@EntryExists @FileExists @PathVariable entryId: Long): ResponseEntity<ByteArray> {
        logger.info("File downloading by entry id: $entryId")
        return transactionSupport.executeInReadOnlyTransaction {
            downloader.download(entryId).let {
                ResponseEntity.ok()
                    .contentType(audioTypeOrDefault(it.type))
                    .header(CONTENT_DISPOSITION, "inline; filename=\"${it.fileName}\"")
                    .body(it.file)
            }
        }
    }

    /**
     * Audio type stored with the file. The default matters: browsers refuse to play
     * media served as application/octet-stream, and an unparseable type would make
     * the whole response fail.
     */
    private fun audioTypeOrDefault(type: String?): MediaType =
        type?.let { runCatching { MediaType.parseMediaType(it) }.getOrNull() }
            ?: APPLICATION_OCTET_STREAM

    @PutMapping(ENTRY_ID_PATH)
    fun update(@EntryExists @PathVariable entryId: Long,
        @Validated(OnUpdate::class) @RequestBody entryDto: KashubianEntryDto,
        auditingInformation: AuditingInformation): ResponseDto {
        logger.info("Entry id: $entryId updating with payload: $entryDto")
        return transactionSupport.executeInTransaction {
            val draft = kashubianMapper.toDraft(entryDto)
            // D11 again, asked before the write for the same reason as at a create: an answer
            // naming a sense this write is only now making, or the sense the editor is standing in,
            // is not a question (SenseAlreadyExists). What is worth answering is the other sense
            // these words already match.
            val alreadyStatingIt = senseAlreadyExists.senseIdsAlreadyStatingAt(entryId, draft)
            val updated = updater.update(entryId, draft, auditingInformation)
            eventPublisher.publishEvent(UpdateEntryEvent(entryId, entryDto, updated.senseIds,
                    auditingInformation))
            ResponseDto(updated.entryId, updated.meaningIds, updated.senseIds, alreadyStatingIt)
        }
    }

    @DeleteMapping(ENTRY_ID_PATH)
    @ResponseStatus(NO_CONTENT)
    @PreAuthorize("hasRole('ADMIN')")
    fun delete(@EntryExists @PathVariable entryId: Long,
        auditingInformation: AuditingInformation) {
        logger.info("Entry id: $entryId deleting")
        return transactionSupport.executeInTransaction {
            remover.remove(entryId)
            eventPublisher.publishEvent(DeleteEntryEvent(entryId, auditingInformation))
        }
    }

    @DeleteMapping(FILE_PATH)
    @ResponseStatus(NO_CONTENT)
    @PreAuthorize("hasRole('ADMIN')")
    fun deleteFile(@EntryExists @FileExists @PathVariable entryId: Long,
        auditingInformation: AuditingInformation) {
        logger.info("File entry id: $entryId deleting")
        return transactionSupport.executeInTransaction {
            fileRemover.remove(entryId)
            eventPublisher.publishEvent(DeleteSoundFileEvent(entryId, auditingInformation))
        }
    }

    /**
     * One target word of one sense (TRANSLATION_PLAN.md P7). The entry contract writes an article
     * as a whole, because that is what an editor means; a translation answer is one row of one
     * sense, and writing it as an entry would put that article's paradigms, examples and notes at
     * the mercy of whatever the sender failed to carry back. The sense's id is the address, the
     * key is the unique index `V1_0_20` built, the search key is derived by the application's own
     * rule, and the write is recorded like every other one — with the entries that point at the
     * sense, because a sense is shared (D7) and an answer written on it belongs to all of them.
     *
     * Asking twice for a word the sense already states is not an error: `made` says no row was
     * made, and the log gets nothing, which is what lets a batch be applied again after an
     * interrupted run.
     */
    @PutMapping(SENSE_TRANSLATION_PATH)
    fun addTranslation(@SenseExists @PathVariable senseId: Long,
        @Validated(OnCreate::class) @RequestBody translationDto: TranslationDto,
        auditingInformation: AuditingInformation): SenseTranslationDto {
        logger.info("Sense id: $senseId answering in ${translationDto.language}: ${translationDto.text}")
        return transactionSupport.executeInTransaction {
            val written = senseTranslationWriter.add(senseId, translationDto.language!!,
                    translationDto.text)
            if (written.made) {
                eventPublisher.publishEvent(AddSenseTranslationEvent(senseId, written.entryIds,
                        written.language, written.text, auditingInformation))
            }
            SenseTranslationDto(written.senseId, written.entryIds, written.language, written.text,
                    written.made, written.words)
        }
    }

    /** Taking one target word away again — the pair of the write above, so an answer that was
     *  promoted and then found wrong is undone through the contract rather than by editing the
     *  database. The word is asked for by the code the language is stored under and the exact text,
     *  which is the key the row has. */
    @DeleteMapping(SENSE_TRANSLATION_PATH)
    @ResponseStatus(NO_CONTENT)
    @PreAuthorize("hasRole('ADMIN')")
    fun removeTranslation(@SenseExists @PathVariable senseId: Long,
        @RequestParam("language") languageCode: String, @RequestParam("text") text: String,
        auditingInformation: AuditingInformation) {
        val language = DictionaryTextLanguage.entries.firstOrNull { it.code == languageCode }
            ?: throw ResponseStatusException(BAD_REQUEST,
                    "'$languageCode' is no language a dictionary text can be written in " +
                            "(known: ${DictionaryTextLanguage.entries.map { it.code }})")
        logger.info("Sense id: $senseId stopping the answer in ${language.code}: $text")
        return transactionSupport.executeInTransaction {
            val removed = senseTranslationWriter.remove(senseId, language, text)
            if (removed.made) {
                eventPublisher.publishEvent(RemoveSenseTranslationEvent(senseId, removed.entryIds,
                        language, removed.text, auditingInformation))
            }
        }
    }
}