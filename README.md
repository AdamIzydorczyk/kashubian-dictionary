# Kashubian Dictionary — Backend

Spring Boot (Kotlin) backend for the Kashubian–Polish–English dictionary:
GraphQL read API, REST mutation API with HTTP Basic auth, event-sourced
storage on PostgreSQL. Frontend lives in
[dictionary-fe](../dictionary-fe).

## Stack

- Kotlin, Spring Boot 4.2 (modular starters), Gradle 9.9 (JDK 25 toolchain)
- GraphQL (`/graphql`, schema slices as module resources, merged via
  `spring.graphql.schema.locations=classpath*:graphql/`)
- jOOQ for the write model and the GraphQL read model (one generated schema), Flyway
  migrations (in `:kashubian:modules:persistence:impl`)
- PostgreSQL 18 (`docker-compose.yml`, port 5555)
- Event log: every create/update/delete is recorded in the `event` table *in the same
  transaction* as the write it records, under a versioned payload contract
  (`event_version`); when entries are lost but the log survives, startup recreates them
  from it (`ReplayEntryLog`) — in one transaction, with the recorded ids, and any
  event it cannot replay aborts the start rather than being skipped

## Module structure

One deployable (`:kashubian:app`, the composition root: `KashubianDicApplication`
and the framework configuration) over contract/implementation module pairs —
the shape of the contra-be layout:

```
kashubian/
├── app/                  composition root + the integration specs (@SpringBootTest)
├── config/               application.properties (leaf)
├── infrastructure/       framework plumbing: TransactionSupport, time (leaf)
└── modules/
    ├── shared/           error contract, constants, generic GraphQL/finder machinery (leaf)
    ├── persistence/
    │   ├── out/          the store's contract, split per use case (entry write model,
    │   │                 sound file, event log, validator questions, hierarchy, word-of-day)
    │   │                 + drafts/records, generated `entitysearch` schema, stored enums
    │   └── impl/         the store itself (`internal`): a jOOQ adapter per port over the
    │                     generated schema, aggregate reconciliation, the Flyway history
    └── context/kashubian-entry/
        ├── out/          command DTOs + their validators (they ask the store port), view
        │                 shapes, graph types, event contracts
        └── impl/         use cases, REST/GraphQL adapters, finders, mappers, seeder;
                          `kashubian_entry.graphqls` and `seed/` are this module's resources
```

A module's own `build.gradle.kts` says only which other modules it may see; the
root task `checkContractBoundary` (part of every `check`) fails the build when an
`internal` type of an implementation module is named outside the edges documented
there. Run `./gradlew build` for the whole gate (compiles, boundary check, tests).

## Running

```bash
docker compose up -d                                   # kas-db on localhost:5555
export DB_URL=jdbc:postgresql://localhost:5555/kas
export DB_USER=kas DB_PASSWORD=kas
./gradlew bootRun
```

- No `MAIL_*` variables any more: the mail starter and the `/email` endpoint were
  dead code and were removed in refactor P1.
- The dev DB image moved to `postgres:18.6-alpine` (refactor P2). A Postgres major
  can't boot an older data directory, so recreate the volume once — the app
  self-seeds anyway: `docker compose down -v && docker compose up -d`.
- Admin credentials: `AUTH_CREDENTIALS=user;pass;ROLE`, default `admin;admin;ADMIN`.
- Swagger UI at `/swagger-ui.html`, actuator under `/actuator`.

On an empty database the app seeds itself (see below).

## Tests & CI

```bash
./gradlew test                # needs DB_URL/DB_USER/DB_PASSWORD like above, and Docker
```

- Compiling needs a reachable Postgres: `:kashubian:modules:persistence:out:generateJooq`
  depends on `:kashubian:modules:persistence:impl:flywayMigrate`, and the generated
  `entitysearch` sources (the main source set of `persistence:out`) are needed to compile
  the app and its tests. Point `DB_URL` at any schema (the dev one or a scratch one) — the
  task only migrates and reads metadata.
- The Spock specs (`BaseTest` via `TestConfig.Initializer`) start their own
  `postgres:18.6-alpine` container with Testcontainers 2, so a working Docker
  daemon is required. (Testcontainers 1.x's `api.version=1.40` Docker-API
  workaround is gone — 2.x speaks the modern Engine API natively.)
- CI (`.github/workflows/github-ci.yml`) runs `clean test` and `bootJar` against a
  throwaway `postgres:18.6-alpine` service container, so a build never touches the
  production database; the Docker image is pushed to ghcr.io afterwards.

## Texts in four languages

Every piece of prose in the dictionary — a meaning's `definition`, and every `note`
(of an entry, an "other entry" link, an idiom, a proverb, a quote, a synonym, an
antonym, an example) — is one text held in four language slots: Polish, English,
German, Ukrainian. Any slot may be absent. A definition must be written in at least
one language (`@AnyLanguageFilled`, mirrored by the trigger
`validate_meaning_definition_exists`); a note may be written in none.

