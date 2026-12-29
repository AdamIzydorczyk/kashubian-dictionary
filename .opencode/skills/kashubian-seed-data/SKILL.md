---
name: Kashubian seed data
description: Editing, validating or re-seeding the seed dataset in the entry-implementation module (kashubian-words.json) — seed file format, cross-entry link ordering, variation JSON shapes, sound files, data provenance rules, and the wipe-and-reseed procedure.
---

Rules that apply whenever touching the seed dataset
(`kashubian/modules/context/kashubian-entry/impl/src/main/resources/seed/`)
or the seeder (`.../kotlin/tk/aizydorczyk/kashubian/entry/impl/command/SeedKashubianEntries.kt`).

## Hard constraints (startup fails fast if violated)

- **Cross-entry links must reference earlier words.** `hypernymOf`, `antonymOf`,
  `synonymsOf`, `baseOf`, `relatedTo` name other seed words; the seeder resolves
  them to ids, so a referenced word must appear **earlier in the file** than the
  word referencing it, otherwise startup dies with a "must be created earlier"
  error. When inserting a new word, check every name it references is already
  defined above it.
- **`initializer.size` (`kashubian/config/src/main/resources/application.properties`)
  must stay >= the number
  of entries in the file**, or words get silently dropped.
- **`variation` JSON shape depends on `partOfSpeechSubType`** and must match the
  classes in `kashubian/modules/context/kashubian-entry/out/src/main/kotlin/tk/aizydorczyk/kashubian/entry/out/values/`:
  - nouns → `nounVariation` (case tables), verbs → `presentVariations`/…,
    adjectives → `base`/`comparative`/`superlative`.
  The `CorrectVariationJsonFormatByPartOfSpeechSubType` validator rejects wrong
  shapes on REST create/update, and the frontend renders these exact shapes.

## Data policy — nothing invented

- Every seeded field must come from a real published source; if no source
  exists, leave it `null`. Do not generate fake example sentences or paradigms.
- Sources of record: headwords from the Kashubian Swadesh list (Wiktionary
  `Module:Swadesh/data/csb`) and Polish–Kashubian dictionaries; etymologies
  from pl.wiktionary.org csb sections (CC BY-SA 3.0 — cite in item `note`);
  examples are the shortest real sentence from csb.wikipedia.org articles
  (note cites the article); proverbs/quotes from printed sources; inflection
  only from pl.wiktionary.org `{{odmiana}}`/`{{stopn}}` tables.
- Every seeded entry gets `priority = true` on purpose — `find_word_of_the_day()`
  rotates only over priority entries.
- Exception: `seed/sounds/mock-*.mp3` are deliberately synthetic three-tone
  sequences (md5-of-word based, deterministic), never presented as
  pronunciations. Regenerate with `./scripts/generate-mock-sounds.sh`
  (needs ffmpeg). A seeded `sound` goes through the normal
  `POST /kashubian-entry/{id}/file` flow and is recorded as an
  `UPLOAD_SOUND_FILE` event; paths are relative to the seed directory named above.
  If a real recording appears, add it to `seed/sounds/` and drop
  `"generated": true`.

## Re-seeding after editing the seed JSON

Seeding runs **only when the entry table is empty**; otherwise data is replayed
from the `event` table. To re-seed, wipe the schema first:

```bash
docker exec kas-db psql -U kas -d kas -c \
  'DROP SCHEMA public CASCADE; CREATE SCHEMA public; GRANT ALL ON SCHEMA public TO kas;'
./gradlew bootRun   # re-runs Flyway + seeds all entries
```

Entries are created through `KashubianEntryController`, so the event log stays
complete — do not insert directly into the database.
