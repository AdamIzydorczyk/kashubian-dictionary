# Plan: senses — one shared meaning node, entries link to it

> **Status: proposed (2026-12-29).** The direction (a `sense` entity that holds a definition and is
> shared by the entries that mean the same thing; `meaning` becoming the entry↔sense link with an
> explicit order; translations one row per target word; variants through `word_form`; the event log
> overridden at deploy rather than carried across the shape change; and an editor where every relation
> is assigned by finding, never by retyping) and decisions D1–D11 are a
> proposal for the owner, not yet agreed. The numbers in §0 are measured, not estimated, against the
> live `kas-db` on adam-server on 2026-12-29 — the same corpus as `../db/kas-prod-2026-12-28.dump`.
> This plan deliberately keeps **no backward compatibility**: the GraphQL schema, the REST command
> shapes and the event contract all change once, cleanly, at P4–P5 (D9). That is only affordable
> because the frontend is in this repo and moves in the same phases (P6–P7).

## 0. What the data actually is (measured on `kas-db`, 2026-12-29)

| measured | value |
|---|---|
| entries / meanings | 35 147 / 44 759 — every entry has ≥1 meaning (trigger), every meaning has exactly one definition row and exactly one translation row (data today 1:1), **all text Polish** |
| definition rows vs **distinct** definition texts | 44 759 vs **41 316** |
| exact-duplicate definition groups (≥2 meanings share one text verbatim) | **2 358 groups / 5 711 meanings → 3 353 redundant copies** |
| …of which the group also shares the **same Polish translation** | **1 599 groups**; 919 of them are exact `(definition, translation)` pairs across **different headwords** — the conservative merge core |
| ↳ *corrected by P2:* keyed by (definition, `normalized_polish`) the same corpus gives **921 groups / 2 027 senses / 1 106 copies**, and with the part of speech added **914 / 2 009 / 1 095**; row 4 above counted pairs inside a definition group, not groups. §3 P2 has the table | |
| …of which only the definition matches (different translations) | 759 groups — identical text is **not** proof of identity |
| near-duplicates beyond verbatim (case/whitespace/dot normalization) | +20 groups — the duplicates are copies, not formatting noise |
| extreme groups | `Imię męskie.` ×**273**, `Imię żeńskie.` ×**199**, `Długi i gruby kij…`+`pałka` ×12 (bònnik, dãbówka, karkùlëca…) |
| relations currently sitting **on** duplicated senses | **5 488 examples, 1 258 proverbs, 426 quotes, 174 idioms, 5 711 translation rows, 1 811 synonym links** — each kept per copy |
| two meanings **inside one entry** with identical definitions | **187** groups; empty-string definitions: **91**; empty translation rows: **248** |
| ↳ *corrected by P2:* all 187 pairs have **different** translations, which is why D2, not the merge, decides them (see §3 P2). "Empty translation rows" means rows whose `polish` is blank: **251**; no row is empty in every column. P3 counts from that | |
| ↳ *corrected again by P3:* the count with the migration's own blankness test (`btrim` empty) is **250** in the 1.0.19 state this phase migrates, and 59 of the 91 empty-definition senses hold them; P2's 251 was not counted against that state. §3 P3 and the migration header carry the final number | |
| homograph pairs with identical definitions / same-word same-POS groups | 1 (`spódkã`, already in `../db/homograph-3-identical-definition.csv`) / 16 |
| `translation` | 44 508 Polish / 1 English / 12 German / 0 Ukrainian; **4 325 rows comma-pack several target words** in one cell; the four indexes named `translation_normalized_*` are built on the **raw** columns — `normalized_polish`, the one the `BY_NORMALIZED` criteria query uses, has **no index at all** and none uses `text_pattern_ops` (the defect V1_0_11 fixed for headwords) |
| ↳ *corrected by P3:* the table holds **43 664** rows with **43 400** non-blank Polish values, and the blank 250 are not rows to delete — in the row shape a blank value is simply no row. Cells whose comma split leaves **two or more words** are **4 257**; the migration's loud count of **4 260** asks only that the split leave two or more *raw* parts (a trailing comma counts) and skips the 91 senses P3 deletes — both rules, measured, are in §3 P3. Cells holding parentheses / a slash / a semicolon: **675 / 56 / 25**, deliberately not split | |
| Polish→Kashubian fan-out (why the reverse dictionary is cheap) | 36 054 distinct Polish words, median **1** entry per word, max 15 |
| `synonym` | 3 768 edges; only 1 213 stored mutually; 1 duplicate pair, 1 link whose two ends normalize to the same word; `antonym` 72; `hyperonym_id` **24** rows, depth 1 — the hierarchy is dead code today |
| ↳ *not reproduced by P2:* 0 synonym/antonym edges join a sense to itself, 0 join two senses of one entry, 62 join two homographs of one headword (real edges), 1 929 join senses sharing a translation (tier-2 material). What the merge drops is only what identity makes impossible — §3 P2 | |
| `other` (see-also) | 17 097 rows; 5 duplicate pairs; **46 link to an entry that already normalizes the same**; the most common notes are literally the target headword (`miono`→`jimiã` ×123, `chłop` ×77…) — spelling variants travel as prose |
| sense order | **no order/rank column exists anywhere** (only `form_slot_paradigm.ordering`); sense 1./2./3. is implicit in id order |
| headword markup | `*`-prefixed ×229, punctuation ×144; `normalized_word` shared by different words ×526 (HOMOGRAPH_PLAN §0) |
| event log | 81 948 rows, **every one `event_version = 1`**; the replay already refuses v1 by EVENT_LOG_PLAN D3 — production recovery today *is* the seed + dump, not the log |

Three facts drive the plan. **The duplicates are the same senses, not similar text**: 1 599 groups match on definition *and* translation, and near-normalization finds nothing new — this corpus was authored by copying senses between entries. **The relations already exist per sense**, they are just copied along with it (5 488 examples on duplicated senses) — a shared node costs nothing and reuses them. **The only bridge from the words readers type in Polish into the dictionary is `translation`**, and its indexes answer a question nobody asks while the question the API asks (`normalized_polish` prefix) runs unindexed and misses 4 325 comma-packed rows.

## 1. Vocabulary (what the two words mean after this plan)

* **`sense`** — one distinct meaning: its definitions (all languages), its translations, its hypernym,
  its synonyms/antonyms, its examples/proverbs/quotes/idioms. Shared by every entry that means it.
* **`meaning`** — the link *entry × sense*: “this word has this sense, in this position”. It carries
  `position` and nothing else. A reader still counts a word's senses as 1./2./3. — that count *is*
  `meaning.position`.
* The existing invariants survive unchanged in shape: an entry has ≥1 meaning, a sense has ≥1
  definition (`validate_meaning_definition_exists` moves to the sense insert).

## 2. Decisions

* **D1 — `sense` is a first-class table; `meaning` becomes the link.** `sense(id, hyperonym_id,
  origin)`, `meaning(id, entry_id → kashubian_entry, sense_id → sense, position smallint)`, with
  `UNIQUE(entry_id, sense_id)` and `UNIQUE(entry_id, position)`. `origin` and `hyperonym_id` move to
  `sense` (they describe the meaning, not the pairing; 1 628 origin rows are all etymology of the
  sense). Rejected: a `sense_group` annotation kept beside unchanged `meaning` rows — it keeps the
  3 353 copies, the per-copy relations and the 1:1 translation weld, and the owner explicitly
  accepts a clean break (D9).
* **D2 — merge is tiered, and only tier 1 is automated.** Tier 1 (P2 migration, mechanical):
  verbatim-equal `pl` definition **and** equal `normalized_polish` translation **and** equal part of
  speech → one sense. That is the 919/1 599 core. Tier 2 (editorial, after P2): the 759 def-only
  groups and the 187 within-entry duplicate pairs go out as `../db/sense-merge-candidates.csv` in
  the style of `homograph-*.csv`; the editor merges through the API (P7), not by migration. Nothing
  else merges. A wrong auto-merge is more expensive than a missed one.
* **D3 — merging keeps every relation.** When meanings collapse onto one sense, their
  examples/proverbs/quotes/idioms move under that sense (deduplicated by identical note text), their
  translations deduplicate by `normalized_*`, and their synonym/antonym edges are re-pointed at the
  sense and deduplicated (`UNIQUE(source, target)`, `CHECK(source <> target)`; the 1 junk
  same-normalized link is dropped by the merge). Order: keep the earliest meaning's position per
  entry, renumber contiguously like `V1_0_17` did.
* **D4 — translations become rows in a language.** `translation(id, sense_id, language char(2)
  pl|en|de|uk, text, normalized_text)`, one target word per row. The 4 325 comma-packed cells are
  split by the migration (the split list goes to `../db/sense-translation-split.csv` for review —
  `tedy, więc` shows a comma can be inside a phrase; the split is mechanical, the review is not).
  `normalized_text` gets a btree with `text_pattern_ops` (the V1_0_11 argument applies verbatim);
  the four misnamed indexes on raw columns are dropped. The 248 all-empty rows and the 91 empty
  definitions are deleted/filled in the same pass (an empty definition is not allowed by the
  contract anyway; deleting the row keeps the invariant honest).
* **D5 — spelling variants go through `word_form`, not `other`.** Extend the slot vocabulary with a
  `variant` family (`form_slot`, `form_slot_paradigm`, generated as before): `variant.spelling` holds
  an alternative spelling of the headword, `normalized_form` makes it resolve to the entry through the
  index that already answers inflected-form search — the resolution edge, one hop. The 46 `other`
  rows whose target normalizes identically become `variant.spelling` rows on the *canonical* entry
  and are deleted from `other`; the remaining `other` stays “see also” with `UNIQUE(entry, other)`.
  This is the same move HOMOGRAPH_PLAN made for the numeral: facts become data with a field, prose
  stops carrying them.
* **D6 — the hypernym edge gets a real first use.** The class senses (`Imię męskie.`, `Imię żeńskie.`,
  `Wieś w powiecie…`, `Nazwisko rodowe…`) become one shared sense node each, and the member entries'
  senses point at them via `hyperonym_id`. This is not a new mechanism — `find_hyperonyms`/
  `find_hyponyms` and their GraphQL fields already exist; the merge creates 1 138 real edges where
  472 hand-authored copies used to be. The class-sense linking is a migration over the exact
  definition text (it is verbatim per class), so it is mechanical and auditable.
