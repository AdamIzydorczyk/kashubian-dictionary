package tk.aizydorczyk.kashubian.entry.impl.graph

import org.jooq.Field
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.entryBaseId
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
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextCriteriaRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.localizedTextRelations
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningPosition
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.meaningsCount
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryHomographNumber
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryHomographTotal
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherEntryWord
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.otherTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileFileName
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileId
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.soundFileType
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormForm
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormSlot
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordFormTable
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.wordMeaningsCount
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextField.NOTE
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.KASHUBIAN_ENTRY
import tk.aizydorczyk.kashubian.persistence.out.entry.values.LocalizedTextOwner.OTHER
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.BASES_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.BASE_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.DERIVATIVES_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.FILE_NAME
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.FORM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_NUMBER_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.HOMOGRAPH_TOTAL_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ID_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANINGS_COUNT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANINGS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.MEANING_LINK_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_FORM_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NOTE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHERS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHER_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.OTHER_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PART_OF_SPEECH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PART_OF_SPEECH_SUB_TYPE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.POSITION_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PRIORITY_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSES_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSE_NODE as SENSE_NODE_PATH
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SELECT_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SLOT_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SOUND_FILE_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SOUND_FILE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.TYPE_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FORMS_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FORM_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_MEANINGS_COUNT_FIELD
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.JoinTableWithCondition
import tk.aizydorczyk.kashubian.shared.graph.NodeJoin
import tk.aizydorczyk.kashubian.shared.graph.criteriaRelationsWithJoin
import tk.aizydorczyk.kashubian.shared.joinedBy
import tk.aizydorczyk.kashubian.shared.on

/**
 * The entry query reads an entry and the senses it means. Since `V1_0_18__sense.sql` those are two
 * tables: `meaning` is the link the entry holds (its id and the position the reader counts by), and
 * everything a reader reads about the meaning is on the sense the link points at. So the sense half
 * of this file *is* `SenseSubtree` — the same code the sense query uses, at the path under the link
 * — and what is written here is only what belongs to an entry: its word, its forms, its notes, its
 * base and see-also rows, and the link itself.
 */
object KashubianEntryQueryRelations {
    // the path of each node of this query, as a client's selection names it: the page type, then
    // the field, then the type of what that field answers with
    private val ENTRIES: String = KASHUBIAN_ENTRIES_PAGED_TYPE_PREFIX
    private val ENTRY: String = ENTRIES + SELECT_PREFIX + KASHUBIAN_ENTRY_TYPE_PREFIX
    private val LINK_NODE: String = ENTRY + MEANINGS_NODE + MEANING_LINK_TYPE_PREFIX
    private val SENSE_NODE: String = LINK_NODE + SENSE_NODE_PATH + SENSE_TYPE_PREFIX

    /** The links of an entry, joined as the collection they are. Ordered by `position`, not by id:
     *  the reader's 1./2./3. is what a sense list means, and since the merge renumbers positions
     *  that order is no longer the order the rows were created in (SENSE_PLAN.md D1). */
    private val MEANINGS_JOIN = NodeJoin(meaningTable(),
            entryTable().ID.eq(meaningTable().ENTRY_ID),
            meaningId(),
            meaningTable().POSITION)

    /** The sense one of those links points at. */
    private val SENSE_JOIN = NodeJoin(senseTable(),
            senseTable().ID.eq(meaningTable().SENSE_ID),
            senseId())

    internal val FIND_ALL_FIELD_TO_JOIN_RELATIONS = mapOf(
            "$ENTRY$OTHERS_NODE" to
                    NodeJoin(otherTable(),
                            entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                            otherId()),
            "$ENTRY$SOUND_FILE_NODE" to
                    NodeJoin(soundFileTable(),
                            entryTable().ID.eq(soundFileTable().KASHUBIAN_ENTRY_ID),
                            soundFileId()),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE" to
                    NodeJoin(otherEntryTable(),
                            otherTable().OTHER_ID.eq(otherEntryTable().ID),
                            otherEntryId()),
            "$ENTRY$BASE_NODE" to
                    NodeJoin(entryBaseTable(),
                            entryTable().BASE_ID.eq(entryBaseTable().ID),
                            entryBaseId()),
            // the forms this entry holds: one row each (`word_form`), addressed by their slot
            "$ENTRY$WORD_FORMS_NODE" to
                    NodeJoin(wordFormTable(),
                            entryTable().ID.eq(wordFormTable().KASHUBIAN_ENTRY_ID),
                            wordFormSlot()),
            // the slots of a paradigm are not joined here: they are a property of the part of speech,
            // not of the entry, and joining them to the forms multiplies two to-many relations —
            // `findFormSlots` answers them once instead (VARIATION_PLAN.md §4, P3's measurement)
            "$ENTRY$MEANINGS_NODE" to MEANINGS_JOIN,
            "$ENTRY$MEANINGS_NODE$MEANING_LINK_TYPE_PREFIX$SENSE_NODE_PATH" to SENSE_JOIN,
    ) + SenseSubtree.joinRelations(SENSE_NODE)

