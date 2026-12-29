---
name: Kashubian backend architecture
description: Where things live and how they connect in the Kashubian dictionary backend — event-sourced storage, GraphQL read API vs REST mutation API, jOOQ/Flyway schema ownership, custom endpoints, validators. Read before changing entities, schemas, or API surface.
---

Spring Boot 4.2 / Kotlin 2.5 / JDK 25 backend (`jakarta.*`, `tools.jackson.*` since
refactor P2); frontend is the sibling repo `../dictionary-fe`.
Base package `tk.aizydorczyk.kashubian`.

## Two API halves

- **Read = GraphQL** at `/graphql`; single schema file
  `src/main/resources/graphql/kashubian_entry.graphqls`, resolvers under
  `crud/query/graphql/` (entry, meaning, shared `base/` paging/criteria).
- **Mutations = REST** at `/kashubian-entry/...` (POST/PUT/DELETE) behind HTTP
  Basic auth (`AUTH_CREDENTIALS`), controllers under `crud/query/rest/`.
  Sound upload/download: `/kashubian-entry/{id}/file`; uploads checked by
  `AudioTypeValidator` (extension *and* content type must be audio); GET serves
  the stored audio type with `Content-Disposition: inline` (players reject
  `application/octet-stream`). Multipart uploads capped at 512KB.
- Custom read endpoints: `GET /custom-query/word-of-the-day` (random priority
  entry via the `find_word_of_the_day()` SQL function, rotates twice a day;
  deliberately carries no entry `note` — the frontend takes the note from the
  public entry query) and
  `GET /custom-query/variation-example/{partOfSpeechSubType}`.

## Event-sourced storage

Every create/update/delete goes through a controller and is recorded in the
`event` table (migration `V1_0_5__event.sql`, code in `crud/event/`). The event
log is the source of truth: `DataInitializer.recreateDataFromEvents` can replay
it on startup. When adding mutation paths, write the matching event or replay
breaks.

## Schema ownership

- Flyway owns the schema: `src/main/resources/db/migration/V1_0_0__initdb.sql`
  … `V1_0_5__event.sql` (functions and triggers are SQL too).
- JPA runs `ddl-auto=validate` — **any entity change needs a new Flyway
  migration** or startup fails validation.
- jOOQ codegen (`generateJooq`, generated `entitysearch` sources are part of the
  main source set) reads the live migrated schema — see the kashubian-run-test
  skill for why compiling needs a reachable DB.
- JPA entities in `crud/model/entity/`, DTOs in `model/dto/`, GraphQL types in
  `model/graphql/`, mappers in `model/mapper/`, inflection JSON shapes in
  `model/json/` (see kashubian-seed-data skill), Bean validators in
  `crud/validator/` (e.g. `CorrectVariationJsonFormatByPartOfSpeechSubType`).

## Conventions

- Tests are Spock/Groovy under `src/test/groovy`, DB-backed via Testcontainers
  (`BaseTest`).
- Tables/columns use snake_case via Hibernate's
  `CamelCaseToUnderscoresNamingStrategy` — Kotlin camelCase needs no `@Column`
  renaming.
