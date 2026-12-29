---
name: Kashubian backend architecture
description: Where things live and how they connect in the Kashubian dictionary backend — the multi-module (out/impl) layout, the event log (same-transaction outbox, versioned payloads, replay), word forms as `word_form` rows and the inflection vocabulary as generated data (`form_slot`, `applicable_form_slot`), homograph numbers (one word as several articles, `homograph_number`), localized text (one table, by language), GraphQL read API vs REST mutation API, jOOQ/Flyway schema ownership, custom endpoints, validators. Read before changing stores, schemas, or API surface.
---

Spring Boot 4.2 / Kotlin 2.5 / JDK 25 backend (`jakarta.*`, `tools.jackson.*` since
refactor P2); frontend is the sibling repo `../dictionary-fe`.
Base package `tk.aizydorczyk.kashubian`.

## Module layout (since refactor P3/P4, contra-be style)

`:kashubian:app` is the composition root (main class, security/web/jpa/jackson/graphql
config, integration specs). Everything else lives in contract/implementation pairs —
a module's `build.gradle.kts` states only its module edges; the root task
`checkContractBoundary` (part of `check`) fails when an `internal` type of an impl
module is named outside those edges:

- `kashubian/config/` — `application.properties` (leaf)
- `kashubian/infrastructure/` — `TransactionSupport`, time config (leaf)
- `kashubian/modules/shared/` — error contract (`ControllerExceptionHandler`,
  `ResponseDto`), constants, extensions, the *generic* GraphQL/finder machinery
  (`FinderBase`/`AllFinderBase`/`OneFinderBase`, criteria) — depends on no other module
