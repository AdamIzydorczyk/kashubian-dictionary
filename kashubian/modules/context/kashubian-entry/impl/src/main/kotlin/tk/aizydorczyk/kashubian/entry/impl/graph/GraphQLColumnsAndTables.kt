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
import tk.aizydorczyk.kashubian.shared.on
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition

/**
 * The columns and the aliases the two read models are built from.
 *
 * Since `V1_0_18__sense.sql` there are two things to name here, and the names say which is which:
 * a `sense` is the meaning node — its definition, origin, hypernym edge and every relation hang off
 * it — and a `meaning` is the link an entry holds to it, carrying `position` and nothing else
 * (SENSE_PLAN.md D1). Every fact a reader reads is therefore read from the sense the link points
 * at, and never from the link.
 *
 * A sense is reached one of two ways, and both are stated here so the two read models cannot drift
 * apart: as the row a sense query is rooted at, or as the row an entry's link points at. The
 * columns of a sense are written once, as functions of the alias standing for it.
 */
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

        // ---------------------------------------------------------------- ids of the joined rows

        fun antonymId() = antonymTable().ID.`as`("antonym_id")
        fun antonymSenseId() = antonymSenseTable().ID.`as`("antonym_sense_id")
        fun antonymSenseEntryId() = antonymSenseEntryTable().ID.`as`("antonym_sense_entry_id")
        fun exampleId() = exampleTable().ID.`as`("example_id")
        fun idiomId() = idiomTable().ID.`as`("idiom_id")
        fun meaningId() = meaningTable().ID.`as`("meaning_id")
        fun otherId() = otherTable().ID.`as`("other_id")
        fun proverbId() = proverbTable().ID.`as`("proverb_id")
        fun quoteId() = quoteTable().ID.`as`("quote_id")
        fun senseId() = senseTable().ID.`as`("sense_id")
        fun senseHyperonymId() = senseHyperonymTable().ID.`as`("sense_hyperonym_id")
        fun senseHyperonymEntryId() = senseHyperonymEntryTable().ID.`as`("sense_hyperonym_entry_id")
        fun soundFileId() = soundFileTable().ID.`as`("sound_file_id")
        fun synonymId() = synonymTable().ID.`as`("synonym_id")
        fun synonymSenseId() = synonymSenseTable().ID.`as`("synonym_sense_id")
        fun synonymSenseEntryId() = synonymSenseEntryTable().ID.`as`("synonym_sense_entry_id")
        fun translationId() = translationTable().ID.`as`("translation_id")
        fun entryId() = entryTable().ID.`as`("entry_id")
        fun otherEntryId() = otherEntryTable().ID.`as`("other_entry_id")
        fun entryBaseId() = entryBaseTable().ID.`as`("entry_base_id")

        // ---------------------------------------------------------------- the link's own columns

        /**
         * The sense number a reader is shown (D1). It is also the order `KashubianEntry.meanings`
         * is answered in — `SenseSubtree` does not decide that order, this column does.
         */
        fun meaningPosition() = meaningTable().POSITION.`as`("meaning_position")
        fun meaningSenseId() = meaningTable().SENSE_ID.`as`("meaning_sense_id")

        // ---------------------------------------------------------------- the sense's own columns

        fun senseOrigin() = senseTable().ORIGIN.`as`("sense_origin")
        /** The entries that mean this sense (D11): a correlated count over the links, never a join
         *  — a joined link would multiply the page being paged, and only the database sees all of
         *  them (`wordMeaningsCount` is the same shape for a different question). */
        fun senseUsedByEntries() = field(selectCount().from(Tables.MEANING)
            .where(Tables.MEANING.SENSE_ID.eq(senseTable().ID))).`as`("used_by_entries")
        fun senseHyperonyms() =
            field(select(Routines.findHyperonyms(senseTable().ID))).`as`("sense_hyperonyms")
        fun senseHyponyms() =
            field(select(Routines.findHyponyms(senseTable().ID))).`as`("sense_hyponyms")
        /** The json columns the hierarchy answers with, for a criterion that names a field. */
        fun senseHyperonymsForCriteria() = field(select(Routines.findHyperonyms(senseTable().ID)))
        fun senseHyponymsForCriteria() = field(select(Routines.findHyponyms(senseTable().ID)))

        // ------------------------------------------------------- one translation: one row, one word

        /** The three columns of a `translation` row (D4). The four language columns this used to
         *  answer with are gone, and so is the `string_agg` that composed them: a row *is* one
         *  target word now, so the read model answers rows. */
        fun translationLanguage() = translationTable().LANGUAGE.`as`("translation_language")
        fun translationText() = translationTable().TEXT.`as`("translation_text")
        fun translationNormalizedText() =
            translationTable().NORMALIZED_TEXT.`as`("translation_normalized_text")

        /**
         * The rows of one sense. Not per language: a criterion that names a language says so in
         * its own field (`TranslationCriteriaExpression.language`), which is the column the
         * composite index is keyed on — one alias, one join, one index read.
         */
        fun translationOfSenseJoin() =
            translationTable() on senseTable().ID.eq(translationTable().SENSE_ID)

        // ---------------------------------------------------------------- relation edges to senses

        fun synonymOfSenseJoin() = synonymTable() on senseTable().ID.eq(synonymTable().SENSE_ID)
        fun antonymOfSenseJoin() = antonymTable() on senseTable().ID.eq(antonymTable().SENSE_ID)
        fun proverbOfSenseJoin() = proverbTable() on senseTable().ID.eq(proverbTable().SENSE_ID)
        fun quoteOfSenseJoin() = quoteTable() on senseTable().ID.eq(quoteTable().SENSE_ID)
        fun exampleOfSenseJoin() = exampleTable() on senseTable().ID.eq(exampleTable().SENSE_ID)
        fun idiomOfSenseJoin() = idiomTable() on senseTable().ID.eq(idiomTable().SENSE_ID)
        fun senseHyperonymJoin() =
            senseHyperonymTable() on senseTable().HYPERONYM_ID.eq(senseHyperonymTable().ID)
        fun synonymSenseJoin() =
            synonymSenseTable() on synonymTable().SYNONYM_ID.eq(synonymSenseTable().ID)
        fun antonymSenseJoin() =
            antonymSenseTable() on antonymTable().ANTONYM_ID.eq(antonymSenseTable().ID)

        /**
         * The entry a sense belongs to, through its links: a shared sense is linked by many
         * entries, and a label needs one — the entry of its lowest-positioned link, the same
         * reading `find_hyperonyms` gives. These three helpers state that hop as one
         * self-contained predicate, because a selection path joins exactly one table per
         * collection field.
         *
         * `position`, not id: which entry a chip points at is the entry that lists this sense
         * first, which is the one a reader of the sense would find first.
         */
        fun firstLinkedEntryIdOf(senseId: Field<Long>, linkAliasName: String) =
                select(linkOf(linkAliasName).ENTRY_ID)
                        .from(linkOf(linkAliasName))
                        .where(linkOf(linkAliasName).SENSE_ID.eq(senseId))
                        .orderBy(linkOf(linkAliasName).POSITION)
                        .limit(1)

        private fun linkOf(aliasName: String) = Tables.MEANING.`as`(aliasName)

        /** The word (or normalized word) of the entry a sense belongs to, for criteria that name a
         *  field rather than a join table — the same first-link reading as [firstLinkedEntryIdOf]. */
        fun wordOfFirstLinkedEntry(senseId: Field<Long>, linkAliasName: String): Field<String> =
                wordOfFirstLinkedEntry(Tables.KASHUBIAN_ENTRY.WORD, senseId, linkAliasName)

        fun normalizedWordOfFirstLinkedEntry(senseId: Field<Long>, linkAliasName: String): Field<String> =
                wordOfFirstLinkedEntry(Tables.KASHUBIAN_ENTRY.NORMALIZED_WORD, senseId, linkAliasName)

        private fun wordOfFirstLinkedEntry(column: Field<String>, senseId: Field<Long>,
            linkAliasName: String): Field<String> {
            val link = linkOf(linkAliasName)
            return field(select(column)
                    .from(Tables.KASHUBIAN_ENTRY)
                    .join(link).on(link.ENTRY_ID.eq(Tables.KASHUBIAN_ENTRY.ID))
                    .where(link.SENSE_ID.eq(senseId))
                    .orderBy(link.POSITION)
                    .limit(1))
        }

        // ---------------------------------------------------------------- the entry's own columns

        fun entryWord() = entryTable().WORD.`as`("entry_word")
        fun entryNormalizedWord() = entryTable().NORMALIZED_WORD.`as`("entry_normalized_word")
        fun entryPriority() = entryTable().PRIORITY.`as`("entry_priority")
        fun entryPartOfSpeech() = entryTable().PART_OF_SPEECH.`as`("entry_part_of_speech")
        fun entryPartOfSpeechSubType() = entryTable().PART_OF_SPEECH_SUB_TYPE.`as`("entry_part_of_speech_sub_type")
        fun entryHomographNumber() = entryTable().HOMOGRAPH_NUMBER.`as`("entry_homograph_number")
        fun entryHomographTotal() = homographTotalOf(entryTable().WORD, "entry")
        fun otherEntryWord() = otherEntryTable().WORD.`as`("other_entry_word")
        fun otherEntryHomographNumber() =
            otherEntryTable().HOMOGRAPH_NUMBER.`as`("other_entry_homograph_number")

        fun otherEntryHomographTotal() = homographTotalOf(otherEntryTable().WORD, "other_entry")
        fun entryBaseWord() = entryBaseTable().WORD.`as`("entry_base_word")
        fun entryBaseHomographNumber() =
            entryBaseTable().HOMOGRAPH_NUMBER.`as`("entry_base_homograph_number")

        fun entryBaseHomographTotal() = homographTotalOf(entryBaseTable().WORD, "entry_base")
        fun senseHyperonymEntryWord() =
            senseHyperonymEntryTable().WORD.`as`("sense_hyperonym_entry_word")

        fun senseHyperonymEntryHomographNumber() =
            senseHyperonymEntryTable().HOMOGRAPH_NUMBER.`as`("sense_hyperonym_entry_homograph_number")

        fun senseHyperonymEntryHomographTotal() =
            homographTotalOf(senseHyperonymEntryTable().WORD, "sense_hyperonym_entry")
        fun synonymSenseEntryWord() = synonymSenseEntryTable().WORD.`as`("synonym_sense_entry_word")
        fun synonymSenseEntryHomographNumber() =
            synonymSenseEntryTable().HOMOGRAPH_NUMBER.`as`("synonym_sense_entry_homograph_number")

        fun synonymSenseEntryHomographTotal() =
            homographTotalOf(synonymSenseEntryTable().WORD, "synonym_sense_entry")
        fun antonymSenseEntryWord() = antonymSenseEntryTable().WORD.`as`("antonym_sense_entry_word")
        fun antonymSenseEntryHomographNumber() =
            antonymSenseEntryTable().HOMOGRAPH_NUMBER.`as`("antonym_sense_entry_homograph_number")

        fun antonymSenseEntryHomographTotal() =
            homographTotalOf(antonymSenseEntryTable().WORD, "antonym_sense_entry")

        // the homograph facts of an entry and of its word (D7): the number is a column, the
        // total is a correlated count over the word — and the word is that string ignoring case
        // since D10 (owner ruling 2027-01-02, D69 of TRANSLATION_PLAN.md): a reader who searches
        // a word wants every article of it, `a` and `A` alike; V1_0_89 numbers each case-folded
        // group densely so the number and the total tell one consistent story
        private fun homographTotalOf(other: Field<String>, alias: String) =
            field(selectCount().from(Tables.KASHUBIAN_ENTRY)
                    .where(Tables.KASHUBIAN_ENTRY.WORD.lower().eq(other.lower()))).`as`("${alias}_homograph_total")

        fun soundFileFileName() = soundFileTable().FILE_NAME.`as`("sound_file_file_name")
        fun soundFileType() = soundFileTable().TYPE.`as`("sound_file_type")
        fun idiomPhrasalVerb() = idiomTable().IDIOM_.`as`("idiom_idiom")
        fun exampleExample() = exampleTable().EXAMPLE_.`as`("example_example")
        fun quoteQuote() = quoteTable().QUOTE_.`as`("quote_quote")
        fun proverbProverb() = proverbTable().PROVERB_.`as`("proverb_proverb")
        fun entryDerivativesWithAlias() =
            field(select(Routines.findDerivatives(entryTable().ID))).`as`("entry_derivatives")

        fun entryDerivatives() = field(select(Routines.findDerivatives(entryTable().ID)))
        fun entryBasesWithAlias() =
            field(select(Routines.findBases(entryTable().ID))).`as`("entry_bases")

        fun entryBases() = field(select(Routines.findBases(entryTable().ID)))
        fun meaningsCount() = field(selectCount().from(Tables.MEANING)
            .where(Tables.MEANING.ENTRY_ID.eq(entryTable().ID))).`as`("meanings_count")

        /**
         * The senses a *word* has: every `meaning` link of every entry sharing this word,
         * the word compared ignoring case (D10 of HOMOGRAPH_PLAN.md, the owner ruling of
         * 2027-01-02 — `a` the conjunction and `A` the note are one word to the reader who
         * searched it). A correlated count in the style of
         * [localizedText] — never a join, which would multiply the page being paged (F6 of
         * VARIATION_PLAN.md) — and never a client-side sum, because a word's entries can
         * straddle a page boundary: only the database sees all of them.
         */
        fun wordMeaningsCount() = field(selectCount().from(Tables.MEANING)
            .join(Tables.KASHUBIAN_ENTRY)
            .on(Tables.MEANING.ENTRY_ID.eq(Tables.KASHUBIAN_ENTRY.ID))
            .where(Tables.KASHUBIAN_ENTRY.WORD.lower().eq(entryTable().WORD.lower()))).`as`("word_meanings_count")

        // --------------------------------------------------------------------------- the tables

        fun antonymTable() = Tables.ANTONYM.`as`("antonym")
        // the target of an antonym is a sense (V1_0_18 re-pointed the edge); the graph names the
        // alias for what it reads, not for the row that links to it
        fun antonymSenseTable() = Tables.SENSE.`as`("antonym_sense")
        fun antonymSenseEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("antonym_sense_entry")
        fun exampleTable() = Tables.EXAMPLE.`as`("example")
        fun idiomTable() = Tables.IDIOM.`as`("idiom")
        fun meaningTable() = Tables.MEANING.`as`("meaning")
        fun otherEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("other_entry")
        fun otherTable() = Tables.OTHER.`as`("other")
        fun proverbTable() = Tables.PROVERB.`as`("proverb")
        fun quoteTable() = Tables.QUOTE.`as`("quote")
        // the sense this query is about: the row a sense query is rooted at, or the row an entry's
        // link points at. One query reads one sense node, so one name serves both.
        fun senseTable() = Tables.SENSE.`as`("sense")
        fun senseHyperonymTable() = Tables.SENSE.`as`("sense_hyperonym")
        fun senseHyperonymEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("sense_hyperonym_entry")
        fun soundFileTable() = Tables.SOUND_FILE.`as`("sound_file")
        fun synonymTable() = Tables.SYNONYM.`as`("synonym")
        fun synonymSenseTable() = Tables.SENSE.`as`("synonym_sense")
        fun synonymSenseEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("synonym_sense_entry")
        fun translationTable() = Tables.TRANSLATION.`as`("translation")
        fun entryTable() = Tables.KASHUBIAN_ENTRY.`as`("entry")
        fun entryBaseTable() = Tables.KASHUBIAN_ENTRY.`as`("entry_base")

        /**
         * The conditions reaching an entry through a sense's links, one alias per path so one
         * query never joins the same link alias twice. Used as an `in` predicate rather than a
         * join of the link itself: a selection path joins exactly one table per collection field,
         * and a shared sense's other entries must not multiply a page.
         */
        fun senseHyperonymEntryJoinCondition() =
            senseHyperonymEntryTable().ID.`in`(
                    firstLinkedEntryIdOf(senseHyperonymTable().ID, "sense_hyperonym_link"))

        fun synonymSenseEntryJoinCondition() =
            synonymSenseEntryTable().ID.`in`(
                    firstLinkedEntryIdOf(synonymSenseTable().ID, "synonym_sense_link"))

        fun antonymSenseEntryJoinCondition() =
            antonymSenseEntryTable().ID.`in`(
                    firstLinkedEntryIdOf(antonymSenseTable().ID, "antonym_sense_link"))

        /**
         * The entries that link the sense a query is about, for a criterion about the words that
         * mean it: joined over the links, because "linked by some entry matching this" is what the
         * criterion asks — a sense a noun and a verb both mean matches either search, and that is
         * the truth about it, not a gap in the search.
         *
         * Not the first-link predicate the selections use to *label* a sense: labelling needs one
         * entry, searching does not.
         */
        fun senseLinkTable() = Tables.MEANING.`as`("sense_link")
        fun senseLinkedEntryTable() = Tables.KASHUBIAN_ENTRY.`as`("sense_linked_entry")
        fun senseLinkedEntryJoins() = listOf(
                senseLinkTable() on senseTable().ID.eq(senseLinkTable().SENSE_ID),
                senseLinkedEntryTable() on senseLinkTable().ENTRY_ID.eq(senseLinkedEntryTable().ID))

        /** The forms of this entry, for the `wordForms` criterion: a form is reached by joining the
         *  rows, never by looking inside one value (`V1_0_9__word_form.sql`). */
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
