package tk.aizydorczyk.kashubian.entry.impl.config

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntryStore
import tk.aizydorczyk.kashubian.persistence.out.entry.store.KashubianEntrySoundFileStore
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryCreator
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryUpdater
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntryRemover
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileDownloader
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileRemover
import tk.aizydorczyk.kashubian.entry.impl.command.KashubianEntrySoundFileUploader

@Configuration
internal class KashubianEntryConfiguration {
    @Bean
    fun kashubianEntryCreator(store: KashubianEntryStore): KashubianEntryCreator =
        KashubianEntryCreator(store)

    @Bean
    fun kashubianEntryUpdater(store: KashubianEntryStore): KashubianEntryUpdater =
        KashubianEntryUpdater(store)

    @Bean
    fun kashubianEntryRemover(store: KashubianEntryStore): KashubianEntryRemover =
        KashubianEntryRemover(store)

    @Bean
    fun kashubianEntrySoundFileDownloader(store: KashubianEntrySoundFileStore): KashubianEntrySoundFileDownloader =
        KashubianEntrySoundFileDownloader(store)

    @Bean
    fun kashubianEntrySoundFileRemover(store: KashubianEntrySoundFileStore): KashubianEntrySoundFileRemover =
        KashubianEntrySoundFileRemover(store)

    @Bean
    fun kashubianEntrySoundFileUploader(store: KashubianEntrySoundFileStore): KashubianEntrySoundFileUploader =
        KashubianEntrySoundFileUploader(store)
}
