---
name: Kashubian backend architecture
description: Where things live and how they connect in the Kashubian dictionary backend — the multi-module (out/impl) layout, the event log (same-transaction outbox, versioned payloads, replay), GraphQL read API vs REST mutation API, jOOQ/Flyway schema ownership, custom endpoints, validators. Read before changing stores, schemas, or API surface.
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
  public entry query) and
  `GET /custom-query/variation-example/{partOfSpeechSubType}`.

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
  (`entryId`, `meaningIds`) — recovery reads the log, not a response.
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
  … `V1_0_7__entry_meanings_check_respects_deleted_entry.sql` (functions and triggers are SQL too). The Flyway plugin is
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