- **Storage**: one table, `localized_text`, keyed by
  `(owner_table, owner_id, field, language)` — `V1_0_8__localized_text.sql`. Which
  languages a text exists in is rows, not columns, so adding a language to one text
  never touches a table shape. The migration moves the text of the old `note` columns
  and `meaning.definition` into their `pl` rows and drops those columns: existing
  content is Polish, nothing is invented and nothing is machine-translated.
- **Read (GraphQL)**: a text is one object naming its languages; the client picks:

  ```graphql
  { findAllKashubianEntries(page: {start: 0, limit: 1}) { select {
      word
      note { polish english german ukrainian }
      meanings { definition { english } examples { example note { polish } } }
  } } }
  ```

  Filtering works per language too:
  `where: {meanings: {definition: {english: {_LIKE: "tongue"}}}}`. Each language of a
  text is one correlated scalar subquery — never a join, which would multiply the rows
  of a paged list.
- **Write (REST)**: `note`/`definition` in the DTOs take the same object; a language
  left out is not stored, a language blanked out is cleared.
- **The server never chooses a language.** `../dictionary-fe` decides what a reader is
  shown: the reader's own language of the text, else the closest other one, marked as
  another language (Kashubian readers are shown the Polish text, since this dictionary
  explains Kashubian in Polish). The admin editor writes all four languages of a text.
- **Upgrading a database that already has data** (`./gradlew flywayMigrate`, or at
  startup): the migration copies every text into its `pl` row and drops the columns —
  verified against the 2026-12-28 production dump, where all 122 366 texts (44 759
  definitions, 37 169 example notes, 17 097 see-also notes, 11 661 entry notes,
  7 883 proverbs, 2 641 quotes, 1 156 idioms) moved with none lost and none orphaned,
  the cleanup triggers and the deferred “a meaning must have a definition” invariant
  hold, and `find_hyperonyms`/`find_hyponyms`/`find_word_of_the_day` keep working.
  The `event` table is left alone; its old rows are history: this build writes event
  payload contract **v3** (texts as objects) and refuses to *replay* a v2 row — so a
  replay of a v2 log only works with the build that wrote it. On a development
  database, wipe and re-seed instead (see “Reseeding after editing the seed JSON”).

## Development seed data

`SeedKashubianEntries` (an `ApplicationRunner` in `:kashubian-entry:impl`) creates
**100 real Kashubian words** from that module's `src/main/resources/seed/kashubian-words.json`
— no more EasyRandom/JavaFaker junk. Entries are created through
`KashubianEntryController`, so the event log
stays complete. Seeding runs only when the entry table is empty; with events but
no entries, data is instead recreated from the event log (`ReplayEntryLog`, see the
event-log section above).

### Seed file format

```jsonc
{
  "source": "...provenance note...",
  "words": [
    {
      "word": "rëba",
      "partOfSpeech": "NOUN", "partOfSpeechSubType": "FEMININE",
      "definition": { "english": "fish" },   // a text names the language it is in
      "note": { "polish": "dorosły człowiek…" },
      "polish": "ryba", "english": "fish",
      "origin": "praindoeur ...",              // etymology (optional)
      "variation": { "nounVariation": { "nominative": "...", ... } },
      "sound": { "file": "sounds/mock-reba.mp3", "type": "audio/mpeg", "generated": true },
      "examples": [{ "example": "...", "note": { "polish": "source citation" } }],
      "proverbs": [...], "idioms": [...], "quotes": [...],
      "synonymsOf": ["..."], "antonymOf": "...", "hypernymOf": "...",
      "baseOf": "...", "relatedTo": [{ "word": "...", "note": { "polish": "..." } }]
    }
  ]
}
```

Rules:

- **Cross-entry links reference other seed words by name** (`hypernymOf`,
  `antonymOf`, `synonymsOf`, `baseOf`, `relatedTo`). The seeder resolves them to
  database ids, so a referenced word **must appear earlier in the file** than
  the word referencing it; otherwise startup fails fast with a
  "must be created earlier" error.
- Every seed entry gets `priority = true`: the `find_word_of_the_day()` SQL
  function rotates only over priority entries.
- `variation` JSON keys must match the `entry/out/values/` classes for the word's
  subtype (`nounVariation` for nouns, `presentVariations`/… for verbs,
  `base`/`comparative`/`superlative` for adjectives) — the
  `CorrectVariationJsonFormatByPartOfSpeechSubType` validator rejects wrong
  shapes on REST create/update, and the public entry page renders these shapes.
- `initializer.size=100` (application.properties) caps how many words are used —
  keep it ≥ the number of entries in the file.
