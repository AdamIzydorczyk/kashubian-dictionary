package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.QueryPart
import tk.aizydorczyk.kashubian.shared.fieldPath
import tk.aizydorczyk.kashubian.shared.fieldWithJoins
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.on
import org.jooq.Field
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextCriteriaRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextRelations
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.DEFINITION
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.NOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.ANTONYM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.EXAMPLE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.IDIOM
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.MEANING
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.OTHER
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.PROVERB
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.QUOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.SYNONYM
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymMeaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.antonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBases
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBasesWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryDerivatives
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryDerivativesWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryNormalizedWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryPartOfSpeech
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryPartOfSpeechSubType
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryPriority
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleExample
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormForm
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormSlot
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.exampleTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomPhrasalVerb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.idiomTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyperonymsWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyponyms
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningHyponymsWithAlias
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningOrigin
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningsCount
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbProverb
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.proverbTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteQuote
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.quoteTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileFileName
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileType
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymMeaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.synonymTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationEnglish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationGerman
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedEnglish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedGerman
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationNormalizedUkrainian
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationPolish
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationPolishNormalizedWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordMeaningsCount
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.translationUkrainian
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormTable
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ANTONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.BASES_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.BASE_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.DEFINITION_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.DERIVATIVES_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ENGLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.EXAMPLE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.FILE_NAME
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.GERMAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPERONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_NUMBER_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_TOTAL_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HYPONYMS_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.IDIOM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ID_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANINGS_COUNT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANINGS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANING_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANING_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_ENGLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_FORM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_GERMAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_POLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_UKRAINIAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ORIGIN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHERS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHER_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHER_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PART_OF_SPEECH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PART_OF_SPEECH_SUB_TYPE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.POLISH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PRIORITY_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERBS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PROVERB_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.QUOTE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SELECT_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SOUND_FILE_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SOUND_FILE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SYNONYM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TRANSLATION_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TYPE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.UKRAINIAN_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_MEANINGS_COUNT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FORMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FORM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SLOT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.FORM_FIELD
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition


object KashubianEntryQueryRelations {
    internal val FIND_ALL_FIELD_TO_JOIN_RELATIONS = mapOf(
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE" to
                    Triple(otherTable(),
                            entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                            otherId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$SOUND_FILE_NODE" to
                    Triple(soundFileTable(),
                            entryTable().ID.eq(soundFileTable().KASHUBIAN_ENTRY_ID),
                            soundFileId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE" to
                    Triple(otherEntryTable(),
                            otherTable().OTHER_ID.eq(otherEntryTable().ID),
                            otherEntryId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASE_NODE" to
                    Triple(entryBaseTable(),
                            entryTable().BASE_ID.eq(entryBaseTable().ID),
                            entryBaseId()),
            // the forms this entry holds: one row each (`word_form`), addressed by their slot
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$WORD_FORMS_NODE" to
                    Triple(wordFormTable(),
                            entryTable().ID.eq(wordFormTable().KASHUBIAN_ENTRY_ID),
                            wordFormSlot()),
            // the slots of a paradigm are not joined here: they are a property of the part of speech,
            // not of the entry, and joining them to the forms multiplies two to-many relations —
            // `findFormSlots` answers them once instead (VARIATION_PLAN.md §4, P3's measurement)
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE" to
                    Triple(meaningTable(),
                            entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                            meaningId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE" to
                    Triple(translationTable(),
                            meaningTable().ID.eq(translationTable().MEANING_ID),
                            translationId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE" to
                    Triple(meaningHyperonymTable(),
                            meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID),
                            meaningHyperonymId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(meaningHyperonymEntryTable(),
                            meaningHyperonymTable().KASHUBIAN_ENTRY_ID.eq(meaningHyperonymEntryTable().ID),
                            meaningHyperonymEntryId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$PROVERBS_NODE" to
                    Triple(proverbTable(),
                            meaningTable().ID.eq(proverbTable().MEANING_ID),
                            proverbId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$QUOTES_NODE" to
                    Triple(quoteTable(),
                            meaningTable().ID.eq(quoteTable().MEANING_ID),
                            quoteId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$EXAMPLES_NODE" to
                    Triple(exampleTable(),
                            meaningTable().ID.eq(exampleTable().MEANING_ID),
                            exampleId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$IDIOMS_NODE" to
                    Triple(idiomTable(),
                            meaningTable().ID.eq(idiomTable().MEANING_ID),
                            idiomId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE" to
                    Triple(synonymTable(),
                            meaningTable().ID.eq(synonymTable().MEANING_ID),
                            synonymId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE" to
                    Triple(antonymTable(),
                            meaningTable().ID.eq(antonymTable().MEANING_ID),
                            antonymId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE" to
                    Triple(synonymMeaningTable(),
                            synonymTable().SYNONYM_ID.eq(synonymMeaningTable().ID),
                            synonymMeaningId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE" to
                    Triple(antonymMeaningTable(),
                            antonymTable().ANTONYM_ID.eq(antonymMeaningTable().ID),
                            antonymMeaningId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(synonymMeaningEntryTable(),
                            synonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(synonymMeaningEntryTable().ID),
                            synonymMeaningEntryId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(antonymMeaningEntryTable(),
                            antonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(antonymMeaningEntryTable().ID),
                            antonymMeaningEntryId()),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE" to
                    Triple(meaningEntryTable(),
                            meaningTable().KASHUBIAN_ENTRY_ID.eq(meaningEntryTable().ID),
                            meaningEntryId())
    )
    internal val FIND_ONE_FIELD_TO_JOIN_RELATIONS = FIND_ALL_FIELD_TO_JOIN_RELATIONS.mapKeys {
        it.key.removePrefix("$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }
    internal val FIND_ALL_FIELD_TO_COLUMN_RELATIONS = mapOf(
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$ID_FIELD" to
                    entryId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$WORD_FIELD" to
                    entryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$NORMALIZED_WORD_FIELD" to
                    entryNormalizedWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    entryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    entryHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$WORD_MEANINGS_COUNT_FIELD" to
                    wordMeaningsCount(),
            // no `variation` column: the paradigm is `wordForms` below, and composing it back into one
            // JSON object was the contract of P1-P3 only (VARIATION_PLAN.md D7, retired in P4)
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$PRIORITY_FIELD" to
                    entryPriority(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$PART_OF_SPEECH_FIELD" to
                    entryPartOfSpeech(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$PART_OF_SPEECH_SUB_TYPE_FIELD" to
                    entryPartOfSpeechSubType(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_COUNT_FIELD" to
                    meaningsCount(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    entryBaseId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$WORD_FORMS_NODE$WORD_FORM_TYPE_PREFIX$SLOT_FIELD" to
                    wordFormSlot(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$WORD_FORMS_NODE$WORD_FORM_TYPE_PREFIX$FORM_FIELD" to
                    wordFormForm(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    entryBaseWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    entryBaseHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    entryBaseHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$BASES_FIELD" to
                    entryBasesWithAlias(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$DERIVATIVES_FIELD" to
                    entryDerivativesWithAlias(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$ID_FIELD" to
                    otherId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    otherEntryId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    otherEntryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    otherEntryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    otherEntryHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$ID_FIELD" to
                    soundFileId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$TYPE_FIELD" to
                    soundFileType(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$FILE_NAME" to
                    soundFileFileName(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ID_FIELD" to
                    meaningId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ORIGIN_FIELD" to
                    meaningOrigin(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    meaningHyperonymId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    meaningHyperonymEntryId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    meaningHyperonymEntryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    meaningHyperonymEntryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    meaningHyperonymEntryHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPERONYMS_FIELD" to
                    meaningHyperonymsWithAlias(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$HYPONYMS_FIELD" to
                    meaningHyponymsWithAlias(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$ID_FIELD" to
                    translationId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$POLISH_FIELD" to
                    translationPolish(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_POLISH_FIELD" to
                    translationPolishNormalizedWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$ENGLISH_FIELD" to
                    translationEnglish(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_ENGLISH_FIELD" to
                    translationNormalizedEnglish(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$GERMAN_FIELD" to
                    translationGerman(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_GERMAN_FIELD" to
                    translationNormalizedGerman(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$UKRAINIAN_FIELD" to
                    translationUkrainian(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$TRANSLATION_NODE$TRANSLATION_TYPE_PREFIX$NORMALIZED_UKRAINIAN_FIELD" to
                    translationNormalizedUkrainian(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$PROVERBS_NODE$PROVERB_TYPE_PREFIX$ID_FIELD" to
                    proverbId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$PROVERBS_NODE$PROVERB_TYPE_PREFIX$PROVERB_FIELD" to
                    proverbProverb(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$QUOTES_NODE$QUOTE_TYPE_PREFIX$ID_FIELD" to
                    quoteId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$QUOTES_NODE$QUOTE_TYPE_PREFIX$QUOTE_FIELD" to
                    quoteQuote(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$ID_FIELD" to
                    exampleId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$EXAMPLE_FIELD" to
                    exampleExample(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$IDIOMS_NODE$IDIOM_TYPE_PREFIX$ID_FIELD" to
                    idiomId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$IDIOMS_NODE$IDIOM_TYPE_PREFIX$IDIOM_FIELD" to
                    idiomPhrasalVerb(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$ID_FIELD" to
                    synonymId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ID_FIELD" to
                    antonymId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymMeaningId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymMeaningId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    synonymMeaningEntryId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    synonymMeaningEntryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    synonymMeaningEntryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    synonymMeaningEntryHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    antonymMeaningEntryId(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    antonymMeaningEntryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    antonymMeaningEntryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    antonymMeaningEntryHomographTotal(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    meaningEntryWord(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    meaningEntryHomographNumber(),
            "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX$MEANINGS_NODE$MEANING_TYPE_PREFIX$KASHUBIAN_ENTRY_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    meaningEntryHomographTotal(),
    ) + localizedTextColumns()

    internal val FIND_ONE_FIELD_TO_COLUMN_RELATIONS = FIND_ALL_FIELD_TO_COLUMN_RELATIONS.mapKeys {
        it.key.removePrefix("$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    private val CRITERIA_FIELDS: List<Pair<String, FieldWithJoins>> =
        listOf(
                "$SELECT_PREFIX$ID_FIELD" to (entryTable().ID joinedBy emptyList()),
                "$SELECT_PREFIX$WORD_FIELD" to (entryTable().WORD joinedBy emptyList()),
                // no `variation` criterion: the one query surface of the blob (`BY_JSON`
                // containment) has no consumer anywhere, and a paradigm is rows now - a form is
                // reached by the row that holds it, below. The `bases`/`derivatives` jsonb columns
                // are a different thing and keep their `.BY_JSON`.
                "$SELECT_PREFIX$WORD_FORMS_NODE$NORMALIZED_FORM_FIELD" to (wordFormTable().NORMALIZED_FORM joinedBy
                        listOf(wordFormTable() on entryTable().ID.eq(wordFormTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$BASES_FIELD" to (entryBases() joinedBy emptyList()),
                "$SELECT_PREFIX$DERIVATIVES_FIELD" to (entryDerivatives() joinedBy emptyList()),
                "$SELECT_PREFIX$NORMALIZED_WORD_FIELD" to (entryTable().NORMALIZED_WORD joinedBy emptyList()),
                "$SELECT_PREFIX$PRIORITY_FIELD" to (entryTable().PRIORITY joinedBy emptyList()),
                "$SELECT_PREFIX$SOUND_FILE_NODE$ID_FIELD" to (soundFileTable().ID joinedBy emptyList()),
                "$SELECT_PREFIX$SOUND_FILE_NODE$TYPE_FIELD" to (soundFileTable().TYPE joinedBy emptyList()),
                "$SELECT_PREFIX$SOUND_FILE_NODE$FILE_NAME" to (soundFileTable().FILE_NAME joinedBy emptyList()),
                "$SELECT_PREFIX$BASE_NODE$ID_FIELD" to (entryBaseTable().ID joinedBy listOf(entryBaseTable() on entryTable().BASE_ID.eq(
                        entryBaseTable().ID))),
                "$SELECT_PREFIX$BASE_NODE$WORD_FIELD" to (entryBaseTable().WORD joinedBy listOf(entryBaseTable() on entryTable().BASE_ID.eq(
                        entryBaseTable().ID))),
                "$SELECT_PREFIX$OTHERS_NODE$ID_FIELD" to (
                        otherTable().ID joinedBy
                                listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$ID_FIELD" to (otherEntryTable().ID joinedBy
                        listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                                otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
                "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$WORD_FIELD" to (otherEntryTable().WORD joinedBy
                        listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                                otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
                "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$NORMALIZED_WORD_FIELD" to (otherEntryTable().NORMALIZED_WORD joinedBy
                        listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                                otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ID_FIELD" to (meaningTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ORIGIN_FIELD" to (meaningTable().ORIGIN joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPERONYM_NODE$ID_FIELD" to (meaningHyperonymTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningHyperonymTable() on meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to (meaningHyperonymEntryTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningHyperonymTable() on meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID),
                                meaningHyperonymEntryTable() on meaningHyperonymTable().KASHUBIAN_ENTRY_ID.eq(
                                        meaningHyperonymEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to (meaningHyperonymEntryTable().WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningHyperonymTable() on meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID),
                                meaningHyperonymEntryTable() on meaningHyperonymTable().KASHUBIAN_ENTRY_ID.eq(
                                        meaningHyperonymEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPERONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to (meaningHyperonymEntryTable().NORMALIZED_WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningHyperonymTable() on meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID),
                                meaningHyperonymEntryTable() on meaningHyperonymTable().KASHUBIAN_ENTRY_ID.eq(
                                        meaningHyperonymEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPERONYMS_FIELD" to (meaningHyperonyms() joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$HYPONYMS_FIELD" to (meaningHyponyms() joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$ID_FIELD" to (synonymTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$SYNONYM_NODE$ID_FIELD" to (synonymMeaningTable() joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID),
                                synonymMeaningTable() on synonymTable().MEANING_ID.eq(synonymMeaningTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to (synonymMeaningEntryTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID),
                                synonymMeaningTable() on synonymTable().MEANING_ID.eq(synonymMeaningTable().ID),
                                synonymMeaningEntryTable() on synonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        synonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to (synonymMeaningEntryTable().WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID),
                                synonymMeaningTable() on synonymTable().MEANING_ID.eq(synonymMeaningTable().ID),
                                synonymMeaningEntryTable() on synonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        synonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$SYNONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to (synonymMeaningEntryTable().NORMALIZED_WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID),
                                synonymMeaningTable() on synonymTable().MEANING_ID.eq(synonymMeaningTable().ID),
                                synonymMeaningEntryTable() on synonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        synonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$PROVERBS_NODE$ID_FIELD" to (proverbTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                proverbTable() on meaningTable().ID.eq(proverbTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$PROVERBS_NODE$PROVERB_FIELD" to (proverbTable().PROVERB_ joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                proverbTable() on meaningTable().ID.eq(proverbTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$ID_FIELD" to (translationTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$POLISH_FIELD" to (translationTable().POLISH joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$NORMALIZED_POLISH_FIELD" to (translationTable().NORMALIZED_POLISH joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$ENGLISH_FIELD" to (translationTable().ENGLISH joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$NORMALIZED_ENGLISH_FIELD" to (translationTable().NORMALIZED_ENGLISH joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$GERMAN_FIELD" to (translationTable().GERMAN joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$NORMALIZED_GERMAN_FIELD" to (translationTable().NORMALIZED_GERMAN joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$UKRAINIAN_FIELD" to (translationTable().UKRAINIAN joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$TRANSLATION_NODE$NORMALIZED_UKRAINIAN_FIELD" to (translationTable().NORMALIZED_UKRAINIAN joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                translationTable() on meaningTable().ID.eq(translationTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$QUOTES_NODE$ID_FIELD" to (quoteTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                quoteTable() on meaningTable().ID.eq(quoteTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$QUOTES_NODE$QUOTE_FIELD" to (quoteTable().QUOTE_ joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                quoteTable() on meaningTable().ID.eq(quoteTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ID_FIELD" to (antonymTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ANTONYM_NODE$ID_FIELD" to (antonymMeaningTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID),
                                antonymMeaningTable() on antonymTable().MEANING_ID.eq(antonymMeaningTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to (antonymMeaningEntryTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID),
                                antonymMeaningTable() on antonymTable().MEANING_ID.eq(antonymMeaningTable().ID),
                                antonymMeaningEntryTable() on antonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        antonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to (antonymMeaningEntryTable().WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID),
                                antonymMeaningTable() on antonymTable().MEANING_ID.eq(antonymMeaningTable().ID),
                                antonymMeaningEntryTable() on antonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        antonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ANTONYM_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to (antonymMeaningEntryTable().NORMALIZED_WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID),
                                antonymMeaningTable() on antonymTable().MEANING_ID.eq(antonymMeaningTable().ID),
                                antonymMeaningEntryTable() on antonymMeaningTable().KASHUBIAN_ENTRY_ID.eq(
                                        antonymMeaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$EXAMPLES_NODE$ID_FIELD" to (exampleTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                exampleTable() on meaningTable().ID.eq(exampleTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$EXAMPLES_NODE$EXAMPLE_FIELD" to (exampleTable().EXAMPLE_ joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                exampleTable() on meaningTable().ID.eq(exampleTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$IDIOMS_NODE$ID_FIELD" to (idiomTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                idiomTable() on meaningTable().ID.eq(idiomTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$IDIOMS_NODE$IDIOM_FIELD" to (idiomTable().IDIOM_ joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                idiomTable() on meaningTable().ID.eq(idiomTable().MEANING_ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to (meaningEntryTable().ID joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningEntryTable() on meaningTable().KASHUBIAN_ENTRY_ID.eq(meaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to (meaningEntryTable().WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningEntryTable() on meaningTable().KASHUBIAN_ENTRY_ID.eq(meaningEntryTable().ID))),
                "$SELECT_PREFIX$MEANINGS_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to (meaningEntryTable().NORMALIZED_WORD joinedBy
                        listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID),
                                meaningEntryTable() on meaningTable().KASHUBIAN_ENTRY_ID.eq(meaningEntryTable().ID)))
        ) + localizedTextCriteriaFields()

    val CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN: Map<String, Pair<QueryPart, List<JoinTableWithCondition>>> =
        CRITERIA_FIELDS.map { criteriaAndField ->
            listOf(".EQ", "._LIKE", ".LIKE", ".BY_NORMALIZED", ".BY_JSON").map {
                criteriaAndField.fieldPath() + it to
                        (criteriaAndField.fieldWithJoins().field to criteriaAndField.fieldWithJoins().joins)
            }
        }.flatten().associate { it.first to it.second }


    /**
     * Every note and definition the entry query can be asked for, as the four language selections
     * of the `LocalizedText` type. One line per text field of the aggregate: the selection path
     * that reaches it, the alias its languages are read under, the row that owns its text.
     *
     * The paths are the ones the map above no longer has — a note stopped being a column, so its
     * single path became four language paths.
     */
    private fun localizedTextColumns(): Map<String, Field<*>> {
        val entry = "$KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX$SELECT_PREFIX$KASHUBIAN_ENTRY_TYPE_PREFIX"
        val meaning = "$entry$MEANINGS_NODE$MEANING_TYPE_PREFIX"
        return localizedTextRelations("$entry$NOTE_FIELD", "entry_note", KASHUBIAN_ENTRY, entryTable().ID, NOTE) +
                localizedTextRelations("$entry$OTHERS_NODE$OTHER_TYPE_PREFIX$NOTE_FIELD", "other_note", OTHER, otherTable().ID, NOTE) +
                localizedTextRelations("$meaning$DEFINITION_FIELD", "meaning_definition", MEANING, meaningTable().ID, DEFINITION) +
                localizedTextRelations("$meaning$HYPERONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "meaning_hyperonym_definition", MEANING, meaningHyperonymTable().ID, DEFINITION) +
                localizedTextRelations("$meaning$PROVERBS_NODE$PROVERB_TYPE_PREFIX$NOTE_FIELD", "proverb_note", PROVERB, proverbTable().ID, NOTE) +
                localizedTextRelations("$meaning$QUOTES_NODE$QUOTE_TYPE_PREFIX$NOTE_FIELD", "quote_note", QUOTE, quoteTable().ID, NOTE) +
                localizedTextRelations("$meaning$EXAMPLES_NODE$EXAMPLE_TYPE_PREFIX$NOTE_FIELD", "example_note", EXAMPLE, exampleTable().ID, NOTE) +
                localizedTextRelations("$meaning$IDIOMS_NODE$IDIOM_TYPE_PREFIX$NOTE_FIELD", "idiom_note", IDIOM, idiomTable().ID, NOTE) +
                localizedTextRelations("$meaning$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$NOTE_FIELD", "synonym_note", SYNONYM, synonymTable().ID, NOTE) +
                localizedTextRelations("$meaning$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$NOTE_FIELD", "antonym_note", ANTONYM, antonymTable().ID, NOTE) +
                localizedTextRelations("$meaning$SYNONYMS_NODE$SYNONYM_TYPE_PREFIX$SYNONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "synonym_meaning_definition", MEANING, synonymMeaningTable().ID, DEFINITION) +
                localizedTextRelations("$meaning$ANTONYMS_NODE$ANTONYM_TYPE_PREFIX$ANTONYM_NODE$MEANING_SIMPLIFIED_TYPE_PREFIX$DEFINITION_FIELD", "antonym_meaning_definition", MEANING, antonymMeaningTable().ID, DEFINITION)
    }

    private fun localizedTextCriteriaFields(): List<Pair<String, FieldWithJoins>> {
        val meaningJoined = listOf(meaningTable() on entryTable().ID.eq(meaningTable().KASHUBIAN_ENTRY_ID))
        val hyperonymJoined = meaningJoined +
                listOf(meaningHyperonymTable() on meaningTable().HYPERONYM_ID.eq(meaningHyperonymTable().ID))
        val synonymJoined = meaningJoined + listOf(synonymTable() on meaningTable().ID.eq(synonymTable().MEANING_ID))
        val antonymJoined = meaningJoined + listOf(antonymTable() on meaningTable().ID.eq(antonymTable().MEANING_ID))
        val otherJoined = listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID))
        return localizedTextCriteriaRelations("$SELECT_PREFIX$NOTE_FIELD", KASHUBIAN_ENTRY, entryTable().ID, NOTE, emptyList()) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$OTHERS_NODE$NOTE_FIELD", OTHER, otherTable().ID, NOTE, otherJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$DEFINITION_FIELD", MEANING, meaningTable().ID, DEFINITION, meaningJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$HYPERONYM_NODE$DEFINITION_FIELD", MEANING, meaningHyperonymTable().ID, DEFINITION, hyperonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$PROVERBS_NODE$NOTE_FIELD", PROVERB, proverbTable().ID, NOTE,
                        meaningJoined + listOf(proverbTable() on meaningTable().ID.eq(proverbTable().MEANING_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$QUOTES_NODE$NOTE_FIELD", QUOTE, quoteTable().ID, NOTE,
                        meaningJoined + listOf(quoteTable() on meaningTable().ID.eq(quoteTable().MEANING_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$EXAMPLES_NODE$NOTE_FIELD", EXAMPLE, exampleTable().ID, NOTE,
                        meaningJoined + listOf(exampleTable() on meaningTable().ID.eq(exampleTable().MEANING_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$IDIOMS_NODE$NOTE_FIELD", IDIOM, idiomTable().ID, NOTE,
                        meaningJoined + listOf(idiomTable() on meaningTable().ID.eq(idiomTable().MEANING_ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$NOTE_FIELD", SYNONYM, synonymTable().ID, NOTE, synonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$NOTE_FIELD", ANTONYM, antonymTable().ID, NOTE, antonymJoined) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$SYNONYMS_NODE$SYNONYM_NODE$DEFINITION_FIELD", MEANING, synonymMeaningTable().ID, DEFINITION,
                        synonymJoined + listOf(synonymMeaningTable() on synonymTable().MEANING_ID.eq(synonymMeaningTable().ID))) +
                localizedTextCriteriaRelations("$SELECT_PREFIX$MEANINGS_NODE$ANTONYMS_NODE$ANTONYM_NODE$DEFINITION_FIELD", MEANING, antonymMeaningTable().ID, DEFINITION,
                        antonymJoined + listOf(antonymMeaningTable() on antonymTable().MEANING_ID.eq(antonymMeaningTable().ID)))
    }

}
