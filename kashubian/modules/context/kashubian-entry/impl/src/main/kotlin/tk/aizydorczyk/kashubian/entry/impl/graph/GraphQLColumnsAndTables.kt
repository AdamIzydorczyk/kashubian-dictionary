package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Field
import org.jooq.impl.DSL.field
import org.jooq.impl.DSL.select
import org.jooq.impl.DSL.selectCount
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Routines
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.LOCALIZED_TEXT_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition

internal class GraphQLColumnsAndTables {
    companion object {
        /**
         * One language of one text field of one row: `localized_text` has no foreign key (its
         * owner is named, not referenced), so it is read as a correlated subquery rather than a
         * join. That is also what keeps the generated query honest — a request that asks for a
         * note in one language pays for exactly one subquery, and a request that asks for no note
         * pays for none.
         */
        fun localizedText(owner: LocalizedTextOwner, ownerId: Field<Long>,
            field: LocalizedTextField, language: DictionaryTextLanguage) =
            field(select(Tables.LOCALIZED_TEXT.CONTENT)
                    .from(Tables.LOCALIZED_TEXT)
                    .where(Tables.LOCALIZED_TEXT.OWNER_TABLE.eq(owner.table))
                    .and(Tables.LOCALIZED_TEXT.OWNER_ID.eq(ownerId))
                    .and(Tables.LOCALIZED_TEXT.FIELD.eq(field.column))
                    .and(Tables.LOCALIZED_TEXT.LANGUAGE.eq(language.code)))

        /**
         * The four language selections of one text field, as `fieldToColumnRelations` wants them:
         * the graph path of the field (`…​.note`) extended with the `LocalizedText` type and the
         * language's field name, each bound to its subquery under `<alias prefix>_<language>`.
         */
        fun localizedTextRelations(graphPathOfField: String, aliasPrefix: String,
            owner: LocalizedTextOwner, ownerId: Field<Long>,
            field: LocalizedTextField): Map<String, Field<*>> =
            DictionaryTextLanguage.entries.associate { language ->
                "$graphPathOfField$LOCALIZED_TEXT_TYPE_PREFIX.${language.graphName}" to
                        localizedText(owner, ownerId, field, language)
                                .`as`("${aliasPrefix}_${language.code}")
            }

        /** The same fields for `relationsWithJoin`: searching a text says which language of it,
         *  and reaches its owner through the joins that criteria path already needs. Unlike a
         *  selection path, a criteria path is built by walking the criteria expression classes,
         *  so it names the language under the field directly — no type segment between them. */
        fun localizedTextCriteriaRelations(graphPathOfField: String, owner: LocalizedTextOwner,
            ownerId: Field<Long>, field: LocalizedTextField,
            joins: List<JoinTableWithCondition>): List<Pair<String, FieldWithJoins>> =
            DictionaryTextLanguage.entries.map { language ->
                "$graphPathOfField.${language.graphName}" to
                        (localizedText(owner, ownerId, field, language) joinedBy joins)
            }

        fun antonymMeaningEntryId() = antonymMeaningEntryTable().ID.`as`("antonym_meaning_entry_id")
        fun synonymMeaningEntryId() = synonymMeaningEntryTable().ID.`as`("synonym_meaning_entry_id")
        fun meaningEntryId() = meaningEntryTable().ID.`as`("meaning_entry_id")
        fun antonymMeaningId() = antonymMeaningTable().ID.`as`("antonym_meaning_id")
        fun synonymMeaningId() = synonymMeaningTable().ID.`as`("synonym_meaning_id")
        fun antonymId() = antonymTable().ID.`as`("antonym_id")
        fun synonymId() = synonymTable().ID.`as`("synonym_id")
        fun idiomId() = idiomTable().ID.`as`("idiom_id")
        fun exampleId() = exampleTable().ID.`as`("example_id")
        fun quoteId() = quoteTable().ID.`as`("quote_id")
        fun proverbId() = proverbTable().ID.`as`("proverb_id")
        fun translationId() = translationTable().ID.`as`("translation_id")
        fun meaningId() = meaningTable().ID.`as`("meaning_id")
        fun otherEntryId() = otherEntryTable().ID.`as`("other_entry_id")
        fun soundFileId() = soundFileTable().ID.`as`("sound_file_id")
        fun otherId() = otherTable().ID.`as`("other_id")
        fun entryId() = Tables.KASHUBIAN_ENTRY.`as`("entry").ID.`as`("entry_id")
        fun antonymMeaningEntryWord() = antonymMeaningEntryTable().WORD.`as`("antonym_meaning_entry_word")
        fun antonymMeaningEntryNormalizedWord() =
            antonymMeaningEntryTable().WORD.`as`("antonym_meaning_entry_normalized_word")

        fun synonymMeaningEntryWord() = synonymMeaningEntryTable().WORD.`as`("synonym_meaning_entry_word")
        fun synonymMeaningEntryNormalizedWord() =
            synonymMeaningEntryTable().WORD.`as`("synonym_meaning_entry_normalized_word")

        fun meaningEntryWord() = meaningEntryTable().WORD.`as`("meaning_entry_word")
        fun meaningEntryNormalizedWord() = meaningEntryTable().WORD.`as`("meaning_entry_normalized_word")
        fun idiomPhrasalVerb() = idiomTable().IDIOM_.`as`("idiom_idiom")
        fun exampleExample() = exampleTable().EXAMPLE_.`as`("example_example")
        fun quoteQuote() = quoteTable().QUOTE_.`as`("quote_quote")
        fun proverbProverb() = proverbTable().PROVERB_.`as`("proverb_proverb")
        fun translationNormalizedUkrainian() =
            translationTable().NORMALIZED_UKRAINIAN.`as`("translation_normalized_ukrainian")

        fun translationUkrainian() = translationTable().UKRAINIAN.`as`("translation_ukrainian")
        fun translationNormalizedGerman() =
            translationTable().NORMALIZED_GERMAN.`as`("translation_normalized_german")
        fun translationGerman() = translationTable().GERMAN.`as`("translation_german")
        fun translationNormalizedEnglish() =
            translationTable().NORMALIZED_ENGLISH.`as`("translation_normalized_english")
        fun translationEnglish() = translationTable().ENGLISH.`as`("translation_english")
        fun translationPolishNormalizedWord() =
            translationTable().NORMALIZED_POLISH.`as`("translation_normalized_polish")
        fun meaningOrigin() = meaningTable().ORIGIN.`as`("meaning_origin")
        fun translationPolish() = translationTable().POLISH.`as`("translation_polish")
        fun meaningHyponymsWithAlias() =
            field(select(Routines.findHyponyms(meaningTable().ID))).`as`("meaning_hyponyms")
        fun meaningHyperonymsWithAlias() =
            field(select(Routines.findHyperonyms(meaningTable().ID))).`as`("meaning_hyperonyms")
        fun meaningHyponyms() =
            field(select(Routines.findHyponyms(meaningTable().ID)))

        fun meaningHyperonyms() =
            field(select(Routines.findHyperonyms(meaningTable().ID)))

        fun soundFileFileName() = soundFileTable().FILE_NAME.`as`("sound_file_file_name")
        fun soundFileType() = soundFileTable().TYPE.`as`("sound_file_type")
        fun otherEntryWord() = otherEntryTable().WORD.`as`("other_entry_word")
        fun otherEntryNormalizedWord() = otherEntryTable().WORD.`as`("other_entry_normalized_word")
        fun entryDerivativesWithAlias() =
            field(select(Routines.findDerivatives(entryTable().ID))).`as`("entry_derivatives")

        fun entryDerivatives() =
            field(select(Routines.findDerivatives(entryTable().ID)))

        fun entryBasesWithAlias() = field(select(Routines.findBases(entryTable().ID))).`as`("entry_bases")
        fun entryBases() = field(select(Routines.findBases(entryTable().ID)))
        fun meaningsCount() = field(selectCount().from(Tables.MEANING)
            .where(Tables.MEANING.KASHUBIAN_ENTRY_ID.eq(entryTable().ID))).`as`("meanings_count")

        /**
         * The senses a *word* has: every `meaning` of every entry sharing this exact `word`
         * (`wordMeaningsCount`, D9 of HOMOGRAPH_PLAN.md). A correlated count in the style of
         * [localizedText] — never a join, which would multiply the page being paged (F6 of
         * VARIATION_PLAN.md) — and never a client-side sum, because a word's entries can
         * straddle a page boundary: only the database sees all of them.
         */
        fun wordMeaningsCount() = field(selectCount().from(Tables.MEANING)
            .join(Tables.KASHUBIAN_ENTRY)
            .on(Tables.MEANING.KASHUBIAN_ENTRY_ID.eq(Tables.KASHUBIAN_ENTRY.ID))
            .where(Tables.KASHUBIAN_ENTRY.WORD.eq(entryTable().WORD))).`as`("word_meanings_count")

        // the homograph facts of an entry and of its word (D7): the number is a column, the
        // total is the same correlated count over the exact word — the group is the exact
        // spelling, never the normalized form (D2)
        fun homographTotalOf(other: Field<String>, alias: String) =
            field(selectCount().from(Tables.KASHUBIAN_ENTRY)
                    .where(Tables.KASHUBIAN_ENTRY.WORD.eq(other))).`as`("${alias}_homograph_total")

        fun entryHomographNumber() =
            entryTable().HOMOGRAPH_NUMBER.`as`("entry_homograph_number")

        fun entryHomographTotal() = homographTotalOf(entryTable().WORD, "entry")
        fun otherEntryHomographNumber() =
            otherEntryTable().HOMOGRAPH_NUMBER.`as`("other_entry_homograph_number")

        fun otherEntryHomographTotal() = homographTotalOf(otherEntryTable().WORD, "other_entry")
        fun entryBaseHomographNumber() =
            entryBaseTable().HOMOGRAPH_NUMBER.`as`("entry_base_homograph_number")

        fun entryBaseHomographTotal() = homographTotalOf(entryBaseTable().WORD, "entry_base")
        fun meaningEntryHomographNumber() =
            meaningEntryTable().HOMOGRAPH_NUMBER.`as`("meaning_entry_homograph_number")

        fun meaningEntryHomographTotal() = homographTotalOf(meaningEntryTable().WORD, "meaning_entry")
        fun meaningHyperonymEntryHomographNumber() =
            meaningHyperonymEntryTable().HOMOGRAPH_NUMBER.`as`("meaning_hyperonym_entry_homograph_number")

        fun meaningHyperonymEntryHomographTotal() =
            homographTotalOf(meaningHyperonymEntryTable().WORD, "meaning_hyperonym_entry")

        fun synonymMeaningEntryHomographNumber() =
            synonymMeaningEntryTable().HOMOGRAPH_NUMBER.`as`("synonym_meaning_entry_homograph_number")

        fun synonymMeaningEntryHomographTotal() =
            homographTotalOf(synonymMeaningEntryTable().WORD, "synonym_meaning_entry")

        fun antonymMeaningEntryHomographNumber() =
            antonymMeaningEntryTable().HOMOGRAPH_NUMBER.`as`("antonym_meaning_entry_homograph_number")

        fun antonymMeaningEntryHomographTotal() =
            homographTotalOf(antonymMeaningEntryTable().WORD, "antonym_meaning_entry")

        fun entryPartOfSpeechSubType() = entryTable().PART_OF_SPEECH_SUB_TYPE.`as`("entry_part_of_speech_sub_type")
        fun entryPartOfSpeech() = entryTable().PART_OF_SPEECH.`as`("entry_part_of_speech")
        fun entryPriority() = entryTable().PRIORITY.`as`("entry_priority")
        fun entryNormalizedWord() = entryTable().NORMALIZED_WORD.`as`("entry_normalized_word")
        fun entryWord() = entryTable().WORD.`as`("entry_word")
        fun antonymMeaningEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("antonym_meaning_entry")
        fun synonymMeaningEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("synonym_meaning_entry")
        fun meaningEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("meaning_entry")
        fun antonymMeaningTable() = Tables.MEANING.`as`("antonym_meaning")
        fun synonymMeaningTable() = Tables.MEANING.`as`("synonym_meaning")
        fun antonymTable() = Tables.ANTONYM.`as`("antonym")
        fun synonymTable() = Tables.SYNONYM.`as`("synonym")
        fun idiomTable() = Tables.IDIOM.`as`("idiom")
        fun exampleTable() = Tables.EXAMPLE.`as`("example")
        fun quoteTable() = Tables.QUOTE.`as`("quote")
        fun proverbTable() = Tables.PROVERB.`as`("proverb")
        fun translationTable() = Tables.TRANSLATION.`as`("translation")
        fun meaningTable() = Tables.MEANING.`as`("meaning")
        fun soundFileTable() = Tables.SOUND_FILE.`as`("sound_file")
        fun otherEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("other_entry")
        fun otherTable() = Tables.OTHER.`as`("other")
        fun meaningHyperonymEntryId() = meaningHyperonymEntryTable().ID.`as`("meaning_hyperonym_entry_id")
        fun meaningHyperonymEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("meaning_hyperonym_entry")
        fun meaningHyperonymId() = meaningHyperonymTable().ID.`as`("meaning_hyperonym_id")
        fun meaningHyperonymTable() = Tables.MEANING.`as`("meaning_hyperonym")
        fun entryBaseId() = entryBaseTable().ID.`as`("entry_base_id")
        fun entryBaseTable() = Tables.KASHUBIAN_ENTRY.`as`("entry_base")
        fun meaningHyperonymEntryWord() = meaningHyperonymEntryTable().WORD.`as`("meaning_hyperonym_entry_word")
        fun entryBaseWord() = entryBaseTable().WORD.`as`("entry_base_word")
        fun entryBaseNormalizedWord() = entryBaseTable().WORD.`as`("entry_base_normalized_word")
        fun entryTable() = Tables.KASHUBIAN_ENTRY.`as`("entry")
        // the forms of this entry, for the `wordForms` criterion: a form is reached by joining the
        // rows, never by looking inside one value (`V1_0_9__word_form.sql`)
        fun wordFormTable() = Tables.WORD_FORM.`as`("word_form")
        /**
         * A form of one entry, as the read model reads it. Its identity is its slot — there is no
         * id to point at, and a form of an entry *is* addressed by the slot it fills (that is what
         * makes the rows mean something), so the slot is also what keeps a `wordForms` list stable
         * and what the mapper recognizes a row by.
         */
        fun wordFormSlot() = wordFormTable().SLOT.`as`("word_form_slot")
        fun wordFormForm() = wordFormTable().FORM.`as`("word_form_form")
    }
}