* **D7 — sense editing: shared means shared, with an explicit fork.** Editing the definition of a
  sense used by N entries edits it for all N — the store does not silently copy-on-write. The editor
  therefore offers both actions deliberately: “edit the shared sense” and “detach: create a new sense
  for this entry only” (D8's `UpdateEntryEvent` covers both: the link row changes `sense_id`, the
  old sense keeps its other links). A sense used by exactly one entry may be updated or deleted with
  the link.
* **D8 — the write path addresses senses by id.** `MeaningDto` carries `senseId` **or** an inline
  `sense` (new sense) — never both; `SenseDto` holds definition, translations (list per language),
  hyperonym, synonyms/antonyms (by sense id), examples etc. New validators: `SenseExists`,
  `PositionDenseFromOne`, `SameSenseNotLinkedTwiceToEntry`; the old `MeaningExists`,
  `HyperonimsCannotRepeatedInMeanings` etc. are re-expressed against senses, not replaced by
  nothing. Event contract becomes **v5**: `CreateEntryEvent`/`UpdateEntryEvent` payloads carry the
  created `senseIds` and the link rows. `ReplayEntryLog` maps v5.
* **D9 — no backward compatibility anywhere, declared once.** GraphQL: `Meaning` splits into
  `Sense` + `MeaningLink`; `KashubianEntry.meanings` stays the entry's ordered senses but each row
  exposes `position` and its `sense`; `findAllMeanings` is replaced by `findAllSenses` (searching
  *meanings*, e.g. “all words whose sense translates as `palka`”, answers through the link);
  `Translation` loses the four wide columns for `language`/`text`/`normalizedText`; new criteria
  `senses.translation` (per language) and a first-class reverse lookup `findEntriesByTranslation(language,
  text)`. REST: one command shape (D8). Deleted without replacement: the wide `Translation` columns,
  the singular `translation` field, `MeaningsCriteriaExpression` as it stood. Kept untouched because
  they are not compatibility compromises but correct names: `word`, `normalized_word`,
  `homograph_number`, `wordForms`, `findFormSlots`, `wordOfTheDay`. The frontend is deployed in the
  same window (P6/P7), which is the whole reason a clean break is affordable.
* **D10 — history override.** The 81 948 v1 event rows cannot reproduce any post-P1 shape, and the
  replay already refuses them (EVENT_LOG_PLAN D3): they are audit, not recovery. At deploy the
  `event` table is **dumped and truncated** (`pg_dump -t public.event` → `/home/aiagent/backups/`,
  then `TRUNCATE` + `setval`), and the store records v5 from then on. Rejected: replaying v1→v5
  (no mapping exists — the payloads predate meanings-own-definitions, let alone senses) and
  synthesizing v5 `CREATE` events from the current state (it would fabricate authors and timestamps
  and fake a recovery guarantee the log never had). The recovery story stays what it already is:
  seed + dump + the v5 log from the reset point.

