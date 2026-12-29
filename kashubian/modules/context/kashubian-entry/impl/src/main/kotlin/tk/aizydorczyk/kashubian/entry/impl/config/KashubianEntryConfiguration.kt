package tk.aizydorczyk.kashubian.entry.impl.config

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import jakarta.persistence.EntityManager
import tk.aizydorczyk.kashubian.persistence.impl.entry.store.KashubianEntryRepository
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryCreator
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryUpdater
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryRemover
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileDownloader
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileRemover
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileUploader

@Configuration
internal class KashubianEntryConfiguration {
    @Bean
    fun kashubianEntryCreator(entityManager: EntityManager): KashubianEntryCreator =
        KashubianEntryCreator(entityManager)

    @Bean
    fun kashubianEntryUpdater(entityManager: EntityManager): KashubianEntryUpdater =
        KashubianEntryUpdater(entityManager)

    @Bean
    fun kashubianEntryRemover(repository: KashubianEntryRepository): KashubianEntryRemover =
        KashubianEntryRemover(repository::deleteEntryById)

    @Bean
    fun kashubianEntrySoundFileDownloader(repository: KashubianEntryRepository): KashubianEntrySoundFileDownloader =
        KashubianEntrySoundFileDownloader(repository::findSoundFileByEntryId)

    @Bean
    fun kashubianEntrySoundFileRemover(repository: KashubianEntryRepository): KashubianEntrySoundFileRemover =
        KashubianEntrySoundFileRemover(repository::removeSoundFileByEntryId)

    @Bean
    fun kashubianEntrySoundFileUploader(entityManager: EntityManager): KashubianEntrySoundFileUploader =
        KashubianEntrySoundFileUploader(entityManager::merge)
}