- `sound` uploads the file through the ordinary `POST /kashubian-entry/{id}/file`
  endpoint, so a seeded file is stored — and recorded as an `UPLOAD_SOUND_FILE`
  event — exactly like one an editor uploads. Paths are relative to the seed
  directory: `kashubian/modules/context/kashubian-entry/impl/src/main/resources/seed/`.

### Mock sound files

Eight seed words carry a `sound` file, so the entry page's player and the admin
sound controls have something to work with in development. The files are
three-tone sequences (the seed directory's `sounds/mock-*.mp3`, about 5 KB
each, 1 s long) produced by:

```bash
./scripts/generate-mock-sounds.sh   # needs ffmpeg; output is deterministic
```

They are mocks on purpose: the tones come from an md5 of the word, so they are
reproducible and they cannot be mistaken for a Kashubian pronunciation. No
recordings of these words are published on pl.wiktionary.org or Wikimedia
Commons; if real ones turn up, put them in the seed directory's `sounds/`
and drop `"generated": true`.

### Data provenance

All content is real, published material — nothing invented:

- **Headwords**: Kashubian Swadesh list (Wiktionary `Module:Swadesh/data/csb`)
  and Polish–Kashubian dictionaries, in modern standard orthography.
- **Entry `note`** (the frontend shows it on the Word of the Day card, read with the
  entry query): the first Polish `1.1`
  definition of the word's first Polish equivalent on pl.wiktionary.org
  (scraped 2026-11-02); for the 10 headwords with no csb section there, the
  definition of the Polish gloss in the entry's own `polish` field instead.
- **Etymologies & collocations**: pl.wiktionary.org csb sections (CC BY-SA 3.0;
  cited in item notes).
- **Example sentences**: shortest real sentence containing the word from
  csb.wikipedia.org (Kaszëbskô Wikipedijia) articles; note cites the article.
- **Proverbs & quotes**: printed sources (Kaszubopedia "Przysłowié",
  E. Rogowska *Acta Cassubiana* IV 2002, H. Derdowski, A. Majkowski).
- **Inflection (`variation`)**: only paradigms published on pl.wiktionary.org
  `{{odmiana}}`/`{{stopn}}` sections are seeded (6 words: full case table for
  *miesąc*, present-tense forms for *spiéwac*, degrees of comparison for
  *dobri*, partial nom./nom.-pl. for *głowa*, *lëst*, *jãzëk*); the rest stay
  `null` because no reliable source exists — nothing is invented.
- **Sound files**: the only seeded content that is not published material —
  clearly synthetic tones standing in for recordings that do not exist yet (see
  "Mock sound files"); never presented as pronunciations.
- **Which language each text is**: the `definition` glosses come from
  Polish–Kashubian dictionaries rendered in English, so they are labelled
  `{"english": …}`; the notes (entry, examples, proverbs, quotes) are Polish
  excerpts and are labelled `{"polish": …}`. Nothing was translated to fill the
  other languages — an untranslated dictionary does not gain languages by
  relabelling them, and the reader is shown the language the text really is.

### Reseeding after editing the seed JSON

Seeding only runs on an empty entry table, so wipe the schema first:

```bash
docker exec kas-db psql -U kas -d kas -c \
  'DROP SCHEMA public CASCADE; CREATE SCHEMA public; GRANT ALL ON SCHEMA public TO kas;'
./gradlew bootRun   # re-runs Flyway + seeds 100 entries
```

### Current coverage (100 words)

| field | entries with data |
|---|---|
| examples | 58 (93 sentences cite csb.wikipedia) |
| etymology (`origin`) | 44 |
| antonyms / see-also | 10 / 10 |
| idioms | 12 |
| hypernyms / synonyms / base form | 6 / 2 / 1 |
| proverbs / quotes | 6 / 2 |
| inflection (`variation`) | 6 (miesąc, głowa, lëst, jãzëk, spiéwac, dobri) |
| sound file | 8 (generated mock tones — see "Mock sound files") |

Words without examples simply had no usable source hit; fake sentences are not
generated on purpose.

## Custom queries & endpoints

- `GET /custom-query/word-of-the-day` — random priority entry, changes twice a day,
  returning the word and its definitions — each one a text per language, like any
  other text of the dictionary (see “Texts in four languages”). It deliberately carries
  no entry `note`: the
  frontend card gets the note from the public entry query instead, so neither this
  endpoint, its projection nor `find_word_of_the_day()` had to change
- `GET /custom-query/variation-example/{partOfSpeechSubType}` — sample inflection
- `POST/PUT/DELETE /kashubian-entry/...` — CRUD (Basic auth), sound-file
  upload/download at `/kashubian-entry/{id}/file`. `GET` is public and answers
  with the audio type stored on upload (`Content-Disposition: inline`), because
  players refuse media served as `application/octet-stream`; uploads are checked
  by `AudioTypeValidator` (extension *and* content type must be audio)