* **D11 — the editor assigns by finding, never by retyping.** Every assignable thing (a sense to
  link, a hypernym, a synonym/antonym sense, an `other` entry, a variant of an existing spelling)
  is chosen by *searching for it*, never by pasting an id or typing prose that a human later reads
  as a link — the `other`-notes-are-headwords pattern (§0) is what this forbids going forward. The
  API serves this directly (D9's `findAllSenses`/`findEntriesByTranslation`, plus `normalizedWord`
  entry search that already exists); the editor wraps it in one **assignment picker** component:
  debounced type-ahead over definition prefix **and** translation text, pre-filtered by the entry's
  part of speech when the relation cares (a synonym of a noun shouldn't lead with verb senses),
  showing for each candidate its definition, its translations, its POS and its reach (“linked by N
  entries”), paged, keyboard-navigable; chosen items become removable chips with a live link to the
  target. “Create new” is always available but *earned*: on creating a sense whose definition text
  already exists, the backend answers the v5 command with the matching senses first (a soft
  `SenseAlreadyExists` — the command is valid, the response says “did you mean to link one of
  these?”), and the editor shows that prompt before it lets a copy be saved. This is the prevention
  half of the plan: P1–P2 remove the 3 353 copies that exist, D11 is what stops the corpus
  re-growing them — every future author is shown the existing sense at the exact moment they would
  otherwise have typed it again.
  * *Corrected as applied* (owner's interface call, 2026-12-30): “the default act is to link” put
    the decision in what a search happens to find, and the owner — the editor — said the
    interface should ask the person first (“i should have decide first that i want to search or
    add new, seems strange that i first must save to edit new meaning”). A new meaning card now
    opens by asking which act it is — “Choose an existing meaning” or “Write a new meaning” —
    before any text or search; the search branch is unchanged (its earned “create” stays),
    writing opens the form directly. What does **not** move is where the prevention lives: the
    save still answers a verbatim duplicate with “did you mean” (asked and confirmed kept by the
    owner — the intent is the editor's, the duplicate is the dictionary's to point at).
    §3 P11 is the change; nothing in D11's prevention was relaxed.

## 3. Phases

Rules of engagement as in the previous plans: every phase ends with the full gate green
(`DB_URL=jdbc:postgresql://localhost:5555/kas DB_USER=kas DB_PASSWORD=kas ./gradlew clean build bootJar`,
`checkContractBoundary` passing, all specs green plus every spec a phase adds) and is committed;
migrations carry loudness assertions like `V1_0_17` and abort rather than leave a half-moved corpus.
Before deploying any phase to adam-server: the standard backup pass (`/home/aiagent/backups/<date>-kashubian/`).

* **P1 — schema (migration `V1_0_18__sense.sql`).**
  * Create `sense`, rework `meaning` into the link table, move `origin`/`hyperonym_id` to `sense`,
    extend `localized_text` owner values (`'sense'` replaces `'meaning'` for `field='definition'`),
    repoint every relation table's FK (`translation`, `synonym`, `antonym`, `example`, `proverb`,
    `quote`, `idiom`) from `meaning_id` to `sense_id`.
  * 1:1 pass first (mechanical, no merging yet): each existing meaning becomes one sense carrying
    its text/relations; the link keeps `id` pairs stable so the diff of the migration is reviewable.
  * `position` assigned per entry by id order (preserves what readers see today — the same
    “preserve, don't decide” stance as V1_0_17 P1.3), renumbered dense 1..n.
  * Move the invariant triggers: entry-has-a-meaning stays; `validate_meaning_definition_exists`
    becomes a sense-insert check; `delete_localized_text_of` gains the `sense` owner and loses the
    `meaning` definition role.
  * Assertions: entry count unchanged; every old meaning id maps to exactly one (link, sense) pair;
    every entry has ≥1 link, every sense has ≥1 definition; every old definition text survives
    exactly once; positions dense from 1.
  * *Correction as applied* (three things the plan had not thought through, learned by applying
    the migration to `kas-prod` and running the specs):
    * the read model cannot simply re-point a meaning join at `sense`: `fieldToJoinRelations`
      supports **one** join per collection field, so the two hops that name another *meaning*
      (hypernym, synonym/antonym target) are one self-contained predicate over the links —
      `… .id in (select entry_id from meaning where sense_id = … order by meaning.id limit 1)`.
      A predicate, not a join, also because joining a shared sense would multiply the page being
      paged (F6 of VARIATION_PLAN.md). "The entry of the first link" is the same reading
      `find_hyperonyms` gives; showing a shared sense's other entries is a P5/P6 question.
    * the store keeps taking **one** id from `meaning_id_sequence` for both rows of the pair
      until P4 (D8) makes a sense referenceable on its own; `sense_id_sequence` is created and
      moved past the recovered data anyway, so the first unpaired write cannot collide with a
      restored id. Nothing in the store *relies* on that equality — an update resolves the sense
      through the link.
    * `find_hyperonyms`/`find_hyponyms` rename their argument to `sense_id`, and an argument's
      name is part of a function's identity in PostgreSQL: `create or replace` would leave the
      old signature beside the new one, so the migration drops the old signatures first. The same
      lesson in miniature on the test side: `TRUNCATE kashubian_entry CASCADE` no longer reaches
      a sense, so `clear.sql` and the three recovery specs name `sense`.
  * Measured after applying it to the production dump: 35 147 entries, 44 759 senses = 44 759
    links, 44 759 definition rows owned by `sense`, 41 316 distinct texts, zero orphan senses,
    all 35 147 entries' positions dense `1..n` (n ≤ 11) — §0's numbers exactly.
* **P2 — data refactor, tier 1 merge (migration `V1_0_19__sense_merge.sql`, Kotlin where needed).**
  * Within-entry duplicate meanings (187) merge first — same entry, same text: unambiguous.
  * Tier-1 cross-entry merge per D2 (919 exact `(def, translation)` groups first, then the remainder
    of the 1 599 shared-translation groups where POS matches); relations fold per D3.
  * Class-sense sharing per D6 (`Imię męskie.` ×273 → one sense + hypernym edges).
  * Emit the review lists: `../db/sense-merge-candidates.csv` (759 + leftovers),
    `../db/sense-empty-definitions.csv` (91, each with the entry's note as context for the editor).
  * Assertions: distinct-sense count equals the computed expectation; no entry lost a *meaning it
    expressed* (every (old definition text, entry) pair survives through its link); synonym
    self-links = 0; duplicate edges = 0.
  * *Correction as applied* (measured by applying the migration to the dump's copy; the queries are
    `scripts/sense-review.sh --keys`, and the same numbers are in the migration's header):
    * **the key, and what it finds.** Tier 1 = verbatim `pl` definition text + the entry's part of
      speech + the sense's `normalized_polish`, over senses the key can read as one meaning (one
      definition row, one POS, one translation row, non-blank). Counted that way:
      `A. definition text only` 2 358 groups / 5 711 senses / 3 353 copies;
      `B. + translation` 921 / 2 027 / 1 106;
      `C. + part of speech` **914 / 2 009 / 1 095 ← merged**. §0's row 4 (1 599 groups, 919 pairs)
      does not reproduce under any of these readings — it counted pairs *inside* a definition group,
      not groups keyed by (definition, translation); the merge works from B/C. Only the 91
      blank-definition senses are dropped by the guards, which is where the two counts agree.
    * **D6 (class senses) is not applied, and §3's "within-entry duplicates merge first" is not
      unambiguous.** Both were measured before deciding, and the owner chose "skip, queue for the
      editor" on 2026-12-29:
      * `Imię męskie.` is 273 senses over 269 entries and `Imię żeńskie.` 199 over 197, and each of
        those senses carries *its own entry's* Polish name as its translation (Adóm→Adam,
        Òlëwiô→Oliwia). One shared class sense would pile 272 translations on one sense and break
        the reverse dictionary P3/P5 are built on; `findEntriesByTranslation(adam)` would return all
        273. Those 466 entries have four other sense-links between them, so there is no "member
        sense" to hang a hypernym edge on either. The other D6 classes are not verbatim classes at
        all: 39 senses across 26 distinct `Wieś w powiecie…` / `Nazwisko rodowe…` texts.
      * all 187 within-entry pairs have **different** translations under one definition text, so the
        key never takes a pair as a unit — and the merge dropped **zero** links, which is the same
        fact in the corpus's own numbers. Merging a pair would fold two target words into one sense
        and delete a numbered sense a reader sees. D2's "identical text is not proof of identity" is
        the rule that fits the data; §3's bullet does. (24 senses that sat in such a group were
        absorbed into an identical sense *of another entry*; 359 senses in 173 within-entry groups
        are left, and the CSV flags them.)
      * Consequence for P6/P7: the class texts (470 senses over the two verbatim labels — two of the
        472 were ordinary tier-1 copies and merged like any other) and those 173 within-entry groups
        are in `../db/sense-merge-candidates.csv` with a `class-label` / `same-entry` flag, and the
        767 synonym edges that became self-links (below) are pairs of entries that *are* synonyms —
        the reader sees them as "linked by these other entries" (P6) and the editor as picker
        candidates.
    * **What the merge actually did on the dump's copy.** 44 759 → **43 664** senses (1 095 removed
      across 914 groups); links **44 759 unchanged** — no group ever spanned two meanings of one
      entry, so no link collapsed and no position moved (all positions renumbered anyway, dense
      `1..n`, n ≤ 11, zero duplicate `(entry, sense)` pairs). 41 316 distinct definition texts
      unchanged; 43 664 definition rows, one per sense; zero senses without a definition or a link;
      the tier-1 key now finds **0** groups. 1 225 examples, 28 idioms, 221 proverbs and 120 quotes
      moved onto the sense that stays; the dedup removed 325 examples, 19 idioms, 14 proverbs, 24
      quotes — 319/16/13/24 of which the corpus *already* repeated under one single sense, which is
      why the migration reports the two numbers apart. None of them carried a note (asserted).
      `synonym` 3 768 → 2 785: **767 edges became a sense pointing at itself** (two entries whose
      "synonym" was one identical sense) and 216 repeated a pair; `antonym` 72 unchanged. Both
      tables now carry D3's rules — `CHECK (sense_id <> synonym_id)` and a
      `UNIQUE (sense_id, synonym_id)` — so this cannot come back. `hyperonym_id` stays at **24 edges**: one
      pointed a sense at itself and went, and one copy's edge moved to the sense that stayed — the
      migration's own loudness block caught that case (its first version dropped the edge) and gained
      a rule from it. Origins: 1 885 → 1 862, with 6 groups holding two different etymologies
      (the earliest is kept) and 13 groups spelling the translation two ways; both counts are
      reported by the migration and the groups are in the CSV.
    * **§0's "empty translation rows: 248" is not what the table holds**: zero `translation` rows
      are empty in every column; the blank-`polish` count is **250** (P2 first wrote 251; P3's
      migration, which is the code that has to act on it, measures 250 in the 1.0.19 state, and
      §0's second ↳ row carries the correction). P3 counts from that.
    * The review lists come from `scripts/sense-review.sh`; its `--keys` mode prints the table
      quoted above. One query, two states of the corpus: against the **merged** copy it is the
      editor's queue — `../db/sense-merge-candidates.csv`, **4 095 rows** over 1 609 definition
      texts and 3 867 senses, marked `translation-differs` (4 071) or `pos-differs` (24), and
      flagged `class-label` (472 rows), `same-entry` (383) or `multi-linked-sense` (362). Against
      the **unmerged** copy the same query adds the groups the merge takes as `merged-by-tier-1`
      with the sense each keeps — the audit of the decision, **5 711 rows**, written to
      `../db/audit/` so the two files cannot be confused. The script says which of the two it is
      writing, and decides from what the schema *is* (the unique synonym-pair index), not from the
      Flyway history, which only records what was meant to be applied.
      `../db/sense-empty-definitions.csv` is 91 rows, unchanged by the merge, each with its entry's
      note, word forms and translation as context. Columns are documented in the script's header.
  * Measured after applying it to the dump's copy: the §4 data acceptance for P2 — zero groups
    sharing (definition, translation, POS); every (entry, definition text) and every
    (entry, example/idiom/proverb/quote) pair still reachable through a link; every synonym/antonym
    edge that did not become one sense still joins the same two senses. *§4's "distinct definition
    texts == sense count" is not a P2 property* — it is what remains after the editor works the
    tier-2 CSV (1 609 texts, 3 867 senses still shared). It belongs to the end of P7.
  * **No spec and no Kotlin: P2 is only the migration.** Nothing in the read model or the store
    changes, because P1 already made them address senses through the link. The migration's own
    loudness block does run in every test database (Flyway runs it there on an empty corpus, where
    each check is trivially true — which is the empty-corpus case the deploy must also survive);
    what it *decides* is exercised only against the corpus, and the record of that is its notices,
    quoted above.
* **P3 — translations into rows + indexes (migration `V1_0_20__translation_rows.sql`).**
  * Split per D4: language column, one target word per row, comma-split with the review CSV;
    drop empty rows; compute `normalized_text` with the same `normalize()` rules as the search
    side. Delete the misnamed raw-column indexes; create
    `translation_language_normalized_text_index (language, normalized_text text_pattern_ops)`.
  * Assertions: every old non-empty translation value is recoverable from the new rows
    (order-insensitive multiset comparison); row-count delta equals exactly the split count.
  * *Correction as applied* (measured by applying the migration to a copy of the dump at 1.0.19;
    its loudness block re-measures every number it states, and two specs cover what a migration
    cannot see):
    * `normalized_text` forces a second copy of the search rule, and this time it is exact, not
      approximate. `public.normalize_text()` mirrors commons-lang3's `StringUtils.stripAccents`
      step by step — NFKD, the library's own fifteen-character table for letters no normalizer
      reaches, the marks NFKD separated, no whitespace, letters only, lower case, then `ß` to
      `ss`. `unaccent` was tried first and dropped: its dictionary folds letters this scope does
      not own (æ, ø, œ, þ, ı) and it restated a corpus value. Measured over the corpus, the two
      copies agree on **all 244 722 search keys the application wrote**, on the **104 distinct
      characters** that ever reach a normalized column, and on the **154 letters** of the five
      alphabets the rule is written for (Kashubian, Polish, English, German, Ukrainian); every
      Latin letter folds to plain ASCII, no Cyrillic is transliterated, and no key changes under
      a second pass of its own rule. The scope has a known edge, stated not papered over: over
      the rest of the BMP the two rules differ on **1 414 codepoints** — this PostgreSQL's regex
      has no `\p{L}`, and the image's C library answers `[:alpha:]` loosely — none of them in
      the corpus. The only stored key that is not typable on an ASCII keyboard is `lizbonaƒ`
      (U+0192, a typo in the source); both rules keep it, because fixing an author's typo is
      not a normalization's job. The spec `NormalizedTextMatchesTheSearchRule` holds the two
      copies equal over that scope at build time.
    * The rule being written down twice exposed that **the Kotlin copy folded `ß` to `b`**, and
      did it before case folding — `Straße` was stored under a key no reader types. D4 says
      nothing about it; it is fixed with the rule: `ß` → `ss` *after* `lowercase()`, so `ẞ`
      reaches it too and the rule stays idempotent. Measured: **no corpus value holds `ß` or
      `ẞ` anywhere**, so no stored key changed and no data migration was needed; four spec
      expectations (`aoub` → `aouss`) were the only places the old rule still lived.
    * The numbers D4 quoted from §0, re-measured: the table holds **43 664 rows** with **43 400**
      non-blank Polish values, not "44 508 Polish + 248 empty rows"; the **250** blank ones
      produce no rows at all, which is what "delete the empty rows" means in the row shape.
      Cells whose comma split leaves two or more words: **4 257**. The migration's loud block
      reports **4 260** because its test is only that the split leaves two *raw* parts (a
      trailing comma counts): measured with that test the corpus gives **4 267** cells, **8** of
      them under senses the deletions below take, and the seven translation fills of the next
      bullet add one more comma cell — `niedołęga, nezdara` — landing exactly on 4 260. The
      cells holding parentheses / a slash / a semicolon (**675 / 56 / 25**) are not split —
      splitting those would decide what an author wrote as one gloss means — and go to
      `../db/sense-translation-split.csv` flagged `other-separator` beside the split cells.
      Of the parts: **11** empty and **4** word-less (`?`, `-`) produce nothing, **12** exact
      repeats of a word the same sense states are kept once, and **25** pairs differing only by
      case or accents are kept as separate words — that is D2's tier-2 question, not this one.
      The split writes **48 432 rows** (48 419 pl, 1 en, 12 de) over 43 387 senses.
    * The 91 empty definitions: **6 filled** from an event payload, and only when the whole rest
      of the entry agrees with that payload; **85 deleted** — none of them was an entry's only
      sense — taking 85 links, 23 examples, 4 idioms, 2 synonym edges, 85 stated and 59 blank
      translation rows with them; **7** blank Polish translations of surviving senses filled the
      same way. The 13 restored texts with the event ids they came from are in
      `../db/sense-definitions-restored.csv`; `scripts/sense-review.sh --restored` re-derives
      the same list from the migration's own fill queries.
    * P3 must not change what a client reads (that is P5), and the row shape cannot simply be
      joined: a sense now has many rows per language, so a joined `translation` would name one
      paged row per word. The read model answers each language through **one correlated
      subquery** — `string_agg` over that language's rows, `order by id`, which is the order the
      words were written — and `translation.id` is read *through* the rows (the sense's id,
      `limit 1`), so a sense no row speaks for still has no `translation` node. The criteria
      side does join, under an alias per language with the language pinned in the join
      condition: one criterion reaches *any* word of its language and reaches no word of
      another, and a query naming two languages joins each alias once. The write path takes the
      draft's whole cell as one row per language — splitting what an editor types into words is
      P7's editor, not this contract. The spec `TranslationRowsTest` pins all of it: rows per
      language with their keys, the composed single string in write order, counts that count
      entries and not rows, and the absent node.
    * `sense-review.sh` gained `--splits`, `--restored`, and a second state marker — the
      presence of `translation.language`, the schema again, never a version number. `--splits`
      reads either side: before V1_0_20 the cells are the language columns, after it the rows
      recompose into them — 4 863 rows over 4 799 flagged cells before (one row per sense link,
      the merge lists' rule), 4 854 over 4 790 after, the difference exactly the ten flagged
      cells the deleted senses carried plus the one filled cell that appears only after the
      fill. `--keys`, `--candidates`,
      `--empties` and `--restored` read what the old shape held, and say so against a rows-state
      copy instead of quietly computing something with another meaning.
* **P4 — write path + events v5 + history override.**
  * `out/command/`: `SenseDto`, reworked `MeaningDto` (`senseId` | inline `sense`, `position`),
    validators per D8; `KashubianEntryMapper.toDraft`, `DraftNormalization` unchanged in spirit.
  * `SenseAlreadyExists` per D11: not a rejection — a warning attached to an otherwise-valid create
    whose definition text matches existing senses, with those sense ids in the response. Specs: it
    never fires for a create that carries `senseId`; it fires on verbatim-equal and on
    case/whitespace-equal text (the D2 tier-2 key).
  * `KashubianEntryStoreImpl` / `KashubianEntryQuestionsImpl`: sense-aware writes (reuse-or-create,
    fork per D7), sequence handling; `ReplayEntryLog` v5.
  * `CreateEntryEvent`/`UpdateEntryEvent` v5 payloads; at deploy, the D10 dump+truncate of `event`.
  * *Correction as applied* (what this phase found different from the plan, measured):
    * **the assign-or-create shape is the pattern this project already uses, which is what settled
      the DTO question.** Audited before writing: every assignable thing is assigned by one
      `<thing>Id` field on the referrer, guarded by a `<Thing>Exists` validator and a self-guard
      (`OtherDto.entryId` + `EntryExists` + `NotUpdatedEntry`; `SynonymDto.meaningId` +
      `MeaningExists` + `NotMeaningOfUpdatedEntry`; `MeaningDto.hyperonym` + `MeaningExists`), and
      every created thing is a nested content object carrying no id of its own. D8's `MeaningDto`
      is that pattern, with the either/or on the **link** (`senseId` XOR inline `sense`, never
      inside the content). A `SenseDto` naming itself was rejected for the reason D8 states and one
      more: such a field could not tell "do not touch this sense" from "clear its translation
      list", and no payload could ever fill it.
    * **the drafts stopped carrying ids and parents nothing read.** The mapper wrote **9 `id`
      fields and 8 parent pointers** (a `meaning:` on seven child drafts, `kashubianEntry:` on the
      meaning) into **9 draft classes**, and the store re-derived the real ids from its own
      sequences — `MeaningDraft(id = 0)`, `TranslationDraft(id = 0)`, `SynonymDraft.id`, a child
      draft's `meaning:` parent: written, never read. They are gone, so a draft states only what a
      payload states, and the two new ones (`SenseDraft`, `TranslationRowDraft`) have no id field
      to get wrong. `EntryIds` grew `senseIds` alongside `meaningIds` — the ids a v5 payload
      records.
    * **a payload position pairs with the stored link at that position, and dropped links are
      deleted before anything is written.** No link row's position is ever rewritten, so there is
      no unique-index collision to dance around; a payload position with no stored link inserts
      one, a stored link the payload omits is deleted. The delete-first order is not cosmetic:
      writing first put a *detach* through a state where one entry links one sense twice, and
      `meaning_entry_id_sense_id_unique_index` refused it — the spec "detaching a shared sense is
      two saves" failed with `duplicate key value violates unique constraint
      "meaning_entry_id_sense_id_unique_index"` before the reorder. Nothing else depends on it: the
      two constraints that could see an intermediate state (`meaning_after_delete_unlink_sense`,
      `validate_sense_definition_exists`) are `initially deferred` and ask about the state at
      commit.
    * **D7's detach is two saves of D8's two forms, and no third form was invented.** A save can
      keep/edit the sense at a position (describe it) or point the link at another sense that
      exists (name it); "a brand-new sense here, and the old one keeps its other entries" needs
      both, so it is the pair: describe the copy at an extra position, then move the original link
      onto it and drop that position. `SenseLinkingTest` pins that sequence and its result (the
      other entry still means the old sense, nothing is orphaned). Rejected: a `newSense: true`
      modifier on the inline form (a flag deciding what the payload's shape already says) and
      allowing `senseId` + `sense` together — D8's ambiguity, in the other direction.
    * **senses and links take their ids from their own sequences.** The v2 pairing ("one id serves
      the entry, the link and the sense") is dropped: `sense_id_sequence` and
      `meaning_id_sequence` each feed their own rows, and `KashubianEntryHierarchyStore` had to
      stop wrapping every id in `(select sense_id from meaning where id = ?)` — that wrapper was
      right for neither pair of `find_*` functions on its own and answered only while the pairing
      held. Four fixtures (`insert_entry`, `insert_entry_all_fields`, `insert_2_entries`,
      `insert_5_entries_with_assigned_bases_and_derivatives`) wrote sense rows from
      `meaning_id_sequence` and were re-keyed; the first failure said it plainly: `duplicate key
      value violates unique constraint "pk_sense", Detail: Key (id)=(1) already exists`.
    * **the two hierarchy-cycle guards are re-expressed against senses, not deleted** (what D8
      asks for): `HyperonymSenseNotInUpdatedEntrySensesHyponyms` and
      `HyperonymSenseNotSkippingUpdatedEntryChain`, with the port sense-keyed
      (`findSenseIdsOfEntry`/`findHyponymSenses`/`findHyperonymSenses`) and
      `MeaningHierarchyElement` become `SenseHierarchyElement`. Both old guards compared a
      hierarchy id with an *entry or meaning* id, equal only under the pairing; the new ones
      compare sense with sense and entry with entry for what each rule is actually about. The json
      attribute the SQL types carry is still `meaning_id` — `find_hyperonyms`/`find_hyponyms` and
      their two guards are the whole readership, and renaming a composite type's attribute is a
      migration no client asks for.
    * **`DictionaryTextLanguage` gained a `@JsonCreator` for its codes.** Nothing read a language
      *from* json before a `TranslationDto` carried one, and a payload naming a language by its
      code is the only form that matches how P3 stores, indexes and searches it.
    * **the write answers now carry what a client needs to keep editing**: `ResponseDto(entryId,
      meaningIds, senseIds, sensesWithTheSameDefinition)`. D11's warning is asked **before** the
      write, so it can never name a sense this create is making — a spec pins exactly that (one
      entry whose two meanings state the same definition is offered nothing; the next entry that
      states it is offered both ids). `SenseAlreadyExistsWarningTest` pins the rest of D11's
      boundary: never for a link naming a sense, verbatim and case/whitespace-equal Polish text
      both match (the D2 tier-2 key), accents are not folded, a definition in another language has
      no key, and an update is never asked. `SenseLinkingTest` pins the store: linking a sense
      adds no sense row, describing one never reuses one, the shared edit and the fork, position
      pairing, and a sense going with its last link.
    * **the event contract is v5 and v1–v4 are refused by name.** `insert_legacy_v4_event.sql` and
      its spec pin the new refusal (a legacy log of contract version 4), and the create's v5
      payload is asserted field by field against the response that create answered (`senseIds`
      included), because recovery reads the log, not the response.
    * **D10 is a deploy step, not a migration**: `scripts/event-log-reset.sh` reports the version
      histogram, and with `--apply` dumps `public.event` to `/home/aiagent/backups/`, refuses to
      truncate unless the dump holds the row count it counted (and prints the dump's sha256), then
      truncates and sets `event_id_sequence` back to 1, unanswered, and verifies both. The
      sequence is named, not owned by the column — `V1_0_5__event.sql` creates it beside the table
      and the store asks it for ids by name, so the script names it too
      (`pg_get_serial_sequence` would answer null and the reset would fail loudly). Verified, not
      assumed: against the corpus copy it reports **81 948 rows, every one version 1, dated
      2022-10-28 … 2026-12-28** — §0's number reproduced, and nothing written; end to end against
      a scratch database holding three v1 rows, the dump verified at 3 rows, the table emptied and
      the sequence answering 1, and the archived dump restored back into an empty table with the
      same three rows and the same date span. The dev database's log is empty, and the script says
      so and changes nothing.
    * **the measured result of the phase.** The gate is green: **500 PASSED / 0 FAILED** (90 spec
      methods — **18 of them new here** — plus the 410 cases
      `NormalizedTextMatchesTheSearchRule` generates), `bootJar` and `checkContractBoundary`
      included. The write path, the event log and the contract all speak v5 in the same commit, as
      D9 asks: `TranslationDraft`, the five retired validator classes, and `MeaningDto.translation`
      / `MeaningDto.definition` remain only as the names the new guards' KDoc says they re-express
      — in code, nothing outside the read model P5 replaces still reads a meaning as a sense.
* **P5 — read model.** `kashubian_entry.graphqls`: `Sense`, `MeaningLink`, per-language
  `Translation`; `findAllSenses` + criteria; `findEntriesByTranslation` (this is the reverse
  dictionary query, now backed by P3's index); `find_word_of_the_day` reads through links.
  The list queries are specified **as picker endpoints too** (D11): `findAllSenses` must serve
  definition-prefix *and* translation-text search in one criteria call, page, and carry
  `usedByEntries` (a correlated count over the links, the `wordMeaningsCount` pattern) so the
  picker can show reach without a second query per row. Delete the retired shapes outright (the
  `V1_0_16` stance: a field no one reads is a contract nobody sees breaking). Specs replace, not
  duplicate, the old GraphQL fixtures.
  * *Correction as applied* (measured by applying the phase; the deviations from this paragraph
    are recorded here, not smoothed over — the gate ended green at 507 specs, 12-30):
    * **the reverse dictionary is entry-rooted, because paging senses does not answer the
      dictionary.** The plan left `findEntriesByTranslation`'s root open; the honest reader
      question is “which Kashubian words mean *pałka*” — a page of entries. The sense-rooted
      draft (page senses, then their entries) was tried first and did not answer within 60 s
      against the corpus at the current schema (43 579 senses, 44 674 links, 48 432 translation
      rows); the contract ships as the entry delegation
      `findAllKashubianEntries(where.senses.translation[…])` and measures 0.157 ms count plus a
      page read of ~0.06–0.2 ms through `translation_language_normalized_text_index` → `sense_pk`
      → `meaning_sense_id` → `kashubian_entry_pk` (EXPLAIN ANALYZE, kas_p3).
    * **“definition-prefix … hits P1 indexes” (§4) is not a shape any btree can serve, so no
      index was bought for it.** The definition criterion is the substring operator the contract
      already has (`_LIKE` → `ILIKE '%x%'`); measured at corpus scale it is a seq scan of senses
      with one `uq_localized_text_owner_field_language` SubPlan lookup per row: 43 579 index
      searches, 81–102 ms wall (translation half of the same criteria: 0.195 ms, 8 rows). One
      picker round trip ≈ 0.1 s — inside D11's “within one round trip”. `pg_trgm` is the measured
      lever if editors ever say typing feels slow; it is deliberately not installed at 0.1 s.
    * **the part of speech stays off the sense (D1): the D11 pre-filter filters through the link.**
      No `partOfSpeech` on `Sense` or `SenseCriteriaExpressionSimplified`;
      `KashubianEntryCriteriaExpressionSimplified` gains `partOfSpeech`, and a sense search's
      `kashubianEntry` criterion joins *any* entry linking the sense — a sense a noun and a verb
      both mean answers both the NOUN and the VERB pre-filter, a verb-only sense answers only
      VERB (pinned in `SenseReadModelTest`). That is what “POS of a shared sense” honestly is.
    * **one migration the plan did not list: `V1_0_22__meaning_permutation_deferred.sql`.** P4's
      position-addressed pairing (D8) keeps link rows across a save, so relinking an entry so that
      meanings 1. and 2. swap senses passes through a state where two links of one entry
      temporarily name one sense, and the immediate unique index refused it mid-transaction
      (`duplicate key … "meaning_entry_id_sense_id_unique_index"`, Detail: Key
      (entry_id, sense_id)=(1, 3) — measured 2026-12-30 by the first spec that re-linked a saved
      entry). The promise is about the saved state, so the index became a
      `unique (entry_id, sense_id) deferrable initially deferred` constraint, loud-asserted via
      `pg_constraint.condeferrable`.
    * **word-of-the-day reads `position` — and the loudness check uses `pg_cursors`, not
      `pg_cursor`:** no such view exists on PG 18 (measured; the migration documents it).
      `V1_0_21__word_of_the_day_position.sql` returns `meaning.position` ordered by it, and the
      REST `WordOfTheDay` carries `senses: [{position, definition}]` instead of `definitions`;
      verified on the corpus (entry 44 *arbata / harbata* answers position 1 with its definition
      json).
    * **`NodeJoin` separates identity from reader order** (`idColumn` vs `orderColumn`): a link
      list is keyed by `meaning.id` but answered by `meaning.position` — after a merge renumbers
      positions those orders differ (D1). `FinderBase.nodeIdColumns()/nodeIdsOf()` are deleted
      outright (D9). A cost of getting this wrong is recorded as convention: a join map keys by
      the *field's* fully-qualified path, which ends at the field name
      (`…select/KashubianEntry.meanings`, `SensesPaged.select/Sense.translations`) — the first
      draft appended the child type prefix and 12 read-side specs failed on joins-not-found before
      this was pinned.
    * §4's end-to-end check measured on the corpus: typing `palka` reaches 18 entries / 8 senses
      by the normalized-prefix rule through the P3 index, while `normalized_word LIKE 'palka%'`
      matches 0 entries — the reverse dictionary really reads translations, not headwords. The
      “12-word group” of §0 is, after the split, a largest group of **6** words for one
      (sense, language) (three senses at 6, then 5, 5 …); every word of the top group
      individually reaches its sense by its own prefix (9/2/7/8/1/11 entries).
    * Retired and refused, not answered empty (spec-pinned): `findMeaning`, `findAllMeanings`,
      the `Meaning*` GraphQL types, the wide four-language translation columns, and the criteria
      path `meanings:` (now `senses:`; the entry field `meanings` keeps its name and becomes
      `MeaningLink`). `meaning_hierarchy_element` still answers under key `meaning_id` — renaming
      that composite's key would be a schema change the plan does not ask for.
* **P6 — frontend, reader side.** `entry-page`/`word-senses`/`headword-label`: sense numbering
  reads `position`; a shared sense shows its reach (“używane także przez: …” chips via
  `word-pill`, opening those entries); `search-page` gains the **Polsko-kaszubski direction** (a
  language toggle that calls `findEntriesByTranslation` — the payoff of P3/P5, and the one user-facing
  feature this whole plan unlocks).
  * *Correction as applied* (what this phase found different from that paragraph):
    * The toggle was not the change — `search-page` has searched by language since `2098124`, and
      its component needed no edit at all. The reverse direction lives entirely in
      `GraphqlService.findAllEntries`/`suggestWords`: a foreign term with no filter chips asks the
      named query (D9); a term narrowed by chips takes the criteria path
      (`senses.translation.language EQ` + `normalizedText BY_NORMALIZED`), because
      `findEntriesByTranslation` carries no `where`. The UI never pairs a term with chips (chips
      rest while typing), so both paths exist for completeness, and both read the same rows and
      the same `translation_language_normalized_text_index` (P5's picker measured 0.157 ms).
      Suggestions take the reverse leg through `findEntriesByTranslation` too — from the sense
      side a common word answers nothing at all (P5's `palka` measurement).
    * “używane także przez” reads the read model's `usedByEntries` (never counts in the FE) and
      names others by one `findAllKashubianEntries(where.senses.id EQ)` per sense with
      `usedByEntries > 1`, self struck client-side; the csb wording added with this phase,
      “To znaczeni mają téż:”, is flagged for native review.
    * Word of the Day is REST, not GraphQL, and the plan does not name it; P5 changed its shape,
      so the FE model mirrors `senses: [{position, definition}]`. The card renders only word +
      note, so no component changed — the specs moved.
    * `admin/entry-edit-page` is P7's target, but P5's read shape broke its compile: P6 took a
      compile-only adaptation — the read-only relation chips read the link's `.sense`, while the
      write payload still sends the retired `meanings: [{definition …}]` the backend accepts
      until P7 rewrites it.
    * Gate as run in `dictionary-fe`: `ng test` 172/172 green (18 files), `tsc -p tsconfig.app.json
      --noEmit` clean, `npm run build` green. Playwright e2e is deferred: it runs against a live
      dev server and its admin-edit leg needs the P7 editor.
* **P7 — frontend, editor (`admin/entry-edit-page`, `localized-text-fields`).**
  * One **assignment picker** component (D11), built once and used for every assignable thing:
    link a sense, hypernym, synonym/antonym, `other`, and — for variants — a lighter entry-word
    variant of it (`normalizedWord` search). Its three states: typing (debounced type-ahead,
    POS-filtered where the relation cares, candidates show definition + translations + POS +
    “linked by N entries”), chosen (removable chips deep-linking to the target), and
    nothing-found (the create-new affordance, with D11's “did you mean” prompt shown whenever the
    backend's `SenseAlreadyExists` comes back).
  * Meaning editor becomes a **sense picker** first: opening a new meaning starts the picker, not an
    empty definition form — the default act is *assign*, creating is the exception; a badge “shared
    by N entries” on linked senses, with the D7 fork action inline.
  * Ordered list editor for `position` (drag/± like the sense picker the homograph work shipped).
  * Translation editor: rows per language (reusing `localized-text-fields` patterns), one target
    word per row, with the same type-ahead suggesting target words already used by other senses
    (it is the same `findAllSenses`-by-translation query — assigning a sense to a word then starts
    to happen from the translation side too); variant spelling list editor writing
    `variant.spelling` form rows; synonym/antonym pickers address senses and show bidirectionality.
  * The `spódkã` case (1 identical-definition homograph pair, 16 same-POS same-word groups) stays
    visible to the editor as merge candidates — the tooling to fix them is the picker above, not
    another migration.
  * *Correction as applied* (what this phase found different from those paragraphs, `818a45e`):
    * **The definition search is asked in Polish, not in the interface language.** Measured while
      building it (`kas_p3`): 43 579 `localized_text` rows of `sense`/`definition`, every one with
      `language='pl'`, and no sense with a definition in any other language. A picker asking in the
      reader's language would answer “nothing in the dictionary says this” about a dictionary that
      says everything in Polish. `DEFINITION_LANGUAGE` (`localized-text.ts`) states that once;
      `FIRST_CHOICE` stays what it always was — the language a reader is *shown*. The backend's
      `SenseAlreadyExists` keys on the same Polish text, so the search and the warning agree.
    * **D11's “did you mean” is not rendered, because this editor is never told.** It is asked only
      by `KashubianEntryController.create`, and the SPA's only entry write is
      `PUT /kashubian-entry/{id}` — there is no create path to warn about.
      `ResponseDto.sensesWithTheSameDefinition` is modelled and unread. The picker's nothing-found
      state is where creating is offered, and it appears only when the search really came back
      empty; every sense the search *did* find is offered as a link instead.
    * A relation chip deep-links **when the read names an article for that sense**
      (`SenseSimplified.kashubianEntry`, D7). A sense chosen from a type-ahead names none — a
      meaning is not a page — so its chip is plain text until the next read; `entriesMeaningSense`
      (P6's read) is how the editor would name them. The plan's “chips deep-linking to the target”
      is a property of what was read, not of the picker.
    * Bidirectionality is said, not drawn. The editor shows the edges of the sense this entry links
      and states that the edge on the other side belongs to that meaning and is written there (D1:
      edges are per sense). The plan's “show bidirectionality” cannot mean an arrow the contract
      does not have.
    * `position` is edited with ± buttons (the plan allowed drag or ±). The card heading is the
      reader's number and stays 1., 2., 3.; what a move changes is which meaning stands at each of
      them, and the payload numbers the cards where they now stand (D1).
    * Merge candidates are a switch on the sense picker — “only the meanings this word already
      has” — sending `kashubianEntry.word EQ` beside the part-of-speech pre-filter. One GraphQL
      object cannot repeat that key, so the two filters share one `kashubianEntry` object; a sense
      has neither a part of speech nor a word of its own (D1), which the schema's comment says too.
    * The translation row's type-ahead is a list beside the row, not a Material panel. Measured
      with a scratch spec: an input carrying both `formControlName` and `[matAutocomplete]` has its
      value accessor taken over by `MatAutocompleteTrigger`, and the row's stored word never reaches
      the field — the control held `{"language":"pl","text":"księżyc"}` while the input showed
      nothing. A panel would have hidden the values of the very rows this phase exists to fix.
    * **Not built: the `variant.spelling` list editor, because D5 was never scheduled into a
      phase.** Measured (`kas_p3`): 0 of 533 `form_slot` rows match `variant%` — no slot, no
      paradigm row, no GraphQL path for a spelling variant — while `word_form` holds 35 147 rows of
      inflection; and the 46 `other` rows of §0 whose target normalizes identically are still there
      (46, counted over `kashubian_entry.normalized_word`). A row editor would have nothing to
      write. The picker's entry-word mode (`normalizedWord BY_NORMALIZED`) is built and used for
      `see also`; the variant half needs an unplanned backend phase of its own — generate the slot
      family the way V1_0_14 generates the inflection vocabulary, move those rows, and only then
      does the editor have a list to edit.
    * 32 keys were added to all five dictionaries; the csb wording (the picker, the shared-sense
      warning, the fork) is flagged for native review, as P6's was.
    * Gate as run in `dictionary-fe`: `ng test` 216/216 green (20 files — the page's specs were
      rewritten to the P4 payload rather than doubled, and the picker, the translation rows and the
      picker reads got specs of their own), `tsc -p tsconfig.app.json --noEmit` clean,
      `npm run build` green.
    * **The e2e leg that `818a45e` said was deferred has since been run, and it is this phase's own
      proof.** `e2e/word-flow.spec.ts`
      (search a word → open its article → sign in → edit it → save → read it back over GraphQL)
      passed against the running backend: `npx ng e2e` → `1 passed (7.8s)`. What makes it a P7
      check is what the database looked like afterwards: 100 entries, 100 senses and 100 meaning
      links before, **100/100/100 after** — the editor saved an article whose meaning it had not
      touched and the store wrote a link, not a copy of the sense. The note it changed is readable
      in `localized_text` (`e2e checked at …`).
      Two things about running it, both worth knowing next time: the dev schema `kas` will not
      start the app (Flyway refuses it — `Detected resolved migration not applied to database:
      1.0.10`, its history jumps to 1.0.11), so the run used a fresh scratch schema
      (`create database kas_e2e`, `DB_URL=…/kas_e2e`, which migrated to V1_0_22 and self-seeded 100
      words); and the jars are built with the toolchain's JDK 25, not the `java` on `PATH`
      (`UnsupportedClassVersionError` until run with `…/tools/jdk/jdk-25.0.5+8/bin/java`).

* **P8 — spelling variants become forms (D5, unscheduled; added because P7 measured that nothing
  existed to write a variant into).**
  * Backend half, applied first: the vocabulary, the corpus move, the contract change.
    * `values/VariantSpellings.kt` is the field D5 asked for, and `values/LemmaVariation.kt` is the
      class the parts of speech without inflection are read as; both are model classes, so
      `scripts/generate-form-slots.sh` generates the vocabulary from them — `variant`,
      `variant.spelling`, `variant.spellingSecond`, `variant.spellingThird` land in
      `V1_0_23__variant_spelling_vocabulary.sql`, and `V1_0_14__inflection_vocabulary.sql` stays
      byte for byte what it is (applied history; the split of applied and new rows is read back out
      of that file, never kept in a list by hand — re-describing an applied row exits the script).
    * The REST validator's lemma branch reads the variation as `LemmaVariation` like it reads every
      other part of speech; `VARIATION_IS_NOT_NULL` is retired outright (D9) and its message is
      `INCORRECT_LEMMA_VARIATION_JSON_FORMAT`.
    * `V1_0_24__spelling_variants_stop_being_prose.sql` moves the spelling variants of §0 out of
      `other` and onto the article that states them, as `word_form` rows under
      `variant.spelling` — the host is the article the author pointed at, ties broken as V1_0_19
      does — and deletes the see-also rows; the note rows that were the fact in prose go with them
      (`other_delete_localized_text_trigger`). What is and is not a variant is re-derived from the
      data and reported by the loudness block, which also refuses: a pre-existing `variant.%` row,
      a `variation` blob already using `variant` as a key, a group larger than the vocabulary's
      three slots, a variant still left in `other`, any change to meanings/senses/articles.
    * `../db/spelling-variants-moved.csv` lists the deleted rows and the prose notes they carried,
      read from the corpus before the migration (`scripts/try-spelling-variants.sh` writes it and
      runs both migrations against a scratch copy).
  * Editor half (`dictionary-fe`): a variant-spelling list writing `variation.variant` (up to the
    three slots, `VARIANT_SPELLINGS_FULL` at the cap) and `ALSO_SPELLED` on the reader's entry
    page. Its own note follows under the same phase number.
  * *Correction as applied* (measured by applying; the deviations from D5 and from these bullets):
    * **§0's 46 split 16/30, and D5 as written would have deleted 30 real see-alsos.** 46 rows
      connect two articles that normalize the same; 30 of them connect two articles *spelled the
      same* (`bùten` ADVERB → `bùten` PREPOSITION — one spelling, two words, exactly the homograph
      pairs HOMOGRAPH_PLAN numbers) and their note is not a spelling. Only the 16 whose articles are
      spelled differently are variants (`żóden` → `żôden`). The migration moves 16 rows — 14 pairs
      over 28 articles, one `variant.spelling` row on each of the 14 hosts, 16 notes gone with
      their rows — keeps the 30, and `other` goes 17 097 → 17 081. §0 counted rows, not variants.
    * **The family belongs to one paradigm, `lemma` — not to every paradigm.** The first generated
      vocabulary attached it to all 8 (`form_slot_paradigm`: 4 slots × 8 = 32 rows) and
      `applicable_form_slot` answered every inflected part of speech *twice* for it — measured on a
      schema holding those rows: `CONJUGATION_I` got two `variant` rows with two orderings, because
      `paradigm_sub_type` already describes every inflected sub type by `lemma` as well as by its own
      paradigm. The rule the generator now applies: a top-level field every paradigm class declares
      is a family of the word itself, and belongs where `word` already lives — attached once, under
      `lemma`, reaching every part of speech. The vocabulary is 4 `form_slot` + 4
      `form_slot_paradigm` rows; the parity spec mirrors the same rule from the classes
      (`FAMILIES_OF_THE_WORD`), so it cannot pass by copying the rows.
    * **`variant` stays a field of all seven paradigm classes even though the vocabulary states it
      once**, because accepting it for every part of speech is the API contract and the mapper is
      strict — P3's spec measured that a key a class does not declare is refused as that class. The
      family's three fields are what `pk_word_form (kashubian_entry_id, slot)` makes of a list: a
      second spelling is a second name. Measured: no pair of articles states more than one variant
      of another, so `spellingSecond`/`spellingThird` are headroom, said so in the class KDoc.
    * **The analysis corpus still has the `variation` column** — `kas_p3`/`kas_prod`/`kas_merged`
      are copies of a schema that skipped `V1_0_10` (their `word_form` holds only the 35 147 `word`
      rows), so the name-collision argument for the new slot was checked against those blobs: 0 of
      35 147 use `variant`, the 37 top-level keys they do use are all inflection. In the migration
      that check is a nested plpgsql block, because plpgsql compiles the whole condition at parse
      time and a schema where V1_0_10 ran has no `variation` column to parse — the first test run
      failed exactly there (`column "variation" does not exist`).
    * **“the moved rows exist after the migration” cannot be a spec**: Flyway runs before any seed
      a spec could write, and the test schema is empty when V1_0_24 runs. That coverage is the
      loudness block and `scripts/try-spelling-variants.sh` against a copy of `kas_p3`: 14 rows on
      14 hosts, `other` 17 097 → 17 081, `pairs still said as a see-also: 0`. The same run reports
      564 pairs of articles that are spelled differently and normalize to one string with nothing
      connecting them — candidate material for the editor, most of it normalization collisions
      between different words, which is why this file moves none of it (homograph-4.csv's 14 stay
      editorial, and the field to decide with now exists).
    * Specs moved with the contract, not around it: the parity spec walks `LemmaVariation` for the
      lemma paradigm; `MESSAGE_OF_PARADIGM['lemma']` names the class message; the headword spec
      asserts the lemma paradigm holds exactly the headword and that family, once; the vocabulary
      spec asserts the family reaches a verb, an adverb and a preposition exactly once and that a
      part of speech without inflection is its word, the family, and nothing else; a new spec writes
      `żóden` with variant `żôden` and pins the rows, the shared normalization, the read model and
      one result though two rows match (F6); `post_entry_not_null_variation.json` became
      `post_entry_incorrect_lemma_variation.json` (D9). Six label keys
      (`SECTION_VARIANT_SPELLINGS`, `VARIANT_SPELLING`, …) went into all five `dictionary-fe`
      dictionaries first — the generator refuses a label key the dictionaries do not have, and the
      key-parity spec refuses a dictionary missing one.
    * Gate as run: `./gradlew clean build bootJar checkContractBoundary` green (full suite,
      3m 34s). The dev schema `kas` needed `flywayRepair` once — V1_0_23's checksum changed because
      the file was regenerated after its first application, which is the applied-history rule
      working, not the file having been edited.
  * *Correction as applied* — the editor half (`dictionary-fe 4017807`, applied after the backend
    half; what the bullet above planned and what applying it measured):
    * **The generic model had to be told, in one place, that this family is not a paradigm.** The
      plan asked for "a variant-spelling list" and did not say what the existing renderer would
      otherwise do with the 4 rows. The answer: it would have rendered them — three inputs labelled
      *Spelling*, *Spelling form 2*, *Spelling form 3* — inside the inflection section, beside the
      case tables. `formModel`/`readerParadigm` now drop `variant`/`variant.*` at the same line they
      already drop `word` (`HEADWORD_SLOT`), because both are families of the word itself. Measured
      on a `MASCULINE` vocabulary with the family appended: the model keeps its one section and
      renders 0 variant fields, the reader keeps its one case table and renders no extra row.
    * **The editor keeps no count of its own — the vocabulary's 4 rows are the cap.** "Up to the
      three slots" reads like a constant in the component; it is not. `variantFields` reads the
      family out of the answered vocabulary — its fields, their order, their label keys — and
      `admin/variant-spellings.ts` counts those. A fourth spelling is then one field in
      `VariantSpellings.kt` plus a regenerated vocabulary with no frontend change, and the message at
      the cap says that instead of hiding a button.
    * **Prefill and payload go through the same read the inflection fields use.** The editor's rows
      are `entry.wordForms` filtered to the family (`heldVariantSpellings`), which needs no
      vocabulary because the slots' naming order — `variant.spelling` < `variant.spellingSecond` <
      `variant.spellingThird` — is the order to show them in. `buildVariation()` merges the rows
      into `variation.variant` under the names the slots end with, only non-empty ones, and omits
      `variant` entirely when there are none: the mapper is strict, and `wordFormRows` treats an
      empty string as no row. Deleting a row really deletes it, because `writeWordForms` deletes the
      entry's rows and writes the draft's whole.
    * **§4's variant check now has its e2e leg, and it is the proof this half needed.**
      `e2e/variant-spelling.spec.ts` (edit a word → add a spelling → save → read the article →
      search as a reader) passes against the running backend: `npx playwright test --workers=1` →
      `2 passed (12.7s)`, the second test being P7's `word-flow.spec.ts`, which still passes —
      the ordinary edit of an ordinary entry is untouched by this family. What the schema looks
      like afterwards is the finding: entries/senses/meanings **100/100/100 before and after**,
      `other` **10 before and after** (no see-alsos of the seed's words became variants — the boot
      said so, `spelling variants: none in this corpus; 0 see-alsos between homographs of one
      spelling stay`), and `word_form` 131 → 132: one row,
      `variant.spelling | miesac | miesac`, next to `word | miesąc | miesac` — the variant's
      normalization is the headword's own, which is the one hop §4 asks for. The variant the spec
      writes (`miesąc` → `miesac`) is chosen for that: it differs from the word only by an ogonek,
      so `normalize()` erases the difference, exactly as `żóden`/`żôden` in the corpus. Running it
      needed nothing new beyond P7's notes: `kas_e2e` (at 1.0.22) took V1_0_23 and V1_0_24 on boot,
      and the jars still need `tools/jdk/jdk-25.0.5+8/bin/java`.
    * **Reader: one line under the headword, `żôden · żodn`, and no such line when there are none**
      (`ALSO_SPELLED`) — not a table, not a see-also. It is the same fact that makes a reader typing
      any of these land on this article, read back the other way. The editor sits beside the word
      field rather than in the inflection section, and is absent when `findFormSlots` did not answer,
      which is the rule the inflection fields already follow: no slots, nothing to write.
    * 6 keys in all five `dict.*.ts` (30 strings) — the same set the slot generator accepted for the
      vocabulary's label keys; the csb wording (`Wariantë pisanié`, `Inaczej pisóné`) is flagged for
      review by a native speaker.
    * Gate as run: `ng test` 229/229 green in 21 files (at `818a45e`: 216 tests in 20 files; +13 —
      4 that the family stays out of the model and is still read from the vocabulary, 4 for the list
      editor, 3 for the payload, 2 for the reader line), `tsc -p tsconfig.app.json --noEmit` clean,
      `npm run build` green. The first build tipped `entry-edit-page.css` 126 bytes over its 4.00 kB
      budget (4.13 kB), so the variants box joins the framed-editor rules the sound file already uses
      instead of repeating them; the budget is met again.

* **P9 — “did you mean” reaches the screen that writes meanings (D11, unscheduled; added because
  §4's own D11 check was unmet, and P7 had already measured why).**
  * The gap, measured before writing any of it: `sensesWithTheSameDefinition` appears in **0 source
    files** of `dictionary-fe` (it is in 10 spec payloads and in `entry.models.ts`, and nothing
    reads it); `SenseAlreadyExists` is consulted at exactly one place, `KashubianEntryController`'s
    `create` — `update` answered `ResponseDto(entryId, meaningIds, senseIds)` with no fourth field.
    And the edit page never POSTs: every meaning an editor adds to an existing article is a PUT.
    So a warning kept to creates could only ever fire on a screen nobody uses, which is what P7's
    note said in other words (“D11's ‘did you mean’ is not rendered, because this editor is never
    told”).
  * Backend half (`dictionary 998bdb7`): the question is asked of an update as well, with one
    exclusion — the senses this entry already links
    (`KashubianEntryQuestions.senseIdsLinkedByEntry`) are not in the answer. Asked before the
    write, as at a create, so it never names a sense the write is making.
  * `V1_0_25__a_sense_goes_when_its_last_link_moves.sql` — the second half of a rule the schema
    already stated for the first half.
  * Editor half (`dictionary-fe abb95a0`): the ids a save names are read back as senses
    (`graphql.sensesByIds`) and the question is put on the card whose words caused it, with both
    answers offered — link the meaning that was already there, or keep the one just written.
  * *Correction as applied* (measured by applying it; the deviations from D11 and from these
    bullets):
    * **D11's rule “asked only of creates” is what made the feature unreachable, so it is not the
      rule any more.** The reason given for it was sound — an update that describes a definition at
      a position the entry already links is editing a sense, and D7 calls that sharing one — but it
      proved to be the wrong exclusion: the store tells those two acts apart by *position*
      (`writeLinkedSense` vs `writeSense`), and a position rule cannot be asked about before the
      write without reading the entry's links anyway. What is asked now: every description in the
      payload, with the senses this entry already links removed from the **answer**. Same outcome
      for D7's shared edit (the sense being edited names itself, so it is excluded and nothing is
      said), and one outcome the old rule never gave: an edit that rewrites this entry's meaning
      into words another sense already states is answered too — the same duplicate P2's merge
      measured, arriving by another road. Pinned by three specs: a new meaning at a position the
      entry did not have, an unchanged re-save (silent), and an edit into another sense's words.
    * **Answering with ids is right and still needs a read to be useful.** `ResponseDto` carries
      ids, and the criteria that would fetch them can name one id (`NumericCriteria` knows `EQ`) but
      no list — so the editor reads them one at a time (`sensesByIds`, one GraphQL request per id,
      dropping an id that answers nothing because a sense with no links is deleted by the schema).
      An id cannot be weighed by an editor; what decides it is the definition text and the reach
      (`usedByEntries`), and those are what the prompt shows.
    * **Attaching the answer to a card is done with the backend's own key, not with response
      order.** `senseIdsByDefinitionText` matches the Polish definition folded for case and runs of
      whitespace (D2's tier 2), so the frontend folds the same way (`fold` in `entry-edit-page.ts`:
      lower-case, whitespace collapsed) and matches the found sense to the card that wrote those
      words. Zipping the answer against `senseIds` instead would ask the question of whichever card
      the payload happened to list first. A linked card is never asked about — naming a sense chose
      one on purpose — which is also why a fork, whose copy duplicates the sense it came from, stays
      silent: that sense is one of the entry's own.
    * **One migration the plan did not list: `V1_0_25__a_sense_goes_when_its_last_link_moves.sql`.**
      Taking the answer is a link moved: the card stops describing the sense it wrote and names the
      one that was already there. The schema deletes a sense when its last link is *deleted*
      (`meaning_after_delete_unlink_sense`, V1_0_18) — but nothing fired when a link was *moved*, so
      a sense nobody means any more stayed. D7's fork never reached that case because it was written
      for the shared sense, where the others keep their links; D11's answer reaches it on purpose,
      and the copy the editor meant to give up was the whole point. The file reuses the same
      function and the same deferral (`after update of sense_id`, `initially deferred`) rather than
      writing a second rule, and it deletes what the rule has so far never reached. Measured before
      writing it — and this is why it is not a cleanup: `kas_prod` 44 759 senses / **0** unlinked,
      `kas_p3` 43 579 / **0**, `kas_merged` 43 664 / **0**, `kas_e2e` 100 / **0**. Its loudness
      block reports what it deleted and refuses a sense still standing, a link or an article lost,
      and any sense gone that was not an unlinked one. (It also refused once, on its own check:
      `pg_trigger.tgenabled` is `X`/`I` for a constraint trigger, not `O` — the question is whether
      the rule is switched off.)
    * **A check the plan did not name either: `scripts/try-did-you-mean.sh`, the same kind of live
      measure as `try-spelling-variants.sh` of P8.** The specs prove the two halves separately — the
      ask against Testcontainers, the prompt against a mocked HTTP — so nothing had the two in one
      path. This runs the built jar against the scratch schema it migrated and PUTs payloads built
      from the rows, the way the editor does (which needs the paradigm read back from `word_form`
      nested by slot, and `word`/`base` left out of it: those rows are the headword's own, not
      part of the paradigm the payload carries — the validator refuses a payload that puts them in).
      Measured on `kas_e2e` at 1.0.25: an ordinary save of links only answers `[]`; a description
      of words nothing states answers `[]` and makes one sense (100 → 101); the **same entry**
      describing those words again, spelled with different case and spacing, answers `[]` — the
      exclusion of the entry's own senses, live (→ 102); **another** entry describing them with the
      same folded key answers `[106,107]`, both of them (→ 103); taking the answer moves that link
      and the copy it wrote is gone, `the copy 108 still standing: 0` (→ 102) — the first real
      firing of V1_0_25; the cleanup restores 100 senses / 100 links / 331 texts exactly.
    * Both P8 e2e legs still pass over it: `kas_e2e` took V1_0_25 on boot ("senses no entry means:
      0 found, 0 deleted", "a link that moves now unlinks the sense it leaves") and
      `npx playwright test --workers=1` → 2 passed (14.4s). Neither writes a meaning, which is the
      point: an ordinary edit is not asked about.
    * 4 keys in all five `dict.*.ts` (20 strings); the csb wording is flagged with the rest of the
      editor's.
    * Gate as run: backend `./gradlew clean build bootJar checkContractBoundary` green (full suite
      512/512, 4m 15s; 4 new feature methods over `ee73cea`); frontend
      `ng test` 235/235 in 21 files (at `43d2abc`: 229; +6 — 4 driving §4's flow, 2 reading ids
      back), `tsc -p tsconfig.app.json --noEmit` clean, `npm run build` green. The first build
      tipped `entry-edit-page.css` to 4.27 kB against its 4.00 kB component budget; rather than
      raise the budget the sheet was consolidated — three identical heading rules into one, five
      copies of the same quiet text into one, three copies of the same framed box into one, then the
      prompt's own box kept to four rules — and the budget is met.

* **P10 — a second pass over the shape the chain made itself (migration
  `V1_0_26__what_the_split_made_visible.sql`, unscheduled; added because §4's own measure, re-run
  on the rehearsal copy, answered non-zero).**
    * The finding, measured on the restored copy of the production dump after V1_0_18..V1_0_25:
      `V1_0_20` changed what "states the same translation" *is* — one cell text became a set of
      word rows — and P2's merge keyed on the cell. Senses stating identical definitions, POS and
      word **sets**: **13 groups / 26 senses byte-identical; 22 / 44 with the definition folded
      the way P9's editor prompt folds it** (lower case, whitespace collapsed). The clearest one
      is one entry (`mòtór`) holding two word-for-word identical senses (21998, 40848). The pairs
      V1_0_19 could see only as different cells are orderings of one word set (`òkrãcëc, òwinąc`
      vs `òwinąc, òkrãcëc`). The input list is `../db/sense-merge-by-word-set.csv` (44 rows,
      pre-state, one line per sense).
    * The owner was asked (three readings of §4's "zero groups" line: merge by word set / record
      the deviation / byte-exact only) and chose the merge (2026-12-30) — D2's rule, keyed the way
      the rows store identity, so §4's measure answers 0 rather than 22.
    * The file reuses V1_0_19's mechanism whole — earliest id keeps, every relation re-points,
      what one sense makes impossible is dropped, positions renumber dense, the loudness block
      aborts rather than half-merge — with the key redefined to the current shape: one
      non-blank `pl` definition row (folded), one part of speech across the entries linking it,
      and the same set of `(language, normalized word)` rows. The 192 senses that state no
      translation are outside that key; the file says so and touches none. One ordering lesson:
      V1_0_19 *left its constraints standing* (no edge with one sense at both ends, a unique
      index on the pair), and those fire per statement — the first draft re-pointed edges and
      died on the check; the file now computes each edge's effective endpoints first, deletes
      what the merge makes impossible, and only then moves what is left.
    * One preservation check V1_0_19 could not have had: every `(entry, language, normalized
      word)` fact the corpus held still stands through a link — under a word-set key the
      spelling is the one thing that is not a second fact, and groups whose spellings differed
      would be reported (0 groups here: every one of the 22 wrote the same words verbatim).
    * Measured at rehearsal (Postgres 14.5 — production's major — restored from the sha256-verified
      dump, jar at boot): **22 groups, 22 copies removed, 43 579 → 43 557 senses**; 1 link that
      said the same thing twice; 1 quote row the merge brought together; 12 synonym self-links
      and 5 repeated synonym edges; 36 translation rows of merged senses; 0 etymology conflicts,
      0 spelling conflicts. §4's measures after it: zero groups sharing (definition, POS, word
      set), comma-packed and blank translation cells 0, every `normalized_text` present,
      positions dense, 0 entries without a meaning, 0 linking one sense twice, 0 senses without a
      meaning, and the criteria probes still index-scan (`normalized_text` prefix: index-only,
      0.09 ms). The full nine ran from the dump in 2m 01s and the app booted over them.
    * Gate as run: `./gradlew clean build bootJar checkContractBoundary` green, full suite
      512/512 (no new methods — the loudness block is the spec here, as it was for P2 and P3),
      3m 40s; the jar it produced (`784454fc…`) is the byte-identical one rehearsed end to end.

* **P11 — the card asks the editor first (FE only, `dictionary-fe 72c05ad`; unscheduled, the
  owner's interface call against D11 as applied).**
    * What: a new meaning card opens in an `asking` state naming both acts — “Choose an existing
      meaning” (the unchanged D11 picker, its earned create-when-nothing-found intact) or “Write
      a new meaning” (the description form, directly, no search issued). An unanswered card is an
      unchosen card: the save refuses it by name, as before. The save-time “did you mean” stays
      on the explicit-write path too — asked, the owner chose to keep the safety net.
    * Why: with D11's default, the interface decided the act from what a search found, and “first
      must save to edit new meaning” read to the owner as strange; the intent is known before
      typing, so the interface should ask before typing (D11 carries the correction).
    * Measured: 3 keys in all five `dict.*.ts` (csb flagged like the rest of the editor's);
      `ng test` **237/237** in 21 files (was 235; +2 — the intent is asked before anything,
      writing issues no `PickSenses` and still meets the prompt), `tsc -p tsconfig.app.json
      --noEmit` clean, build green with budgets met (no new CSS — the intent row reuses the
      existing action and quiet-text classes). Republished to adam-server the same day:
      `main-GCG2YXKR.js` → `main-TBRFDIKG.js` (`.prev` kept); Chromium over the public host
      signed in, saw the intent asked on entry 18442's edit, opened the definition form (12
      inputs) on “Write a new meaning” with **0** `PickSenses` requests, and wrote nothing.

## 4. Gates and acceptance

* Backend gate per phase (house rule, §3 preamble). Migration assertions per phase (loudness).
* New end-to-end checks at P5: typing `palka` in the reverse search returns the entries whose sense
  translates as *pałka* (the 12-word group, not a subset — proves D4+D5 indexes); typing a variant
  spelling resolves to the canonical entry in one query (P1's 46 + editor-added variants);
  `czë (1..3)` numbering and the day's word read `position`.
* Data acceptance on a restored copy of `kas-prod-2026-12-28.dump`, then on `kas-db` at deploy,
  re-running §0's measures: distinct definition texts == sense count; zero groups of two senses
  sharing (definition, translation, POS); `translation` has zero comma-packed cells and a matched
  index for every criteria query the API can generate.
  * *Correction as applied* — the first clause was never what the plan means, and §0 already said
    why: 759 groups share a definition text with *different* translations, and "identical text is
    not proof of identity" keeps them apart. What is zero is the identity claim, and under
    `V1_0_20`'s shape it reads: zero groups of senses stating one definition (folded as the
    editor's prompt folds it), one POS, and one set of translated words. Measured on the restored
    copy after all nine migrations: senses 43 557, distinct definition texts 41 312 (2 245 rows
    share a text *by design*, none states another sense's whole meaning), **identity groups 0**
    (22 until P10 answered the finding), comma-packed cells 0, blank cells 0, every criteria
    probe index-matched. §3 P10 has the merge itself.
* D11 checks: the picker query answers within one round trip over the full corpus — `findAllSenses`
  by definition prefix and by translation both hit P1/P3 indexes (measured with `EXPLAIN` in the
  gate, the V1_0_11 method); creating a verbatim-duplicate sense through the editor is impossible
  without passing the “did you mean” prompt (an FE spec drives the flow end to end).
* Rollout: dump + verify sha256 → restore locally → run the three migrations + all gates → deploy
  (compose: stop `kas-app`, `pg_restore`, migrations run at boot, event-table dump → TRUNCATE,
  start `kas-app`) → re-measure §0 → frontend bundle per the README recipe. Everything replaced is
  under `/home/aiagent/backups/` first.
  * *Correction as applied* — this is a count, not the method, and §4 is the only place the phases
    left a stale number behind. “The three migrations” became **nine**: `V1_0_18__sense.sql`,
    `V1_0_19__sense_merge.sql`, `V1_0_20__translation_rows.sql` as planned, then
    `V1_0_21__word_of_the_day_position.sql` and `V1_0_22__meaning_permutation_deferred.sql` (both
    recorded under P4/P5 as files the plan did not list), `V1_0_23` and `V1_0_24` (P8),
    `V1_0_25` (P9), and `V1_0_26` (P10). Flyway applies them in that order at boot, which is the
    step above already saying; every one of the nine is loud-asserting, and the files no phase
    foresaw delete only what they first count — `V1_0_25` reports `0 found, 0 deleted` on every
    copy of the corpus, so on the deployed schema it states a rule and changes no rows, while
    `V1_0_26` counts the 22 groups its own chain made visible and merges exactly those.
  * *Rollout as executed* (2026-12-30, adam-server). Backups first: `pg_dump -Fc` of the live
    `kas` (1.0.17, 35 147 entries / 44 759 meanings / 81 948 event rows) to
    `/home/aiagent/backups/2026-12-30-080412-kas-before-1.0.25/` with the compose, Dockerfile,
    old jar and old FE tar beside it (`SHA256SUMS` in that dir); the dump was mirrored to the
    workstation (`kas-adam-2026-12-30-before-1.0.25.dump`, sha `8c5477ff…`). Rehearsal on that
    copy on **Postgres 14.5 — production's major**: the nine ran at one app boot, 2m 01s, every
    loud block as written, and §4's measures came out as §3 P2/P3/P10 state them — which is where
    the 22-groups finding of P10 surfaced and was decided. Deploy: `kas-app` stopped; jar
    `784454fc…` (the gate's, sha-checked in place); the image rebuilt; the nine applied at boot
    07:32–07:34 UTC ("Successfully applied 9 migrations … now at version v1.0.26", 2m 03s); then
    D10 — `scripts/event-log-reset.sh --apply` archived all 81 948 v1 event rows (sha `ef5b8ead…`,
    `/home/aiagent/backups/event-before-v5-2026-12-30T08:34:32.sql`) and truncated the table,
    *after* the migrations because V1_0_20 reads the event log to fill 6 definitions and 7
    translations the corpus left empty. Re-measured on the live schema, identical to the
    rehearsal: 43 557 senses, 0 identity groups, 0 comma-packed cells, positions dense, 0 orphans.
    FE: `ng build --base-href /kashubian/` (737 kB initial raw, 172 kB transferred, entry-edit
    lazy 90.9 kB) swapped into `/var/www/kashubian-fe/kashubian` — `main-K5WIRT5M.js` →
    `main-GCG2YXKR.js`, the replaced tree kept as `kashubian.prev`; the swap was not cosmetic:
    the old bundle queries `meanings { definition }`, which v5 no longer has. Verified in
    Chromium against the public site: entry `czë` renders its numbered senses, the reverse
    dictionary on *pałka* returns the whole word group (every row of it, homographs labelled),
    word-of-the-day answers, and the browser logged zero GraphQL or console errors.

## 5. Risks

* **A wrong tier-1 merge** — mitigated by the strict key (def + translation + POS), the review CSVs
  for everything below it, and D7's fork making un-merging an editorial action, not a migration.
* **Editing a shared sense surprises an editor** — the badge + the explicit fork button are the
  mitigation; without D7's UI this decision would be unsafe.
* **The migrations touch the corpus every screen reads** (three planned, nine by the end of P10 —
  see §4) — the deploy runs them only against a verified restore, and every one is loud-asserting;
  a failed assertion aborts before the app starts.
* **The event log reset loses replayability of pre-2026-12 edits** — already true today (all rows
  are v1, replay refuses them per EVENT_LOG_PLAN D3); D10 only makes the existing fact explicit and
  keeps the rows as a dump.
* **A picker nobody can search well re-creates the duplicate problem at authoring time** — the type-ahead
  must search definition text *and* translations (the two ways an author knows a sense), and the
  corpus is ~41 300 senses: page size small, prefix indexes per §4, POS pre-filtering so results are
  short enough to actually read. If the picker feels worse than typing, editors will type.

## 6. How §0 was measured

Ad-hoc SQL against `kas-db` (adam-server), 2026-12-29 — duplicate groups via exact `group by
localized_text.content` plus a case/whitespace-normalized control pass; the translation-index
finding via `pg_indexes`; relation counts by joining the relation FKs to the duplicate groups; the
`other`-variant pattern by grouping note text. The queries are kept at
`/home/aizy/Projects/kashubian/db/audits/kas-audit{,-2,-3,4}.sql` alongside this plan.

P2's numbers are measured the same way but in the committed, re-runnable form:
`dictionary/scripts/sense-review.sh --keys` (the A/B/C key table) and the same script's two list
modes, against a restore of `../db/kas-prod-2026-12-28.dump` at schema 1.0.18 and at 1.0.19. Where
those numbers disagree with a row of §0, the row is corrected in place.