    internal val FIND_ONE_FIELD_TO_JOIN_RELATIONS = FIND_ALL_FIELD_TO_JOIN_RELATIONS.mapKeys {
        it.key.removePrefix("$ENTRIES$SELECT_PREFIX/")
    }

    internal val FIND_ALL_FIELD_TO_COLUMN_RELATIONS = mapOf(
            "$ENTRY$ID_FIELD" to entryId(),
            "$ENTRY$WORD_FIELD" to entryWord(),
            "$ENTRY$NORMALIZED_WORD_FIELD" to entryNormalizedWord(),
            "$ENTRY$HOMOGRAPH_NUMBER_FIELD" to entryHomographNumber(),
            "$ENTRY$HOMOGRAPH_TOTAL_FIELD" to entryHomographTotal(),
            "$ENTRY$WORD_MEANINGS_COUNT_FIELD" to wordMeaningsCount(),
            // no `variation` column: the paradigm is `wordForms` below, and composing it back into one
            // JSON object was the contract of P1-P3 only (VARIATION_PLAN.md D7, retired in P4)
            "$ENTRY$PRIORITY_FIELD" to entryPriority(),
            "$ENTRY$PART_OF_SPEECH_FIELD" to entryPartOfSpeech(),
            "$ENTRY$PART_OF_SPEECH_SUB_TYPE_FIELD" to entryPartOfSpeechSubType(),
            "$ENTRY$MEANINGS_COUNT_FIELD" to meaningsCount(),
            "$ENTRY$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to entryBaseId(),
            "$ENTRY$WORD_FORMS_NODE$WORD_FORM_TYPE_PREFIX$SLOT_FIELD" to wordFormSlot(),
            "$ENTRY$WORD_FORMS_NODE$WORD_FORM_TYPE_PREFIX$FORM_FIELD" to wordFormForm(),
            "$ENTRY$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to entryBaseWord(),
            "$ENTRY$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    entryBaseHomographNumber(),
            "$ENTRY$BASE_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    entryBaseHomographTotal(),
            "$ENTRY$BASES_FIELD" to entryBasesWithAlias(),
            "$ENTRY$DERIVATIVES_FIELD" to entryDerivativesWithAlias(),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$ID_FIELD" to otherId(),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$ID_FIELD" to
                    otherEntryId(),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$WORD_FIELD" to
                    otherEntryWord(),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_NUMBER_FIELD" to
                    otherEntryHomographNumber(),
            "$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$OTHER_NODE$KASHUBIAN_ENTRY_SIMPLIFIED_TYPE_PREFIX$HOMOGRAPH_TOTAL_FIELD" to
                    otherEntryHomographTotal(),
            "$ENTRY$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$ID_FIELD" to soundFileId(),
            "$ENTRY$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$TYPE_FIELD" to soundFileType(),
            "$ENTRY$SOUND_FILE_NODE$SOUND_FILE_TYPE_PREFIX$FILE_NAME" to soundFileFileName(),
            "$LINK_NODE$ID_FIELD" to meaningId(),
            "$LINK_NODE$POSITION_FIELD" to meaningPosition(),
    ) + SenseSubtree.columnRelations(SENSE_NODE) + entryNotes()

    internal val FIND_ONE_FIELD_TO_COLUMN_RELATIONS = FIND_ALL_FIELD_TO_COLUMN_RELATIONS.mapKeys {
        it.key.removePrefix("$ENTRIES$SELECT_PREFIX/")
    }

    /** The joins a criterion about a sense needs from the entry side: the entry's link, then the
     *  sense it points at. An entry matches when one of its links reaches a matching sense — which,
     *  since a sense is shared, is not the same statement as "the entry owns a meaning that…". */
    private val REACHING_SENSE: List<JoinTableWithCondition> = listOf(
            meaningTable() on entryTable().ID.eq(meaningTable().ENTRY_ID),
            senseTable() on senseTable().ID.eq(meaningTable().SENSE_ID))

