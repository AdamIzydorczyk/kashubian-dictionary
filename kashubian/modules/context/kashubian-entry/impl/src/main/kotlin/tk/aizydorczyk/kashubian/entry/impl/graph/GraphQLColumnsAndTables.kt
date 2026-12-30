package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Field
import org.jooq.impl.DSL.field
import org.jooq.impl.DSL.inline
import org.jooq.impl.DSL.select
import org.jooq.impl.DSL.selectCount
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Routines
import tk.aizydorczyk.kashubian.persistence.out.entitysearch.Tables
import tk.aizydorczyk.kashubian.persistence.out.entry.values.DictionaryTextLanguage
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.LOCALIZED_TEXT_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.on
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
        // `translationId()` is below with the other reads of the new shape: a translation's id is
        // its sense's id, and there is no `translation.id` column to answer with any more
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
        /**
         * One language of one sense's translations, read as the single string the `Translation`
         * type answers with: the rows of that language (`V1_0_20__translation_rows.sql` — one row
         * per target word) composed in the order the corpus wrote them.
         *
         * A correlated subquery and never a join, for the reason [localizedText] and
         * [originOfMeaning] give: a sense has several rows per language now, so a joined
         * `translation` would name a paged row once per word — and a request that names no
         * translation pays for nothing. `order by id` is what makes the composed string stable:
         * the row order is the order the words were written in.
         *
         * This is how P3 reads the new shape without changing a contract. P5 answers these fields
         * with the rows themselves.
         */
        private fun composed(column: Field<String>) =
                field("string_agg({0}, {1} order by {2})", String::class.java,
                        column, inline(", "), Tables.TRANSLATION.ID)

        private fun translationOf(column: Field<String>, language: DictionaryTextLanguage) =
            field(select(composed(column))
                    .from(Tables.TRANSLATION)
                    .where(Tables.TRANSLATION.SENSE_ID.eq(meaningTable().SENSE_ID))
                    .and(Tables.TRANSLATION.LANGUAGE.eq(language.code)))

        /**
         * A translation's id is its sense's id — what the graph has always answered with. Read
         * through the rows rather than as a constant, so that a sense no translation row speaks
         * for has no `translation` node at all, which is what the joined shape answered.
         */
        fun translationId() =
            field(select(Tables.TRANSLATION.SENSE_ID)
                    .from(Tables.TRANSLATION)
                    .where(Tables.TRANSLATION.SENSE_ID.eq(meaningTable().SENSE_ID))
                    .limit(1)).`as`("translation_id")

        /**
         * The rows of one language, under an alias named for that language: a criterion asks
         * whether *any* of the words a sense gives in one language matches, which is a join over
         * the rows of that language, and a query naming Polish and German at once must not join
         * one alias twice. The language belongs in the join condition, not in the criterion:
         * `TranslationCriteriaExpression` names a field, and which field it names says which
         * language it is about.
         */
        fun translationLanguageTable(language: DictionaryTextLanguage) =
            Tables.TRANSLATION.`as`("translation_${language.code}")

        fun translationLanguageJoin(language: DictionaryTextLanguage) =
            translationLanguageTable(language) on
                    meaningTable().SENSE_ID.eq(translationLanguageTable(language).SENSE_ID)
                            .and(translationLanguageTable(language).LANGUAGE.eq(language.code))

        fun translationNormalizedUkrainian() =
            translationOf(Tables.TRANSLATION.NORMALIZED_TEXT, DictionaryTextLanguage.UKRAINIAN)
                    .`as`("translation_normalized_ukrainian")

        fun translationUkrainian() =
            translationOf(Tables.TRANSLATION.TEXT, DictionaryTextLanguage.UKRAINIAN)
                    .`as`("translation_ukrainian")

        fun translationNormalizedGerman() =
            translationOf(Tables.TRANSLATION.NORMALIZED_TEXT, DictionaryTextLanguage.GERMAN)
                    .`as`("translation_normalized_german")

        fun translationGerman() =
            translationOf(Tables.TRANSLATION.TEXT, DictionaryTextLanguage.GERMAN)
                    .`as`("translation_german")

        fun translationNormalizedEnglish() =
            translationOf(Tables.TRANSLATION.NORMALIZED_TEXT, DictionaryTextLanguage.ENGLISH)
                    .`as`("translation_normalized_english")

        fun translationEnglish() =
            translationOf(Tables.TRANSLATION.TEXT, DictionaryTextLanguage.ENGLISH)
                    .`as`("translation_english")

        fun translationPolishNormalizedWord() =
            translationOf(Tables.TRANSLATION.NORMALIZED_TEXT, DictionaryTextLanguage.POLISH)
                    .`as`("translation_normalized_polish")
        /** A meaning's origin is a fact of its sense (V1_0_18): read as one correlated subquery
         *  through the link — the same no-join shape [localizedText] uses, so a request that
         *  names no `origin` pays for nothing and a joined list is never multiplied by it. */
        fun meaningOrigin() = originOfMeaning().`as`("meaning_origin")
        fun translationPolish() =
            translationOf(Tables.TRANSLATION.TEXT, DictionaryTextLanguage.POLISH)
                    .`as`("translation_polish")
        fun meaningHyponymsWithAlias() =
            field(select(Routines.findHyponyms(meaningTable().SENSE_ID))).`as`("meaning_hyponyms")
        fun meaningHyperonymsWithAlias() =
            field(select(Routines.findHyperonyms(meaningTable().SENSE_ID))).`as`("meaning_hyperonyms")
        fun meaningHyponyms() =
            field(select(Routines.findHyponyms(meaningTable().SENSE_ID)))

        fun meaningHyperonyms() =
            field(select(Routines.findHyperonyms(meaningTable().SENSE_ID)))

        /** The hypernym id of the meaning read under the `meaning` alias: its sense's edge. */
        fun meaningHyperonymIdOfMeaning() =
            field(select(Tables.SENSE.HYPERONYM_ID)
                    .from(Tables.SENSE)
                    .where(Tables.SENSE.ID.eq(meaningTable().SENSE_ID)))

        /** The etymology of the meaning read under the `meaning` alias. */
        fun originOfMeaning() =
            field(select(Tables.SENSE.ORIGIN)
                    .from(Tables.SENSE)
                    .where(Tables.SENSE.ID.eq(meaningTable().SENSE_ID)))

        /**
         * The condition that reaches the hypernym *sense* of the meaning read under the
         * `meaning` alias, as one self-contained predicate: a selection path joins exactly one
         * table (one `fieldToJoinRelations` entry per collection field), so the hop through the
         * base sense is stated inside the condition instead of as a join of its own.
         */
        fun hyperonymSenseJoinCondition() =
            meaningHyperonymTable().ID.`in`(
                    select(Tables.SENSE.HYPERONYM_ID)
                            .from(Tables.SENSE)
                            .where(Tables.SENSE.ID.eq(meaningTable().SENSE_ID)))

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
            .where(Tables.MEANING.ENTRY_ID.eq(entryTable().ID))).`as`("meanings_count")

        /**
         * The senses a *word* has: every `meaning` link of every entry sharing this exact `word`
         * (`wordMeaningsCount`, D9 of HOMOGRAPH_PLAN.md). A correlated count in the style of
         * [localizedText] — never a join, which would multiply the page being paged (F6 of
         * VARIATION_PLAN.md) — and never a client-side sum, because a word's entries can
         * straddle a page boundary: only the database sees all of them.
         */
        fun wordMeaningsCount() = field(selectCount().from(Tables.MEANING)
            .join(Tables.KASHUBIAN_ENTRY)
            .on(Tables.MEANING.ENTRY_ID.eq(Tables.KASHUBIAN_ENTRY.ID))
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
        // a synonym's/antonym's target is a sense now (V1_0_18 re-pointed those FKs): the graph
        // still calls the row a meaning, and the alias keeps its name
        fun antonymMeaningTable() = Tables.SENSE.`as`("antonym_meaning")
        fun synonymMeaningTable() = Tables.SENSE.`as`("synonym_meaning")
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
        // the hypernym of a meaning is a sense (V1_0_18 moved the edge); the graph type stays
        // `MeaningSimplified`, and its id is the paired id the whole contract still addresses
        fun meaningHyperonymTable() = Tables.SENSE.`as`("meaning_hyperonym")
        // the conditions reaching an entry through a shared sense, one alias per path so one
        // query never joins the same link alias twice
        fun meaningHyperonymEntryJoinCondition() =
            meaningHyperonymEntryTable().ID.`in`(
                    senseEntryIdOf(Tables.SENSE.`as`("meaning_hyperonym").ID, "meaning_hyperonym_link"))

        fun synonymMeaningEntryJoinCondition() =
            synonymMeaningEntryTable().ID.`in`(
                    senseEntryIdOf(synonymMeaningTable().ID, "synonym_meaning_link"))

        fun antonymMeaningEntryJoinCondition() =
            antonymMeaningEntryTable().ID.`in`(
                    senseEntryIdOf(antonymMeaningTable().ID, "antonym_meaning_link"))

        /**
         * The entry a sense belongs to, through its links: a shared sense is linked by many
         * entries, and the graph names one — the entry of its first link, the same reading the
         * `find_hyperonyms` function gives (V1_0_18); the shared-sense display is a P5/P6
         * question. These three helpers state that hop as one self-contained predicate, because
         * a selection path joins exactly one table per collection field.
         */
        fun senseEntryIdOf(senseId: Field<Long>, linkAliasName: String) =
                select(linkOf(linkAliasName).ENTRY_ID)
                        .from(linkOf(linkAliasName))
                        .where(linkOf(linkAliasName).SENSE_ID.eq(senseId))
                        .orderBy(linkOf(linkAliasName).ID)
                        .limit(1)

        private fun linkOf(aliasName: String) = Tables.MEANING.`as`(aliasName)

        /** The word (or normalized word) of the entry a sense belongs to, for criteria that name
         *  a field rather than a join table — the same first-link reading as [senseEntryIdOf]. */
        fun wordOfSenseEntry(senseId: Field<Long>, linkAliasName: String): Field<String> =
                wordOfSenseEntry(Tables.KASHUBIAN_ENTRY.WORD, senseId, linkAliasName)

        fun normalizedWordOfSenseEntry(senseId: Field<Long>, linkAliasName: String): Field<String> =
                wordOfSenseEntry(Tables.KASHUBIAN_ENTRY.NORMALIZED_WORD, senseId, linkAliasName)

        private fun wordOfSenseEntry(column: Field<String>, senseId: Field<Long>,
            linkAliasName: String): Field<String> {
            val link = linkOf(linkAliasName)
            return field(select(column)
                    .from(Tables.KASHUBIAN_ENTRY)
                    .join(link).on(link.ENTRY_ID.eq(Tables.KASHUBIAN_ENTRY.ID))
                    .where(link.SENSE_ID.eq(senseId))
                    .orderBy(link.ID)
                    .limit(1))
        }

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
