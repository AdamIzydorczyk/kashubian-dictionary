package tk.aizydorczyk.kashubian.entry.impl.graph

import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseLinkedEntryJoins
import tk.aizydorczyk.kashubian.entry.impl.graph.GraphQLColumnsAndTables.Companion.senseLinkedEntryTable
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.ID_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.KASHUBIAN_ENTRY_NODE
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.NORMALIZED_WORD_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.PART_OF_SPEECH_FIELD
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SELECT_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSES_PAGED_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.SENSE_TYPE_PREFIX
import tk.aizydorczyk.kashubian.shared.GraphQLFields.Companion.WORD_FIELD
import tk.aizydorczyk.kashubian.shared.graph.FieldWithJoins
import tk.aizydorczyk.kashubian.shared.graph.criteriaRelationsWithJoin
import tk.aizydorczyk.kashubian.shared.joinedBy

/**
 * What a sense query may select and what it may be searched by.
 *
 * The sense itself is `SenseSubtree` at the root path: this query is rooted at the sense, so there
 * is nothing to join to reach it, and the sense's own id is the id of the row being paged. That is
 * the whole difference from the entry query's copy of the subtree — which is why both are the same
 * code.
 *
 * What is declared here and nowhere else is `kashubianEntry`: from a sense, an entry is reached
 * through the links, and a search matches a sense that *some* entry linking it matches. (The entry
 * query's copy of the same criteria names the entry it came from — the same question, answered from
 * the other side.)
 */
object SenseQueryRelations {
    private val SENSE_NODE = "$SENSES_PAGED_TYPE_PREFIX$SELECT_PREFIX$SENSE_TYPE_PREFIX"

    internal val FIND_ALL_FIELD_TO_JOIN_RELATIONS = SenseSubtree.joinRelations(SENSE_NODE)

    internal val FIND_ONE_FIELD_TO_JOIN_RELATIONS = FIND_ALL_FIELD_TO_JOIN_RELATIONS.mapKeys {
        it.key.removePrefix("$SENSES_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    internal val FIND_ALL_FIELD_TO_COLUMN_RELATIONS = SenseSubtree.columnRelations(SENSE_NODE)

    internal val FIND_ONE_FIELD_TO_COLUMN_RELATIONS = FIND_ALL_FIELD_TO_COLUMN_RELATIONS.mapKeys {
        it.key.removePrefix("$SENSES_PAGED_TYPE_PREFIX$SELECT_PREFIX/")
    }

    private val CRITERIA_FIELDS: List<Pair<String, FieldWithJoins>> =
            SenseSubtree.criteriaFields(SELECT_PREFIX, emptyList()) + listOf(
                    "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$ID_FIELD" to
                            (senseLinkedEntryTable().ID joinedBy senseLinkedEntryJoins()),
                    "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$WORD_FIELD" to
                            (senseLinkedEntryTable().WORD joinedBy senseLinkedEntryJoins()),
                    "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$NORMALIZED_WORD_FIELD" to
                            (senseLinkedEntryTable().NORMALIZED_WORD joinedBy senseLinkedEntryJoins()),
                    // the picker's pre-filter (D11), asked of the sense: it matches a sense that
                    // *some* entry linking it has that part of speech — the honest shape of the
                    // "POS of a shared sense", which is a property of the link, not of the node (D1)
                    "$SELECT_PREFIX$KASHUBIAN_ENTRY_NODE$PART_OF_SPEECH_FIELD" to
                            (senseLinkedEntryTable().PART_OF_SPEECH joinedBy senseLinkedEntryJoins()),
            )

    val CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN = criteriaRelationsWithJoin(CRITERIA_FIELDS)
}