    private val CRITERIA_FIELDS: List<Pair<String, FieldWithJoins>> = listOf(
            "$SELECT_PREFIX$ID_FIELD" to (entryTable().ID joinedBy emptyList()),
            "$SELECT_PREFIX$WORD_FIELD" to (entryTable().WORD joinedBy emptyList()),
            // no `variation` criterion: the one query surface of the blob (`BY_JSON` containment) has
            // no consumer anywhere, and a paradigm is rows now — a form is reached by the row that
            // holds it, below. The `bases`/`derivatives` jsonb columns are a different thing and keep
            // their `.BY_JSON`.
            "$SELECT_PREFIX$WORD_FORMS_NODE$NORMALIZED_FORM_FIELD" to
                    (wordFormTable().NORMALIZED_FORM joinedBy listOf(wordFormTable() on
                            entryTable().ID.eq(wordFormTable().KASHUBIAN_ENTRY_ID))),
            "$SELECT_PREFIX$BASES_FIELD" to (entryBases() joinedBy emptyList()),
            "$SELECT_PREFIX$DERIVATIVES_FIELD" to (entryDerivatives() joinedBy emptyList()),
            "$SELECT_PREFIX$NORMALIZED_WORD_FIELD" to (entryTable().NORMALIZED_WORD joinedBy emptyList()),
            "$SELECT_PREFIX$PRIORITY_FIELD" to (entryTable().PRIORITY joinedBy emptyList()),
            "$SELECT_PREFIX$SOUND_FILE_NODE$ID_FIELD" to (soundFileTable().ID joinedBy emptyList()),
            "$SELECT_PREFIX$SOUND_FILE_NODE$TYPE_FIELD" to (soundFileTable().TYPE joinedBy emptyList()),
            "$SELECT_PREFIX$SOUND_FILE_NODE$FILE_NAME" to (soundFileTable().FILE_NAME joinedBy emptyList()),
            "$SELECT_PREFIX$BASE_NODE$ID_FIELD" to (entryBaseTable().ID joinedBy
                    listOf(entryBaseTable() on entryTable().BASE_ID.eq(entryBaseTable().ID))),
            "$SELECT_PREFIX$BASE_NODE$WORD_FIELD" to (entryBaseTable().WORD joinedBy
                    listOf(entryBaseTable() on entryTable().BASE_ID.eq(entryBaseTable().ID))),
            "$SELECT_PREFIX$BASE_NODE$PART_OF_SPEECH_FIELD" to (entryBaseTable().PART_OF_SPEECH joinedBy
                    listOf(entryBaseTable() on entryTable().BASE_ID.eq(entryBaseTable().ID))),
            "$SELECT_PREFIX$OTHERS_NODE$ID_FIELD" to (otherTable().ID joinedBy
                    listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID))),
            "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$ID_FIELD" to (otherEntryTable().ID joinedBy
                    listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                            otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
            "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$WORD_FIELD" to (otherEntryTable().WORD joinedBy
                    listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                            otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
            "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$NORMALIZED_WORD_FIELD" to
                    (otherEntryTable().NORMALIZED_WORD joinedBy
                            listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                                    otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
            "$SELECT_PREFIX$OTHERS_NODE$OTHER_NODE$PART_OF_SPEECH_FIELD" to
                    (otherEntryTable().PART_OF_SPEECH joinedBy
                            listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID),
                                    otherEntryTable() on otherTable().OTHER_ID.eq(otherEntryTable().ID))),
    ) + SenseSubtree.criteriaFields("$SELECT_PREFIX$SENSES_NODE", REACHING_SENSE) + listOf(
            // a sense reached through this entry's own link: the entry the criterion is asking about
            // is the row the query is already about, so the criterion needs no join of its own. The
            // sense query's copy of this path joins the links instead — the same question, from the
            // sense's side.
            "$SELECT_PREFIX$SENSES_NODE$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                    (entryTable().ID joinedBy emptyList()),
            "$SELECT_PREFIX$SENSES_NODE$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                    (entryTable().WORD joinedBy emptyList()),
            "$SELECT_PREFIX$SENSES_NODE$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                    (entryTable().NORMALIZED_WORD joinedBy emptyList()),
            // the picker's pre-filter (D5): the entry the criterion is about is the row the query
            // already addresses, so its own part of speech needs no join
            "$SELECT_PREFIX$SENSES_NODE$KASHUBIAN_ENTRY_NODE$PART_OF_SPEECH_FIELD" to
                    (entryTable().PART_OF_SPEECH joinedBy emptyList()),
    ) + entryNoteCriteriaFields()

    val CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN = criteriaRelationsWithJoin(CRITERIA_FIELDS)

    /** The entry's own note and its see-also notes, as the four language selections of the
     *  `LocalizedText` type. A sense's definitions and a relation's notes are declared once, in
     *  `SenseSubtree`, and are not repeated here. */
    private fun entryNotes(): Map<String, Field<*>> =
            localizedTextRelations("$ENTRY$NOTE_FIELD", "entry_note", KASHUBIAN_ENTRY,
                    entryTable().ID, NOTE) +
                    localizedTextRelations("$ENTRY$OTHERS_NODE$OTHER_TYPE_PREFIX$NOTE_FIELD",
                            "other_note", OTHER, otherTable().ID, NOTE)

    private fun entryNoteCriteriaFields(): List<Pair<String, FieldWithJoins>> =
            localizedTextCriteriaRelations("$SELECT_PREFIX$NOTE_FIELD", KASHUBIAN_ENTRY,
                    entryTable().ID, NOTE, emptyList()) +
                    localizedTextCriteriaRelations("$SELECT_PREFIX$OTHERS_NODE$NOTE_FIELD", OTHER,
                            otherTable().ID, NOTE,
                            listOf(otherTable() on entryTable().ID.eq(otherTable().KASHUBIAN_ENTRY_ID)))
}
