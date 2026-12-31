package tk.aizydorczyk.kashubian.persistence.impl.entry.migration

import org.flywaydb.core.api.migration.BaseJavaMigration
import org.flywaydb.core.api.migration.Context
import org.springframework.stereotype.Component
import tools.jackson.databind.json.JsonMapper
import tools.jackson.databind.node.ObjectNode
import tk.aizydorczyk.kashubian.persistence.impl.entry.WordFormRow
import tk.aizydorczyk.kashubian.persistence.impl.entry.wordFormRows
import java.sql.Connection

/**
 * The paradigm moves out of `kashubian_entry.variation` into the rows of `word_form` — and the
 * column goes away in the same migration, so no state in which both exist is ever deployed.
 *
 * It is a Java migration because the values it writes need `shared.normalize()`: a SQL twin of
 * that one rule (`translate()` and `unaccent()` spelled out again) would be a second rule to keep
 * in sync, and the criteria keep normalizing the reader's term in Kotlin anyway (VARIATION_PLAN.md
 * D4, F9). It is a Spring bean because that is how Flyway is told about it: the Flyway Gradle task
 * cannot load Java migrations at all, and the plan's recorded fallback for that is that the
 * application runs the move. The move and the drop are deliberately one migration: a real database
 * can never reach the point where the column is gone and the rows are not, and that is worth more
 * than the thing it costs — a database that only the `flywayMigrate`/`generateJooq` path has ever
 * migrated (the dev DB, CI's service container) generates `kashubian_entry.VARIATION` and a nullable
 * `word_form.NORMALIZED_FORM`, because those two schema facts live here. Nothing reads the first,
 * and both differences are in generated sources only, so both paths compile — but do not "fix"
 * either one.
 *
 * It checks itself before it lets the schema change (the loud-failure rule of the event log): the
 * number of rows written must equal the number of non-empty leaf values the column holds, counted
 * by an independent SQL walk; no entry may repeat a slot; every slot must be a dotted path of
 * identifiers that fits the column; and `word_forms_json(id)` must compose back exactly the tree
 * that was moved. The blob itself is not the expected value, and cannot be: its empty strings are
 * how the corpus spells the forms that do not exist, and those are not rows.
 *
 * After this migration, `word_form` is the only source of a paradigm. `kashubian_entry.word` /
 * `normalized_word` stay the source of the headword until the lemma row of P2.
 *
 * A trap measured on 2026-12-31, for whoever operates Flyway on the production database: a run
 * whose location is SQL-only — the CLI container that applies migrations there — cannot resolve
 * this migration, so its `repair` deletes the history entry of it (a `type=DELETE` marker takes
 * its place), and the application then refuses to start: "Detected resolved migration not applied
 * to database: 1.0.10". The application applied this migration itself, on production, at boot
 * (the history entry reads `type='JDBC'`, 2026-12-29 17:06:33) — it is the marker, not the entry,
 * that is wrong. After any CLI `repair` there: check
 * `select * from flyway_schema_history where version = '1.0.10'` and delete a DELETE marker.
 */
@Component
internal class V1_0_10__Backfill_word_forms : BaseJavaMigration() {

    private val json = JsonMapper.builder().build()

    override fun migrate(context: Context) {
        val connection = context.connection

        val formsInTheColumn = countFormsInTheColumn(connection)
        val formsMoved = moveFormsOutOf(connection)
        if (formsMoved != formsInTheColumn) {
            throw IllegalStateException(
                    "the paradigm move wrote $formsMoved form rows, but kashubian_entry.variation " +
                            "holds $formsInTheColumn non-empty form values: the move is incomplete, so the " +
                            "deploy stops with the column still in place"
            )
        }
        val blobsComposedDifferently = countBlobsComposedDifferently(connection)
        if (blobsComposedDifferently != 0L) {
            throw IllegalStateException(
                    "word_forms_json composes $blobsComposedDifferently entries differently from the " +
                            "variation they were moved from: the read model would change, so the deploy " +
                            "stops with the column still in place"
            )
        }
        rowsBecomeTheOnlySource(connection)
    }

    /**
     * What the corpus holds, counted by the SQL walk of VARIATION_PLAN.md §5 — a second,
     * independent statement of "a non-empty string under a dotted path", whose only purpose is to
     * notice a move that quietly dropped or invented a row.
     */
    private fun countFormsInTheColumn(connection: Connection): Long =
            connection.createStatement().use { statement ->
                statement.executeQuery(NON_EMPTY_FORM_VALUES).use { counted ->
                    counted.next()
                    counted.getLong(1)
                }
            }

    /**
     * One entry at a time, its blob flattened by the same function the store flattens with, its
     * rows written in batches. The expected tree of each entry goes to a temporary table so the
     * comparison against `word_forms_json` is one statement rather than one round trip per entry.
     */
    private fun moveFormsOutOf(connection: Connection): Long {
        connection.createStatement().use { it.execute(EXPECTED_TREES_TABLE) }
        var moved = 0L
        connection.prepareStatement(VARIATION_OF_EVERY_ENTRY).use { entries ->
            entries.fetchSize = CURSOR_BATCH
            connection.prepareStatement(INSERT_FORM_ROW).use { insertForm ->
                connection.prepareStatement(INSERT_EXPECTED_TREE).use { insertExpected ->
                    entries.executeQuery().use { entry ->
                        while (entry.next()) {
                            val entryId = entry.getLong(1)
                            val forms = wordFormRows(json.readTree(entry.getString(2)))
                            slotsAreNameable(entryId, forms)
                            forms.forEach { form ->
                                insertForm.setLong(1, entryId)
                                insertForm.setString(2, form.slot)
                                insertForm.setString(3, form.form)
                                insertForm.setString(4, form.normalizedForm)
                                insertForm.addBatch()
                            }
                            insertExpected.setLong(1, entryId)
                            insertExpected.setString(2, composedOf(forms).toString())
                            insertExpected.addBatch()
                            moved += forms.size
                            if (moved % ROWS_PER_BATCH == 0L) {
                                insertForm.executeBatch()
                                insertExpected.executeBatch()
                            }
                        }
                    }
                    insertForm.executeBatch()
                    insertExpected.executeBatch()
                }
            }
        }
        return moved
    }