- `kashubian/modules/persistence/out/` — the store's contract, split per use case (each
  named by its consumers): `entry/store/KashubianEntryStore` (the aggregate write model:
  create/update/delete + `EntryIds`), `entry/store/KashubianEntrySoundFileStore`,
  `entry/store/KashubianEntryEventStore` (append/replay of the event log),
  `entry/store/KashubianEntryQuestions` (the validators' exists/notExists checks),
  `entry/store/KashubianEntryHierarchyStore` (the `find_*` hierarchy relations),
  `entry/store/WordOfTheDayStore`; `entry/command/*Draft` (the graph as the store takes
  it), `entry/view/*Record` (event rows, hierarchy rows, word-of-day rows, sound files as the
  store hands them out), the generated `entitysearch` schema (jOOQ codegen runs **here**),
  stored enums (`entry/values/PartOfSpeechType…`)
- `kashubian/modules/persistence/impl/` — the store itself, one jOOQ adapter per port
  (all `internal`): `entry/command/KashubianEntryStoreImpl` (the aggregate write model and
  its child-list reconciliation), `entry/command/KashubianEntry{SoundFile,Event}StoreImpl`,
  `entry/query/KashubianEntry{Questions,Hierarchy}StoreImpl`, `entry/query/WordOfTheDayStoreImpl`,
  shared helpers in `entry/JooqSupport.kt`; the Flyway
  history (`src/main/resources/db/migration`). There is no second persistence technology:
  no entities, no JPQL, no Hibernate — the store and the GraphQL read model share the one
  generated schema.
- `kashubian/modules/context/kashubian-entry/out/` — command DTOs (`command/`) with
  their Bean-Validation contract (`validators/` — the constraints are the contract, so
  the validator stack lives here; they ask the `KashubianEntryQuestions`/
  `KashubianEntryHierarchyStore`/`KashubianEntrySoundFileStore` ports), inflection
  JSON shapes (`values/`), event contracts (`events/`)
- `kashubian/modules/context/kashubian-entry/impl/` — use cases (`command/` — they own the
  business rules: auditing stamps, `normalized*` derivation via `DraftNormalization`, and call
  the store port; incl. `SeedKashubianEntries`, the event log replay `ReplayEntryLog`,
  and the event sink `TransactionEventListener`
  calling `store.recordEvent`), REST adapters (`rest/`), GraphQL finders/mappers (`graph/`),
  DTO→draft mapping (`mapping/KashubianEntryMapper`), `kashubian_entry.graphqls`
  and `seed/` are this module's resources. Its classes are `internal` except
  `WordOfTheDayFinder`.

## Two API halves

- **Read = GraphQL** at `/graphql`; schema slices are module resources merged via
  `spring.graphql.schema.locations=classpath*:graphql/` (Boot's default location
  scans a single classpath root and would silently find nothing in a dependency);
  resolvers under `entry/impl/graph/`, shared paging/criteria machinery in
  `shared/graph/`.
- **Mutations = REST** at `/kashubian-entry/...` (POST/PUT/DELETE) behind HTTP
  Basic auth (`AUTH_CREDENTIALS`), controllers under `entry/impl/rest/`.
  Sound upload/download: `/kashubian-entry/{id}/file`; uploads checked by
  `AudioTypeValidator` (extension *and* content type must be audio); GET serves
  the stored audio type with `Content-Disposition: inline` (players reject
  `application/octet-stream`). Multipart uploads capped at 512KB.
- Custom read endpoints: `GET /custom-query/word-of-the-day` (random priority
  entry via the `find_word_of_the_day()` SQL function, rotates twice a day;
  deliberately carries no entry `note` — the frontend takes the note from the
  public entry query). `GET /custom-query/variation-example/{subType}` is gone:
  it generated a sample paradigm with easy-random for nobody, and the vocabulary
  is a query now.

## Every text is one text per language

A meaning's `definition`, and every note (of an entry, an "other entry" link, an
idiom, proverb, quote, synonym, antonym or example) is one `LocalizedText`: the same
text in Polish, English, German and Ukrainian, any of which may be absent. A
definition must be written in at least one language (`@AnyLanguageFilled` in
`entry/out/validators/`, mirrored by the DB's `validate_meaning_definition_exists`);
a note may be written in none.

- Storage: one shared table, `localized_text`, keyed by
  `(owner_table, owner_id, field, language)` — migration
  `kashubian/modules/persistence/impl/src/main/resources/db/migration/V1_0_8__localized_text.sql`.
  Not columns per language on the owner tables, not a jsonb blob: which languages a
  text exists in is data. Each owner table has a `<table>_delete_localized_text_trigger`
  for its removals; `TRUNCATE` does not fire triggers, so test fixtures must
  `TRUNCATE localized_text` by name (it has no foreign key to cascade from).
- Types: `persistence/out/entry/values/LocalizedText.kt` (`LocalizedText` keyed by the
  `DictionaryTextLanguage` enum, plus `LocalizedTextField`/`LocalizedTextOwner`) is the
  store's shape; `entry/out/command/LocalizedTextDto.kt` the REST and event payload
  shape; `entry/impl/graph/LocalizedTextReading.kt` the read-model shape. GraphQL
  `LocalizedText` names its fields (`polish`, `english`, `german`, `ukrainian`);
  `LocalizedTextTextField` (that type's name in the criteria inputs) does the same in
  `where`.
- Read path: one correlated scalar subquery per language of every text the query
  selects — 12 owner/field combinations, aliased `<owner>_<field>_<lang>`, built by
  `localizedTextColumns()`/`localizedTextCriteriaFields()` in
  `entry/impl/graph/KashubianEntryQueryRelations.kt` and `MeaningQueryRelations.kt`.
  Never a join: a joined text would multiply the rows of the page being paged.
  Selection paths carry the type segment (`…note./LocalizedText.polish`), criteria
  paths do not (`select.meanings.definition.english`), because criteria relations are
  derived by walking the criteria classes.
- The store writes texts only through `KashubianEntryStoreImpl.writeLocalizedText`
  (delete then insert per owner/field, and no row at all for an absent language);
  `moveIdSequencesPastStoredIds` includes `LOCALIZED_TEXT_ID_SEQUENCE`.
- Two vocabularies on purpose: the jsonb hierarchy columns (`meanings.hyperonyms`,
  `hyponyms`) and the SQL functions that build them (`find_hyperonyms`, `find_hyponyms`,
  `find_word_of_the_day`) key a text by language *code* (`pl`), as they did before this
  change; GraphQL and REST name them (`polish`). Nothing consumes the jsonb texts today.
- Which language a reader is shown is never the backend's decision: a query asks for a
  text and gets all of its languages. `../dictionary-fe` decides per reader in
  `src/app/modules/entry/localized-text.ts` (Kashubian readers get the Polish text,
  since this dictionary explains Kashubian in Polish; a missing language falls back to
  another one, marked as another language). The admin editor writes all four.

## Word forms (a paradigm is rows, and so is its vocabulary)

An entry's inflection paradigm is one `word_form` row per `(kashubian_entry_id, slot)`, where
`slot` is the dotted path a form sits at in the paradigm tree (`nounVariation.genitivePlural`,
`infinitive`) — migration `…/db/migration/V1_0_9__word_form.sql`; `V1_0_10__Backfill_word_forms`
(a Spring bean, see the run-and-test skill) moved the old `kashubian_entry.variation` blob into
those rows and dropped the column. The entry's own headword is one of those rows too, under the
`word` slot (`V1_0_13__headword_form_rows.sql` backfilled it) — `word`/`normalized_word` stay the
source, the row is what makes “find the entry a reader typed” one indexed predicate.
`VARIATION_PLAN.md` is the work order; P1–P4 are done, in the backend and in
`../dictionary-fe` (its own field tables are gone; it renders and edits paradigms
from this vocabulary).

- The write path still receives the whole tree: `KashubianEntryDraft.variation` is an
  `ObjectNode` and is **not** split before the store. `KashubianEntryStoreImpl.writeWordForms`
  (delete then insert per entry, headword row first) is the only writer; `WordFormRows.kt`
  (`persistence/impl/entry/`) is the only place that knows what a form is inside the tree, and both
  it and the migration call it. An empty-string leaf means the form does not exist and produces no
  row.
- `normalized_form` is written with `shared.normalize()` — the same call the search criteria apply
  to the reader's term. One rule, in Kotlin, never a SQL twin.
- Read path: the rows **are** the read model. A query asks an entry for `wordForms { slot form }` and
  gets one entry's own rows, each under its full dotted path; there is no composed paradigm any more.
  `word_forms_json(entry_id)` composed one (introduced in `V1_0_9`, redefined by `V1_0_12` to skip the
  `word` row) for as long as the GraphQL `variation` field existed, and `V1_0_16__drop_word_forms_json.sql`
  dropped it with its last reader. Aggregating a parent's children *before* merging the top-level
  scalars was load-bearing there — `jsonb_object_agg(split_part(slot,'.',1), form)` over the rows
  loses every sibling but the last. Nothing in the schema or the read model builds a tree: a client
  that wants one nests the rows by their own path, and `WordFormsTest` proves the rows are enough for
  that. Unlike the old composed object, the rows include the `word` row (D6) — deciding what to do
  with the entry's own word is the client's.
- Search: `where: { wordForms: { normalizedForm: { BY_NORMALIZED: term } } }` finds an entry by any
  form it holds — `WordFormsCriteriaExpression` in `entry/out/graph/criteria/`, one `CRITERIA_FIELDS`
  entry in `KashubianEntryQueryRelations` joining `word_form`. It answers a headword search too,
  because of the `word` row: the criteria are AND-only, so one criterion over the rows is the only
  way to search “the word or any form of it” (D6). The frontend's Kashubian search does exactly
  that. Both prefix searches need a `text_pattern_ops` index (`V1_0_10`, `V1_0_11`): a plain btree
  cannot serve `LIKE 'x%'` under this database's `en_US.utf8` collation.
- A criterion that joins a child table repeats the entry once per matching child row, so
  `AllFinderBase.countEntriesIfPaginationFieldsExists` counts `countDistinct(idField())` whenever any
  criterion joined (the page of ids is already taken with `selectDistinct`). Forget that when adding
  a joined criterion and `total` silently becomes a count of matches (F6).
- There is no `variation` criterion any more (`D7`): it was a jsonb containment check with no
  consumer. `bases`/`derivatives` keep their `JsonCriteria` — those are the hierarchy columns, a
  different thing.
- The slot vocabulary is data now (`V1_0_14__inflection_vocabulary.sql`, generated — see the next
  section): `form_slot` (533 rows: the 510 leaf paths *and* the 22 group rows above them, each with a
  `label_key`, a `render_kind` of `section`/`text`/`choice`), `inflection_paradigm` (8),
  `paradigm_sub_type` (38 — the validator's `when`, as rows), `form_slot_paradigm` (540 slot/paradigm
  pairs, `ordering` = the 0-based place among siblings *in that paradigm*, because a path shared by
  adjective, numeral and adverb stands differently in each). `word_form.slot` has a foreign key into
  it, and a deferred constraint trigger (`trg_word_form_slot_matches_entry_sub_type`) rejects a form
  whose slot is not a form of its entry's part of speech. Both reject nothing that already exists —
  measured on the corpus. A deferred trigger is asked at commit, so the trigger also returns early for
  a row whose entry is gone (the cascade of a delete in the same transaction — that is what replay
  does).
- The read side of the vocabulary is the `applicable_form_slot` **view**
  (`V1_0_15__applicable_form_slot.sql`: `sub_type, slot, label_key, render_kind, ordering`) — one join
  on `part_of_speech_sub_type`, no `paradigm` column because the sub type already determines it.
  `Query.findFormSlots(subType: PartOfSpeechSubType)` answers it (`FormSlotsFinder`, entry `impl/graph/`)
  — one part of speech at a time, or the whole vocabulary when `subType` is omitted, ordered by the
  slot path with `ordering` left to the client. It is deliberately **not** built on `AllFinderBase`:
  that machinery pages, counts and orders by an id, and a slot has none (D3); the vocabulary of a sub
  type is a form's whole field list, so it is never paged. The GraphQL type takes no `(orderBy:)`
  arguments for the same reason.
- Only the entry's own forms are a relation: `KashubianEntry.wordForms`. Its rows have no id either,
  so `KashubianEntryGraphQLMapper.mapAndAssignByNaturalKey` groups by the slot name qualified by the
  entry it is a form of (`(entry, slot)` — the key of `word_form`), and the join relations in
  `shared/graph/FinderBase` take `Field<*>` rather than `Field<Long>` for that. The vocabulary is
  *not* a second relation of an entry (P3 had `wordFormSlots`; P4 removed it): two to-many relations
  in one query multiply, and this read model is one flat query — measured on the corpus at 322 forms ×
  391 slots = 125 902 rows and 15 s for a single entry, while the same data through the two queries
  above answers in 0.07 s each. The view itself was never the cost (1.5 ms in psql); the page-of-ids
  subquery sorting the joined columns was.
- The vocabulary has three sources and is only ever edited in one: `entry/out/values/*.kt` is the
  source, `scripts/generate-form-slots.sh` writes the migration from it (it also prints the diff
  against a corpus slot listing — `SLOT_CORPUS_FILE`, since psql is not on every host), and two
  parity specs in `InflectionVocabularyTest` keep the generated rows equal to the classes and the
  validator's map. A fourth copy used to exist — the frontend's own field tables in
  `../dictionary-fe/src/app/modules/entry/admin/variation.models.ts`; P4 deleted it, and that app now
  asks `findFormSlots` and joins `label_key` chains itself. Those chains are exactly this app's i18n
  keys (dot-joined, e.g. `CASE_GENITIVE.NUMBER_PLURAL`) — the generator
  stops on a key the dictionaries do not have. Do not hand-edit `V1_0_14`.

## Homographs (one word, several articles)

`HOMOGRAPH_PLAN.md` was the work order; P1–P4 are done in this backend and in
`../dictionary-fe`. Two entries spelled the same are now two rows: `kashubian_entry.
homograph_number` (`V1_0_17__homograph_number.sql`, which also took the `czë (1)` suffix
out of the 272 headwords that carried one and moved their `word_form` lemma rows with
them). No down migration: reverting means replaying the event log.

- **A group is the exact `word` string**, not the normalized one — `normalized_word` is
  search spelling (`lewi` and `lëwi` share it, and are not the same word). The only
  uniqueness left on words is `(word, homograph_number)`; the word-only unique index and
  the validators that mirrored it (`UniqueWord`, `UnchangedWordToNonUnique`, and their
  `WORD_NOT_UNIQUE`/`WORD_CHANGED_TO_NON_UNIQUE` messages) are gone, so renaming an entry
  to a word another entry has is an ordinary legal update.
- **The store assigns the number, never the client.** `KashubianEntryStoreImpl` takes the
  next free number of the word on create (`nextFreeHomographNumber`) and keeps an entry's
  number while its word is unchanged (`storedHomographNumberIfWordUnchanged`). A
  `KashubianEntryDraft.homographNumber` is honoured only as part of a v4 replay of a
  number the log already recorded; anything else is dropped without a word.
- **The read model carries facts, never a composed string**: `homographNumber` /
  `homographTotal` on `KashubianEntry` *and* `KashubianEntrySimplified` (a see-also,
  base, hyperonym, synonym or antonym chip that cannot say which `czë` it points at is the
  bug this whole plan removes), and `wordMeaningsCount` — the senses of the *word*, summed
  over its articles — on `KashubianEntry` only, since only a list of a word needs it.
  `find_word_of_the_day` answers the two numbers likewise. Composing `czë (2)` belongs to
  the frontend (`../dictionary-fe/src/app/shared/headword-label.ts`).
- **Paging still counts entries** (§4 of that plan is the gate): folding a reader's list
  onto words happens as the frontend renders, so a page's `total` is entries exactly as
  before, and `wordMeaningsCount` / `homographTotal` are what let a badge count a word and
  a row offer a choice instead of linking one arbitrary article.

## Event log (same-transaction outbox, versioned payloads, loud replay)

The `event` table is an outbox written in the transaction of the write it records: the
REST adapters wrap every mutation in `TransactionSupport`, and the sink
`TransactionEventListener` (`entry/impl/command/`) listens at `BEFORE_COMMIT` and appends
through the `KashubianEntryEventStore` port. No async, no best-effort append: an event
commits with its write or not at all, and event ids follow commit order.
`fallbackExecution = false` is the stated contract — a write path outside a transaction
records nothing (a spec pins it), so every write path must run in one.

- Payloads are snapshots of the command shapes at record time, versioned by
  `EVENT_CONTRACT_VERSION` in `entry/out/events/` and stamped into the row's
  `event_version` column. A v2 `CREATE_ENTRY` carries the ids its write produced
  (`entryId`, `meaningIds`); v3 made every definition and note a `LocalizedTextDto`;
  **v4** is the current contract, where `CREATE_ENTRY` also carries the `homographNumber`
  the store assigned. A row of an older version is refused rather than guessed at, so an
  old log is replayed by the build that wrote it or not at all. Recovery reads the log,
  not a response — which is why a replayed create passes its recorded number to the store
  instead of re-deriving one: an empty table would answer `1` to a word the log already
  gave `2`.
- The audit is the row's `invoked_by`/`invoked_at` columns and never travels inside the
  payload (`auditingInformation` is Jackson-write-only on the event interface).
- Replay is `ReplayEntryLog` (`entry/impl/command/`), reached from `SeedKashubianEntries`
  when the event log is not empty but the entries are gone: it maps each event to its
  command use case (Creator/Updater/Remover/sound commands), runs no Bean-Validation (the
  log is the trusted source), publishes no events (a replay never doubles the log),
  restores recorded creates under their recorded ids and then moves the id sequences past
  the restored data. A replay runs in one transaction and fails loudly — an unknown event
  type, a contract version this build does not read, or a payload it cannot parse aborts
  startup with nothing half-recreated.
- Adding a mutation path means adding its event contract **and** its replay handler in
  `ReplayEntryLog`, or recovery breaks — deliberately, by throwing rather than skipping.

The `event` table format is owned by migrations `V1_0_5__event.sql` (table),
`V1_0_6__event_version.sql` (version column, not-null audit columns) — event-log format
changes are contract changes.

## Schema ownership

- Flyway owns the schema: `kashubian/modules/persistence/impl/src/main/resources/db/migration/V1_0_0__initdb.sql`
  … `V1_0_8__localized_text.sql` (functions and triggers are SQL too; `V1_0_8` moves the
  text of every `note` column and `meaning.definition` into `localized_text` as its
  Polish row and drops those columns). The Flyway plugin is
  applied in that module (`apply false` at the root breaks Flyway 10+'s SPI lookup).
- There is no runtime schema validation any more (no Hibernate): Flyway owns the schema,
  and **any table change flows through `generateJooq`** — the store and the read models are
  generated from the migrated schema, so a schema drift that matters fails at compile time.
- jOOQ codegen (`:kashubian:modules:persistence:out:generateJooq`, depends on
  `:persistence:impl:flywayMigrate`) generates `entitysearch` into
  `persistence:out` — the store *and* the read models name those tables, so the
  generated schema is the contract module's vocabulary. See the kashubian-run-test
  skill for why compiling needs a reachable DB.
- The write path is jOOQ inserts/updates/deletes over the generated tables (ids from the
  schema's sequences via `nextval`, jsonb as `org.jooq.JSONB` ↔ `ObjectNode` at the store
  edge); command DTOs in `entry/out/command/`, GraphQL types in `entry/out/graph/`,
  DTO→draft mapping in `entry/impl/mapping/`, inflection JSON shapes in
  `entry/out/values/` (see kashubian-seed-data skill), Bean validators in
  `entry/out/validators/` (e.g. `CorrectVariationJsonFormatByPartOfSpeechSubType`).

## Conventions

- Tests are Spock/Groovy under `kashubian/app/src/test/groovy` (the whole-context
  specs live in the composition root), DB-backed via Testcontainers (`BaseTest`).
- Tables/columns use snake_case in the migrations; the generated `entitysearch` names
  follow them (no naming-strategy layer any more — plain SQL).