    /**
     * The vocabulary that would name these slots arrives in P3; until then the least this schema
     * can require of a slot is that it is a path of identifiers deep enough for the two levels the
     * corpus uses and short enough for the column — anything else is not a slot but a typo in a
     * source, and it has no business being copied into a column that later gets a foreign key.
     */
    private fun slotsAreNameable(entryId: Long, forms: List<WordFormRow>) {
        forms.firstOrNull { !SLOT_PATH.matches(it.slot) || it.slot.length > SLOT_COLUMN_LENGTH }
                ?.let { unnamed ->
                    throw IllegalStateException(
                            "entry $entryId holds a form under the slot '${unnamed.slot}' (${unnamed.slot.length} " +
                                    "characters), which is not a path of identifiers at most $SLOT_DEPTH segments " +
                                    "and $SLOT_COLUMN_LENGTH characters long"
                    )
                }
        forms.groupBy { it.slot }.filterValues { it.size > 1 }.keys.firstOrNull()?.let { repeated ->
            throw IllegalStateException("entry $entryId holds the slot '$repeated' twice")
        }
    }

    /** The tree the rows of one entry have to compose back to: what was moved, nested by its parents. */
    private fun composedOf(forms: List<WordFormRow>): ObjectNode {
        val tree = json.createObjectNode()
        forms.forEach { form ->
            val parent = form.slot.indexOf('.')
            if (parent < 0) {
                tree.put(form.slot, form.form)
            } else {
                val parentKey = form.slot.substring(0, parent)
                val children = tree.get(parentKey)?.takeIf { it.isObject } ?: tree.putObject(parentKey)
                (children as ObjectNode).put(form.slot.substring(parent + 1), form.form)
            }
        }
        return tree
    }

    private fun countBlobsComposedDifferently(connection: Connection): Long =
            connection.createStatement().use { statement ->
                statement.executeQuery(BLOBS_NOT_COMPOSED_BACK).use { counted ->
                    counted.next()
                    counted.getLong(1)
                }
            }

    /**
     * The invariant that was worth having: a form is a lookup key, so its normalized text may not
     * be absent. `text_pattern_ops` is part of the index, not decoration — under this database's
     * `en_US.utf8` collation `LIKE 'x%'` cannot use a plain btree at all (measured on the
     * production dump: `Seq Scan` without the operator class, `Index Scan` with it).
     */
    private fun rowsBecomeTheOnlySource(connection: Connection) {
        connection.createStatement().use { statement ->
            statement.execute("alter table public.word_form alter column normalized_form set not null")
            statement.execute(
                    "create index word_form_normalized_form_index on public.word_form " +
                            "(normalized_form text_pattern_ops)"
            )
            statement.execute("alter table public.kashubian_entry drop column variation")
        }
    }

    private companion object {
        const val NON_EMPTY_FORM_VALUES = """
            with recursive walk as (
                select e.id, k.key as path, k.value
                from public.kashubian_entry e, jsonb_each(e.variation) k
                where e.variation is not null
                union all
                select w.id, w.path || '.' || k.key, k.value
                from walk w, jsonb_each(w.value) k
                where jsonb_typeof(w.value) = 'object'
            )
            select count(*)
            from walk
            where jsonb_typeof(value) = 'string' and value #>> '{}' <> ''
            """

        const val VARIATION_OF_EVERY_ENTRY = """
            select id, variation
            from public.kashubian_entry
            where variation is not null
            """

        const val EXPECTED_TREES_TABLE = """
            create temp table moved_variation_trees (
                kashubian_entry_id bigint not null primary key,
                expected jsonb not null
            ) on commit drop
            """

        const val INSERT_FORM_ROW = """
            insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
            values (?, ?, ?, ?)
            """

        const val INSERT_EXPECTED_TREE = """
            insert into moved_variation_trees (kashubian_entry_id, expected)
            values (?, ?::jsonb)
            """

        const val BLOBS_NOT_COMPOSED_BACK = """
            select count(*)
            from public.kashubian_entry e
            left join moved_variation_trees moved on moved.kashubian_entry_id = e.id
            where public.word_forms_json(e.id) is distinct from coalesce(moved.expected, '{}'::jsonb)
            """

        // what a slot is allowed to look like: identifiers joined by one dot — the shape of every
        // path in `entry/out/values/*.kt` and of all 460 paths the corpus holds. The longest path
        // measured there is 70 characters (`passiveAdjectiveParticipleVariationsSecond.
        // instrumentalPluralMasculine`); keep this bound in step with the `slot` column of
        // `V1_0_9__word_form.sql`, which is sized from the same measurement.
        val SLOT_PATH = Regex("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*){0,1}")
        const val SLOT_DEPTH = 2
        const val SLOT_COLUMN_LENGTH = 128

        // 35 147 blobs of ~3.3 KB: read them through a cursor, write them in batches
        const val CURSOR_BATCH = 500
        const val ROWS_PER_BATCH = 1000L
    }
}
