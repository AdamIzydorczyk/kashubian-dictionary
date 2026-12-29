# Plan: word forms as rows — replace the `variation` jsonb with `word_form` and a slot vocabulary

> **Status: P1, P2, P3 and P4 done (2026-12-29), the backend half and the frontend half.** The
> whole plan is complete: forms are `word_form` rows, their vocabulary is data
> (`form_slot`/`form_slot_paradigm`, read through `findFormSlots`), the GraphQL `variation` field and
> the `word_forms_json` function are gone, and the frontend renders and edits paradigms from that
> vocabulary instead of keeping its own copy of it. The direction (relational `word_form`,
> the slot vocabulary as a table, this document as the work order) and decisions D1–D8 were agreed
> with the owner on 2026-12-29. The numbers in §0 are measured, not estimated, and how they were
> measured is in §5. Where a phase found a number or an assumption in this document wrong, the text
> was corrected in place and marked *Correction* rather than rewritten.

The inflection paradigm of an entry is one `jsonb` column (`V1_0_0__initdb.sql:10 variation
jsonb`), written whole by the store (`KashubianEntryStoreImpl.kt:201,210`), read whole by the
read model (`GraphQLColumnsAndTables.kt:134 entryVariation()`, `kashubian_entry.graphqls:173
variation: JSON`), shaped only by a hand-written validator
(`entry/out/validators/CorrectVariationJsonFormatByPartOfSpeechSubType.kt`) and mirrored twice
more in the frontend. This plan moves that data into rows and makes its vocabulary data too.
It deliberately moves **no contract** on the way: the REST DTO, the v3 event payloads, the seed
file, `ReplayEntryLog` and the GraphQL `variation` field keep their exact shapes until P4,
where the JSON field is retired on purpose. The one exception is the `variation` *criterion*
(a GraphQL input field with no consumer), which goes in P1 — recorded as D7.

The reason is not purity. §0 measured it: the paradigm is a fixed sparse grid with a closed
vocabulary (510 slots, depth ≤ 2, ~94 % of the stored values are empty strings), and it holds
104 538 spellings that the dictionary cannot look up.

## 0. What the data actually is (measured on `../db/kas-prod-2026-12-28.dump`)

| measured | value |
|---|---|
| entries / entries carrying a variation | 35 147 / 34 691 |
| non-empty form values inside those blobs | 198 330 (≈ 5.7 per entry) |
| **distinct strings that are not the entry's own headword** | **104 538** |
| average `variation` value | 3.3 KB of text (max 16.7 KB); `kashubian_entry` totals 35 MB |
| leaf values that are empty strings | 3 397 100 of 3 595 430 (≈ 94 %) — a blob writes out every table of its model in full; there is not a single JSON `null` in the corpus |
| slot paths declared by `entry/out/values/*.kt` | 510 (noun 14, verb 373, adjective 39, numeral 39, adjective pronoun 35, noun pronoun 14, adverb 3) |
| slot paths holding data in production | 460 — **all 460 inside the declared 510**, depth ≤ 2, 37 top-level keys |

Per part-of-speech sub type: nouns 131 434 values over 14 slots (the whole case table),
inflective adjectives 57 314 over 39, verbs 8 693, the rest in the hundreds. The declared set
is never exceeded, so **the move loses nothing** — which is also what makes rows safe: the
vocabulary is closed, and nothing document-shaped is lost by naming the slots.

Two consequences drive the phases: the paradigm cannot be queried at all (F1), and every read
of an entry pays 3.3 KB of mostly-nothing (F2).

## 1. Findings

| # | Finding | Fixed in |
|---|---|---|
| F1 | An inflected form is not a lookup key. The search path is `normalizedWord BY_NORMALIZED` only (`../dictionary-fe/src/app/modules/entry/graphql.service.ts:118`); the 104 538 non-headword spellings live inside blobs | P2 |
| F2 | `entryVariation()` selects the whole blob into every page and every detail read: 3.3 KB per entry, of which ~94 % is empty-string placeholders for forms that do not exist | P1 |
| F3 | The slot vocabulary is written three times and checked nowhere: `entry/out/values/*.kt` (510 paths), `../dictionary-fe/src/app/modules/entry/admin/variation.models.ts` (359 lines of field tables + `kindForSubType`), `entry-page.ts` `CASE_KEYS`/`PERSON_KEYS` plus the `CASE_*`/`PERSON_*` keys of five i18n dicts | P3, P4 |
| F4 | The database has no idea what a paradigm is: no constraint separates a case table from a typo, and the only query surface (`variation: JsonCriteria` → `BY_JSON` containment, `AllFinderBase.jsonContains`) has no consumer — `BY_JSON` appears nowhere in `../dictionary-fe/src` | P1, P3 |
| F5 | One case form means rewriting and re-recording the whole paradigm. Kept: the aggregate is the unit of the event contract (D8); per-form events would be a v4 payload contract and are out of scope | recorded, not fixed |
| F6 | `AllFinderBase.countEntriesIfPaginationFieldsExists` counts **rows**, while the page of ids is taken with `selectDistinct` (`AllFinderBase.kt:96-131`). A criterion joining a child table already miscounts today; a join on `word_form` would count an entry once per matching form | P2 |
| F7 | `GET /custom-query/variation-example/{partOfSpeechSubType}` (`CustomQueryController.kt:22`, `ExampleVariationsGenerator`) answers a *fake* EasyRandom paradigm, and its real purpose is "tell the client a shape it cannot see". No consumer: `variation-example` appears nowhere in `../dictionary-fe/src` | P3 |
| F8 | The `values/` classes, the validator's sub type → class map and the frontend's field table can drift apart silently | P3 (parity specs) |
| F9 | `normalized*` columns are derived in Kotlin (`shared/Extensions.kt normalize()`, applied by `entry/impl/mapping/DraftNormalization.kt`). A SQL backfill of a normalized column would be a second implementation of that one rule | P1 (D4) |
| F10 | A `BY_NORMALIZED` search is a sequential scan today, index unused: under the database's `en_US.utf8` collation a plain btree cannot serve `LIKE 'x%'` — measured on the dump, `explain select id from kashubian_entry where normalized_word like 'wod%'` → `Seq Scan`, and with an index on `(normalized_word text_pattern_ops)` the same statement becomes an `Index Scan`. At 35 k entries it is survivable; over ~233 k form rows (P2) it is not | P2 |

## 2. Decisions

* **D1 — rows, not jsonb, not a projection alongside it.** One row per (entry, slot, form).
  Rejected: keeping the blob and adding a derived form index (two representations of one fact —
  the thing `V1_0_8__localized_text.sql` refused for texts: "one place for this text, not two");
  one wide table per part of speech (≈ 500 slots spread over eight shapes, a DDL change for
  every paradigm-shape change); paradigm templates by inflection class (needs an inflection
  engine and a published source per class — the seed data policy says nothing invented. Reachable
  later *on top of* rows, not instead of them).
* **D2 — the store keeps receiving the paradigm as one `ObjectNode`.** `KashubianEntryDraft.variation`
  and `KashubianEntryDto.variation` do not change; the store flattens the tree generically
  (dotted slot paths) and composes it back. A typed model at the store edge would need an edge
  from `:persistence:impl` to `:kashubian-entry:out` — `checkContractBoundary` would rightly
  refuse it, and the flattening needs no dictionary knowledge anyway.
* **D3 — the vocabulary becomes data**: `inflection_paradigm` (noun, verb, adjective, numeral,
  noun pronoun, adjective pronoun, adverb, plus `lemma` for the headword row of D6),
  `paradigm_sub_type` (the table the validator's `when` implements), `form_slot` (slot path,
  paradigm, `label_key`, render kind, order).
  *Correction, built:* the paradigm and the order are not columns of `form_slot` — one path can
  belong to several paradigms and stands in a different place in each, so they are a row of
  `form_slot_paradigm` (slot, paradigm, ordering); and `form_slot` holds the 22 group rows above the
  leaves too, so that a section and its title are data (F3, P4). Reading the vocabulary of one part
  of speech is the `applicable_form_slot` view.
  Seeded by a generated migration in P3 from the model classes, with two parity specs (F8):
  reflection over `values/` ≡ `form_slot`, and the validator's map ≡ `paradigm_sub_type`.
  None of the three carries a surrogate id: `form_slot` is keyed by its `slot`,
  `inflection_paradigm` by its name, `paradigm_sub_type` by (paradigm, sub type) — a deviation
  from the id-plus-sequence habit of this schema, deliberate: this is fixed data addressed by
  name, and nothing in the code should be able to point at a stale id.
* **D4 — normalization for the backfill runs in Kotlin.** The Flyway Java migration of P1
  (`V1_0_10__backfill_word_forms`, in `:persistence:impl`, which already depends on
  `:modules:shared`) writes rows with `shared.normalize()` — one implementation of the rule.
  Rejected: a SQL twin with `translate()`/`unaccent()` (a second rule to keep in sync, F9). The
  *criteria* keep normalizing the search term in Kotlin as they do today
  (`AllFinderBase.prepareCondition`, `.BY_NORMALIZED`), so no SQL normalize is needed at all.
* **D5 — read model in P1 composes the identical JSON from rows** in SQL
  (`word_forms_json(entry_id)`, selected under the existing `entry_variation` alias —
  `localized_json()` in `V1_0_8` is the precedent), so `KashubianEntryQueryRelations`,
  `KashubianEntryGraphQLMapper:352` and the two `find_*_all_fields.graphql` fixtures stay as
  they are. The trap to avoid in that function: several rows share one parent key
  (`nounVariation.…`), so the parent objects must be built by grouping first and only then
  merged with the top-level scalars — a plain `jsonb_object_agg(split_part(…))` overwrites.
* **D6 — the headword is also a form row** (`slot = 'word'`): `kashubian_entry.word` /
  `normalized_word` stay the source of the headword, and the store writes the matching row from
  the same draft. "Find the Kashubian word a reader typed" then becomes one indexed predicate
  over ~233 k rows instead of an OR the criteria machinery does not have (criteria are AND-only,
  `AllFinderBase.prepareWheresWithJoins`). Rejected: the frontend running two searches and
  merging pages; a `/custom-query/find-by-form` endpoint; adding an OR operator to the shared
  criteria machinery.
* **D7 — GraphQL keeps `variation: JSON` through P3** (composed from rows) and drops it in P4,
  when the frontend is switched to the typed relations. The *criterion* `variation: JsonCriteria`
  goes in P1: no consumer (F4), and `bases`/`derivatives` `JsonCriteria` — the jsonb hierarchy
  columns built by `find_bases`/`find_derivatives` — are a different thing and stay.
* **D8 — the event contract stays v3.** Payloads carry the paradigm object as they do now; only
  its storage changes. `ReplayEntryLog`, `SeedKashubianEntries` and `kashubian-words.json` are
  untouched by every phase.

## 3. Phases

* **P1 — the data moves, nothing else does.** *(done; two corrections to this text, marked below,
  were learned from the corpus itself)*
  * `V1_0_9__word_form.sql`:
    ```sql
    create table public.word_form (
        kashubian_entry_id bigint not null,
        slot varchar(128) not null,           -- 'nounVariation.genitivePlural', 'infinitive', …
        form text not null,
        normalized_form text,                 -- not null once the backfill has run (D4)
        constraint pk_word_form primary key (kashubian_entry_id, slot),
        constraint fk_word_form_kashubian_entry foreign key (kashubian_entry_id)
            references public.kashubian_entry(id) on delete cascade on update restrict
    );
    ```
    *Correction, measured on the dump:* the plan said `varchar(64)`. The longest slot path the
    corpus holds is 70 characters (`passiveAdjectiveParticipleVariationsSecond.
    instrumentalPluralMasculine`), and 460 distinct paths exist, so the column is `varchar(128)`
    with headroom only for vocabulary the model classes add in P3. `V1_0_9` also defines
    `public.word_forms_json(bigint)`, the SQL side of D5.
    A real foreign key with `on delete cascade` — the `(owner_table, owner_id)` + nine-trigger
    shape of `localized_text` is only needed there because that owner is polymorphic. `slot` is
    unconstrained in this phase on purpose: the vocabulary arrives in P3, and the `alter table
    add constraint` there is the moment the corpus proves the generated vocabulary complete.
  * `V1_0_10__backfill_word_forms` (a Flyway Java migration — a Kotlin class
    `V1_0_10__Backfill_word_forms` extending `BaseJavaMigration`, in
    `:persistence:impl/src/main/kotlin/…`; that module needs `flyway-core` as a compile-only
    dependency to see the base class): for every entry, flatten `variation` (generic dotted
    walk, keeping only non-empty strings — the corpus spells absent forms as `""`, never as
    `null`), normalize with `shared.normalize()`, insert; then, **in the same migration**,
    `set not null` on `normalized_form`, `create index word_form_normalized_form_index on
    word_form (normalized_form text_pattern_ops)` (F10 — the operator class is not decoration,
    see P2), and `alter table kashubian_entry drop column variation`. Before the drop it
    verifies itself and aborts the deploy rather than half-moving the schema (the loud-failure
    rule of the event plan): the inserted row count must equal the number of non-empty leaf
    values counted before the move (198 330 on the production corpus), every slot must be a
    dotted path of identifiers that fits the column (the vocabulary does not exist yet in this
    phase — P3's foreign key is what proves it complete), no (entry, slot) may repeat, and
    `word_forms_json(id) = variation::jsonb` must hold for all 34 691 entries.
    *Correction, measured on the dump:* that last equality cannot hold. 94 % of the blob's leaves
    are `""` (§0/F2), and those are not rows, so the composition is the blob **with its empty
    strings removed** — which is the tree the read model already answers with, because
    `ObjectNode.put(field, "")` … is exactly what the old column returned as `""`. What the
    migration therefore checks is the identity that matters: `word_forms_json(id)` must equal the
    tree the Kotlin flattener just moved, for every entry (`left join` over a temp table of those
    expected trees, `is distinct from`, zero allowed), and the row count must equal the §5 SQL walk
    of non-empty leaf values. On `kas-prod-2026-12-28.dump` that is 198 330 rows over 19 742
    entries — the other 14 949 blobs hold nothing but empty strings — 460 distinct slots, longest
    slot 70 characters, longest form 80, 315 rows whose normalized text is empty (`-` and `- ` are
    real forms), 5.5 s for the whole migration.
    *Correction, discovered in the build:* the Flyway Gradle plugin 13.15.0 has no
    `javaMigrations`/`classpath` property, so `flywayMigrate` (the codegen path) cannot load a Java
    migration at all. The recorded fallback applies with one adjustment: the migration stays one
    unit, and it becomes a **Spring bean** (`@Component`, `:persistence:impl`), because Boot's
    `FlywayAutoConfiguration` collects `ObjectProvider<JavaMigration>` beans — so the application
    runs the move at startup, before the store or any read touches the schema, and it is ordered
    above `V1_0_9` so the column can never be dropped before its rows exist.
    If the module layout makes a Java migration awkward, the recorded fallback is a one-off
    backfill run by the application once at startup before the drop lands in a following
    migration — same rule applied in Kotlin, same loudness, two migrations instead of one.
  * Rollback stance, stated once: no down migration; `../db/kas-prod-*.dump` is the recovery
    point, as with the `localized_text` move.
  * Store: `setEntryFields` no longer touches `VARIATION`; a `writeWordForms(entryId, variation)`
    sits beside `writeLocalizedText` (delete the entry's rows, insert the non-empty leaves —
    forms are keyed by slot, so there is nothing to reconcile positionally). Nothing is added to
    `moveIdSequencesPastStoredIds`: `word_form` takes no id from a sequence — its primary key is
    the composite above.
  * Read: `entryVariation()` becomes the `word_forms_json(…)` scalar (D5). The *criterion* goes:
    `variation: JsonCriteria` out of `KashubianEntryCriteriaExpression` in
    `kashubian_entry.graphqls`, `variation` out of the criteria class
    `entry/out/graph/criteria/KashubianEntryCriteriaExpression.kt`, and with it the
    `CRITERIA_FIELDS` entry at `KashubianEntryQueryRelations.kt:357` — that entry is what makes
    the criterion resolvable at all, since `CRITERIA_TO_COLUMN_RELATIONS_WITH_JOIN` (:520) only
    expands every registered path over the operator suffixes. `bases`/`derivatives` keep their
    `.BY_JSON`.
  * Specs: every existing spec passes untouched — the GraphQL `variation` responses being
    byte-identical *is* the test (F2's payload drop is visible in the logged SQL, not in the
    contract). New: write a paradigm → read it back equal; a v3 `CREATE_ENTRY` replay produces
    rows; deleting an entry deletes its rows; `word_forms_json` merges parents correctly
    (two case tables under one parent, plus top-level scalars).
* **P2 — the lookup a dictionary needs (F1, F6).** *(done; three corrections, marked below)*
  * The store writes the lemma row too (`slot = 'word'`, D6) on create and update.
  * Criteria: `WordFormsCriteriaExpression { normalizedForm: NormalizedCriteria }` on
    `KashubianEntryCriteriaExpression`, with the join relations in
    `entry/impl/graph/KashubianEntryQueryRelations.kt` — `TranslationCriteriaExpression` is the
    shape to copy.
  * Fix `countEntriesIfPaginationFieldsExists` to count distinct ids whenever a criterion joined
    a child table (F6), with a spec pinning `total` for a criterion matching two child rows.
  * Make the lookup actually use an index (F10): the form index is created with
    `text_pattern_ops` (done in P1's migration), and `V1_0_11__form_search_index.sql` replaces
    `kashubian_entry_normalized_word_index` with a `text_pattern_ops` one — measured on the dump,
    that search is a `Seq Scan` today and an `Index Scan` with the operator class. Gate: `explain`
    of both searches shows an index scan. The reason belongs in the migration comment: `LIKE
    '…%'` cannot use a plain btree under the database's `en_US.utf8` collation.
  * Frontend: `searchWhere('kas', term)` in `graphql.service.ts` uses the form criterion; the
    suggestion queries keep their shape (they return the matched entry's `word`).
  * Acceptance on the restored dump: entries reachable by an inflected form go from 0 to the
    corpus number, and a probe for a real inflected form (e.g. a genitive plural in the corpus)
    returns its lemma.

  Two things this phase found out that the plan did not say:

  * *Correction — the headword row is not only written from now on, it has to be written for what
    already exists.* `V1_0_13__headword_form_rows.sql` inserts `(id, 'word', word,
    normalized_word)` for every entry, or an upgraded database would answer an inflected form and
    stop answering the word itself — the opposite of the phase. It is plain SQL: `normalized_word`
    is that entry's word already run through `shared.normalize()`, so reading it duplicates no rule
    (D4 is about *implementing* that rule twice, not about reading a derived column).
  * *Correction — `word_forms_json` must skip the headword row.* The first P2 spec wrote a headword
    and the read model answered the paradigm with a `"word"` key no client had ever seen: D5's
    “identical JSON until P4” and D6's “the headword is a form row” collide in that one function.
    `V1_0_12__word_forms_json_is_the_paradigm.sql` redefines it to compose every form row except
    the headword's (safe: no declared or corpus slot is named `word`), and the digest proves the
    point — the md5 over `(id, word_forms_json(id))` over all 35 147 entries is **the same value
    measured after P1** (`010255c5e637de5c279aadb4b656559e`) on both Postgres versions, with 35 147
    headword rows added underneath. The typed `wordForms` relation of P3 reads rows, and there the
    headword row is included on purpose.
  * Criteria: `wordForms { normalizedForm: BY_NORMALIZED }` — the input type,
    `WordFormsCriteriaExpression` in `entry/out/graph/criteria/`, and one `CRITERIA_FIELDS` entry
    joining `word_form`. The term is still normalized by `AllFinderBase.prepareCondition` (D4), and
    the existing `normalizedWord: NormalizedCriteria` criterion is untouched.
  * F6 is fixed in `countEntriesIfPaginationFieldsExists`: `countDistinct(idField())` as soon as any
    criterion joined a child table, plain `count()` otherwise (over a primary key the distinct
    counts the same rows, more slowly). Spec: a term matching the headword and several forms of one
    entry gives `total == 1` and one row.
  * F10 measured on the dump, on 14.5 and on 18.6: `normalized_word like 'wod%'` is an
    `Index Scan using kashubian_entry_normalized_word_index` after `V1_0_11`, and
    `normalized_form like 'wod%'` an `Index Scan using word_form_normalized_form_index`. No spec
    pins `EXPLAIN` — with ten rows in a Testcontainers database the planner's choice is not the
    thing being pinned — so the index plan is verified on the corpus, as recorded here.
  * Frontend: `searchWhere('kas', term)` is `{ wordForms: { normalizedForm: { BY_NORMALIZED: term } } }`;
    the 108 frontend specs pass after the four that pinned the old shape were updated. **Deliberate
    omission, recorded rather than forgotten**: the word-*suggestion* queries still filter on
    `normalizedWord`, so typing an inflected form finds entries but offers no autocomplete entry for
    it. It is one line to change; the plan scopes it out of P2. Revisit it in the P4 frontend pass.
  * Build consequence of P2's own migration: once a newer SQL migration is resolved locally,
    `flywayMigrate` stops merely warning about the invisible Java migration and fails validation
    (“Detected applied migration not resolved locally: 1.0.10”) on any database the application
    migrated. `ignoreMigrationPatterns = ["*:missing"]` on that one Gradle task is the fix — the
    application's own Flyway run, and every spec's fresh database, still validate everything.
  * Measured acceptance, on the restored dump as migrated by the built jar (233 477 rows =
    198 330 forms + 35 147 headwords, 461 slots, no headword row differing from its columns):
    `frizjerow` finds `frizjéra`, `plotow` finds `plôta / plata`, `babiol` finds `babiec` — through
    the running application and its GraphQL criterion, where the headword-only search returned
    nothing for all three; 11 870 entries are reachable by a six-character prefix of one of their
    forms while no headword in the corpus starts with that prefix.
  * P3's vocabulary migration is `V1_0_14__inflection_vocabulary.sql` now: 1.0.12 and 1.0.13 were
    taken by the two corrections above.
* **P3 — the vocabulary becomes data, backend only (F3-partial, F4, F7, F8).** *(done; three
  corrections to this text, marked below, and one measurement P4 should read before it starts)*
  * `scripts/generate-form-slots.sh` (the `scripts/generate-mock-sounds.sh` precedent) walks
    `entry/out/values/*.kt` and writes `V1_0_14__inflection_vocabulary.sql`: `inflection_paradigm`,
    `paradigm_sub_type`, the 510 `form_slot` rows of those classes (each with a `label_key` taken
    from the frontend's existing i18n keys — see D3 — a render kind and an order), plus the lemma
    row below, then `alter table word_form add
    constraint fk_word_form_slot foreign key (slot) references form_slot (slot)`.
  * *Correction, built:* **533 rows, not 510.** The 510 are the leaves; the paths above them
    (`pastVariations`, `gerundiumVariations`, …) are 22 more rows, so that the grouping and the
    section titles are data too — F3 is that the frontend's field tables can be deleted, and those
    tables carry the section titles and the order. `render_kind` says which is which (`section`,
    `text`, `choice`; `choice` is the one enum-valued field, `gerundiumGrammaticalType`). What the
    migration inserts: 533 slots, 540 slot/paradigm pairs, 38 paradigm/sub type pairs, 8 paradigms.
    The generator prints those counts, and with `SLOT_CORPUS_FILE` (a `select distinct slot` listing
    — psql is not on every host) it prints the corpus diff too: 461 slots in use, **0 outside the
    vocabulary**, 50 declared and unused. Regenerating over the corpus gives no diff.
  * *Correction, built:* **`ordering` is a column of `form_slot_paradigm`, not of `form_slot`.** The
    plan put it on the slot, but a shared path stands in a different place in each paradigm:
    `base`/`comparative`/`superlative`/`inAssemblies` are fields of adjective, numeral and adverb
    alike, in three different orders. The pair is the only place an order can mean anything.
    `ordering` is the 0-based index among siblings under the same parent — the order the model class
    declares its properties in.
  * The read side of the vocabulary is `V1_0_15__applicable_form_slot.sql`: **a view**, `(sub_type,
    slot, label_key, render_kind, ordering)`, over `paradigm_sub_type` ⋈ `form_slot_paradigm` ⋈
    `form_slot`. It exists so that “the slots of this entry’s part of speech” is one join on a column
    the entry already has. There is deliberately **no `paradigm` column**: the sub type already
    determines it, and a column repeating a derivable fact is a second thing to keep true.
  * The extra row is the headword: a `lemma` paradigm carrying slot `word` and applicable to
    every sub type, so the foreign key and the applicability trigger below hold for the lemma row
    P2 introduced (D6) as well. Its `label_key` is empty — the entry's word is the label.
  * A deferred constraint trigger rejects a form row whose slot's paradigm is not applicable to
    its entry's sub type, through `paradigm_sub_type` — the invariant the jsonb column could
    never state (F4). Deferred for the usual reason here: the store writes rows one by one
    inside one transaction.
  * *Correction, found by the replay spec:* the trigger returns early when the row’s **entry no
    longer exists**. A deferred trigger is asked at commit, and PostgreSQL keeps the pending event for
    a row that was inserted and then removed — including by `on delete cascade`. `EventLogReplayTest`
    deletes and rewrites an entry inside one transaction, and the commit then answered `the form of
    slot word is not a form of a <NULL> entry`: a row of a missing entry is no longer a form of
    anything, so there is no paradigm to compare it with.
  * A stricter applicability per conjugation is explicitly **not** claimed: the corpus shows
    `CONJUGATION_III` entries using 321 slots where `CONJUGATION_II` entries use 29, which is a
    fact about the sources, not a rule to invent (data policy). Applicability is seeded from the
    model classes; narrowing it needs a published source.
  * *Measured while P1 moved the data, because it decides whether P3's foreign key can work at
    all:* the seven `values/` classes declare **510 distinct** slot paths (517 counting the paths
    the seven classes repeat — the plan's 510 is the distinct count and is right), at depth ≤ 2 and
    at most 70 characters, which is the same 70 the corpus holds and is what sizes `slot`. All 460
    slots the corpus uses are among those 510, so `fk_word_form_slot` rejects nothing that already
    exists; 50 declared slots are used by no entry, all of them under
    `prePastSecondVariations` (21), `futureComplexVariationsSecond` (21),
    `prePastFirstVariations` (6), `prePastImpersonal` and one imperative-person form. The generator
    should print those two counts and the diff: a vocabulary that is not a superset of the corpus
    is a bug in the generator, not in the data.
  * GraphQL: `KashubianEntry.wordForms` (the stored values) and `KashubianEntry.wordFormSlots`
    (the vocabulary of that entry’s sub type, ordered) as typed relations — `WordForm{slot, form}`
    and `WordFormSlot{slot, labelKey, renderKind, ordering}`, each with the `(orderBy:)` the other
    fields take. Built like every other relation, with one addition: neither row has an id to be
    recognized by, so `KashubianEntryGraphQLMapper.mapAndAssignByNaturalKey` groups by the slot name
    — and a name identifies nothing on its own, so the caller says what does: `(entry, slot)`, which
    is the primary key of `word_form`. The join machinery in `FinderBase` widened from
    `Field<Long>` to `Field<*>` for the same reason: a form and a slot are addressed by their name.
    Delete `VariationBySubtypeFinder`, `ExampleVariationsGenerator` and the `variation-example`
    mapping of `CustomQueryController` (F7 — no consumer), **and with them the
    `org.jeasy:easy-random-core` dependency**: that generator was its only user, so it left
    `libs.versions.toml` and both `build.gradle.kts` files. `variation: JSON` stays (D7).
  * *Measured on the corpus, for P4 to read before it builds an editor:* the two relations are
    correct and cheap apart (`lëdac`, CONJUGATION_III: 322 forms answered in 0.37 s — exactly the
    entry’s 322 rows; its 391 applicable slots in 5.2 s), and **expensive together**: 15.3 s for that
    one entry. Two to-many relations in one query multiply, and this read model is one flat query —
    322 × 391 = 125 902 rows, which the page-of-ids subquery (`select distinct … offset … fetch
    next`) then sorts. The view itself is not the problem: the same join in psql is 1.5 ms, index
    scans. P4 should ask for the vocabulary of a sub type once, not once per entry — and if it wants
    it per entry anyway, that subquery is the thing to fix.
  * Specs: the two parity specs (F8) — reflecting over `entry/out/values` must give exactly the
    `form_slot` rows including their order and labels, and the validator’s part-of-speech `when` must
    give exactly the `paradigm_sub_type` rows; an inapplicable slot is rejected; an unknown slot is
    rejected by the FK; the headword slot exists for every sub type; and the read model round-trips
    through the entry query (`WordFormsTest`). Two things that parity cannot prove, recorded rather
    than smoothed over: `adverb`’s three fields are also fields of the adjective and the numeral, so
    **no probe can tell the validator’s adverb branch from theirs** — the spec asserts the mapping for
    the six paradigms that do have a key of their own and names `adverb` as the one that is not
    provable that way; and whether a mapper ignores an unknown key is the mapper’s own choice, so the
    spec measures that this one refuses a foreign key instead of assuming it.
* **P4 — one vocabulary, the JSON field retires (touches `../dictionary-fe`).**
  * The admin editor builds its form from `wordFormSlots` and the reader's tables from
    `wordForms` + `label_key` → its own i18n text. `variation.models.ts`, `kindForSubType`,
    `CASE_KEYS`/`PERSON_KEYS` and the `variation-form.ts` path/section table go away; the i18n
    dicts keep only the words.
  * Backend: drop `variation: JSON` from `type KashubianEntry` and from
    `KashubianEntryGraphQL`/the query relations; `word_forms_json` goes with its last reader.
    `entry/out/values/` and the validator stay — they are the REST request shape, and the request
    contract does not change in this plan.
  * Decide before starting: whether a reader's page should keep asking for the whole paradigm in
    one query (it does today) or take only the case/person tables it renders.
  * *Answered before starting:* a reader's page keeps asking for the whole paradigm — it renders the
    whole paradigm today, and `wordForms` answers one entry's rows in 0.07 s on the corpus (§4, P4's
    gate). Nothing in this phase narrows that.
  * *Correction, the vocabulary is a query of its own, not a field of an entry:* P3's
    `KashubianEntry.wordFormSlots` is **dropped** and replaced by
    `Query.findFormSlots(subType: PartOfSpeechSubType): [WordFormSlot]`. The measurement P3 recorded
    is the reason: joining the vocabulary to entries multiplied 322 forms × 391 slots into 125 902
    rows and took 15.3 s for one entry. As a root query it is one plain jOOQ select over
    `applicable_form_slot` (`FormSlotsFinder`), and one client asks it once per part of speech and
    keeps the answer — measured on the corpus, `findFormSlots(CONJUGATION_III)` answers 391 slots
    (17 of them groups) in 0.07 s, and the whole vocabulary (1 871 rows, 22 sub types) in 0.06 s.
    `WordFormSlot` keeps no `(orderBy:)` arguments: its order is the `ordering` column, which is what
    the vocabulary *is* for, and there is nothing to page through.
  * Done in the backend: `variation` is gone from `type KashubianEntry`, from
    `KashubianEntryGraphQL`, from the query relations and from `GraphQLFields`; `V1_0_16` drops
    `word_forms_json(bigint)` with its last reader. Nothing in the read model composes a paradigm
    any more — a client that wants a tree nests the rows by their own dotted slot path, and the spec
    that used to test the SQL composition now proves the rows are enough for that. The REST request
    shape is unchanged (D8): `entry/out/values/`, the validators and the `variation` field of
    `KashubianEntryDto`/`KashubianEntryDraft` stay, and the write path still flattens that tree into
    rows (D4).
  * Done in the frontend (`../dictionary-fe`, `0e9a786`), one vocabulary in three places no more:
    * `src/app/modules/entry/form-slots.ts` is the only code that reads slot rows. `formModel` nests
      slots into groups and fields by their path and their `ordering`; `readerParadigm` puts the forms
      whose label chains differ only by `NUMBER_SINGULAR`/`NUMBER_PLURAL` in the columns of one row,
      and a form that differs in anything else in a row of its own; `nestForms` puts written values
      back into the one nested `variation` object — the REST request shape and the seed file are
      unchanged (D8), the store flattens it into rows again.
    * The reader (`entry-page.ts/.html`) asks `findFormSlots(subType)` — `GraphqlService.formSlots`
      keeps one answer per sub type, an entry with no sub type asks nothing — and now shows paradigms
      it never had code for: the case tables of an adjective by gender variant, gerund tables, the
      past tenses of a verb. Titles and labels are the vocabulary's `label_key` chains; forms of no
      group (the degrees of comparison, an infinitive) stay a list. A vocabulary that fails to load
      leaves the entry readable with no paradigm instead of replacing it with an error.
    * The editor builds its fields from the same model. A control name is the slot path with its dots
      replaced (`__`, because Angular reads a dot as a control path); what was typed is kept in one
      map across a sub type change, and only the fields of the sub type being saved are sent — which
      is complete on its own, since the store replaces an entry's rows whole (§3, P1). `mergeVariation`
      and its top-level key clearing go with it.
    * `I18nService.translateParts` joins a `label_key` chain into one label; a part this build has no
      key for is shown as it came, so a newer vocabulary still reads. The five dicts are unchanged.
    * Two things this pass deliberately leaves in the client. (1) The two values of
      `gerundiumGrammaticalType` stay a small slot-keyed option map: the vocabulary marks a slot a
      closed set (`render_kind = 'choice'`) but says nothing about what is in it — those members are a
      backend enum, and this map is where a second choice slot would have to be noticed. (2) Groups
      that share one label (three pre-past tenses, two compound futures) are numbered by their
      position among same-labelled siblings, by passing `{n:}` into the `"… ({n})"` strings the dicts
      already have — no generator or migration change, since `V1_0_14` is applied and
      `form_slot.label_key` would otherwise need a distinguishing suffix.
    * Deleted: `admin/variation.models.ts` (359 lines of field tables), `kindForSubType`,
      `CASE_KEYS`/`PERSON_KEYS`/`TENSE_LABELS`, the path/section tables of `variation-form.ts`, and
      the `EntryVariation`/`VariationBy*` types. `EntryDto.variation` stays, as an untyped nested
      object: it is the write contract, and the write contract does not change in this plan (D8).

## 4. Gates

Every phase ends with the full gate of the previous plans green and is committed:
`DB_URL=jdbc:postgresql://localhost:5555/kas DB_USER=kas DB_PASSWORD=kas ./gradlew clean build
bootJar`, `checkContractBoundary` passing, every spec green (44 feature methods in
`kashubian/app/src/test/groovy` at the time of writing, 50 since P1 added six, 62 since P3 added
nine, 64 since P4 added two) plus everything a phase adds. Any table
change goes through `generateJooq`, which needs the dev DB up (see the run-and-test skill).

P1, P2, P3 and P4 have one extra gate, run against a scratch restore of
`../db/kas-prod-2026-12-28.dump` (35 147 entries, 198 330 form values): the migration's own parity
check, and after P2 a count
confirming every non-headword string in the corpus is reachable. Note the two Postgres versions
in play — the dump and the dev DB are 14.5, `kas-mig`/the README name 18 — so the migration and
`word_forms_json` must avoid version-specific syntax and be run on both.

*Run for P1, on 2026-12-29:* the dump was restored twice, into `postgres:14.5` and into
`postgres:18.6-alpine`, and the built jar migrated both (5.5 s and 6.2 s, `V1_0_9` then
`V1_0_10`). Afterwards both databases hold 198 330 rows over 19 742 entries with 460 distinct
slots, `kashubian_entry.variation` is gone, `normalized_form` is `not null`, both indexes exist,
`word_forms_json(id)` is `{}` for exactly the entries with no rows and never for the others,
`like 'wod%'` on `normalized_form` is an `Index Scan` on `word_form_normalized_form_index` — and
an md5 over `(entry, slot, form, normalized_form)` ordered by key, and an md5 over
`(id, word_forms_json(id))`, are **identical on 14.5 and on 18.6**. The scratch databases are
`kas_prod_move` (14.5) and the `kas-mig18` container (18.6); the dev `kas` database is left at the
migrated schema, since `generateJooq` needs it.

*Run for P3, on 2026-12-29:* the dump was restored twice again (`kas_prod_move` on 14.5,
`kas-mig18` on 18.6) and the built jar migrated both, 1.0.5 → **1.0.15** in 8.0 s and 11.5 s. Both
end up holding the same 233 477 form rows over the same 461 slots, plus 533 `form_slot` rows, 540
slot/paradigm pairs, 38 paradigm/sub type pairs and 1 871 `applicable_form_slot` rows. The point of
the phase measured on the corpus: `fk_word_form_slot` and the applicability trigger reject **nothing
that exists** — asked directly, 0 of 233 477 rows hold a slot that is not applicable to their entry’s
sub type, and 0 have no row in the view. The 50 declared slots no entry uses are the same 50 §3
lists. And D5 holds: a third restore migrated only as far as **V1_0_13** (`--spring.flyway.target
= 1.0.13`), and `md5(string_agg(md5(id::text || word_forms_json(id)::text), '' order by id))` over
all 35 147 entries is the same there as on both versions at 1.0.15 — `199dbdd97058aba5520d7d6c0618a5e0`
on 14.5 and on 18.6; the digest over every form row, `5b4adbe391632f0b70799c228f4908b4`, likewise.
(That expression is written out because P2’s recorded `010255c5…` was a different one and cannot be
compared with this; P3’s claim is same expression, three databases, two Postgres versions.) Through
the running application, `wordForms` answers exactly the entry’s own rows and `wordFormSlots` its
sub type’s vocabulary; what that costs when both are asked in one query is recorded in §3, P3.

*Run for P4, on 2026-12-29:* the dump was restored twice again into fresh `kas_prod_move` databases
(`kas-db` on 14.5, `kas-mig18` on 18.6) and **the built jar did the whole migration on both**, 1.0.5
→ **1.0.16**: 14.7 s and 23.6 s of application start, `V1_0_10` taking 8.5 s of it and `V1_0_16`
0 ms. Both end in the state P3 recorded — 233 477 form rows over 461 slots, 533 `form_slot` rows,
540 slot/paradigm pairs, 1 871 `applicable_form_slot` rows over 22 sub types — with
`word_forms_json` gone from `pg_proc`, 0 rows failing the slot FK or the applicability check, 0 form
rows without an entry, and the digest over every form row
(`md5(string_agg(kashubian_entry_id || '|' || slot || '|' || form || '|' || normalized_form,
'' order by kashubian_entry_id, slot))` = `09da9bbf43edc2b76d9ca9cff488c88a`) identical on 14.5 and
on 18.6. P3's D5 digest (`199dbdd9…`) is deliberately **not** re-run: it measured
`word_forms_json(id)`, which this phase removed. What guarantees the same thing now is a spec —
writing a paradigm through REST, reading the rows back, and nesting them by their own slot path
rebuilds exactly the tree (`WordFormsTest`).

The order of those two restores is itself worth recording, because the first attempt was wrong: the
Gradle `flywayMigrate` task was run on the restores first, and it applied 1.0.11 → 1.0.16 **without**
`V1_0_10` (it cannot see Java migrations). The application then refused to start —
`Detected resolved migration not applied to database: 1.0.10` — because the application's Flyway
validates and does not carry on: the `ignoreMigrationPatterns` that lets the Gradle codegen path
tolerate that pending migration is configured on the Gradle task only. A restore has to be migrated by
the application, in order; that is also the deploy path, so testing it is the point.

Through the running application, measured on the corpus at 1.0.16: `findKashubianEntry(id: 114)`
(“lëdac”, CONJUGATION_III) with `wordForms` answers exactly its 322 rows in **0.07 s** on 14.5 and
**0.17 s** on 18.6; `findFormSlots(CONJUGATION_III)` answers its 391 slots (17 of them groups) in
**0.07 s** / **0.40 s**; `findFormSlots` with no argument answers all 1 871 rows in **0.06 s** /
**0.07 s**. P3 measured 15.3 s for that same entry when the vocabulary was a field of it — the
multiplication is gone because the vocabulary is no longer joined to entries (§3, P4's correction).

One thing that gate taught, worth repeating for P2: editing the *comment* of a migration that a
database has already applied changes its checksum, and `flywayMigrate` (the codegen path) then
fails validation. `./gradlew :kashubian:modules:persistence:impl:flywayRepair` after editing, or a
wiped dev database before it, is enough — the migration itself did not change.

And the cost of running the move as a bean rather than as SQL, accepted on purpose: the
`flywayMigrate`/`generateJooq` path cannot see a Java migration (the Gradle plugin has no
`javaMigrations` property), so a database that path has only ever migrated sits at 1.0.9 and
generates `kashubian_entry.VARIATION` and a nullable `word_form.NORMALIZED_FORM`, while one the
application migrated sits at 1.0.10 and generates neither. Flyway warns
(`Schema "public" has a version (1.0.10) that is newer than the latest available migration`) and
carries on *while nothing newer is resolved locally* — from P2's `V1_0_11` on it fails validation
instead, which is what the `ignoreMigrationPatterns` on the Gradle task (P2's notes above) is for;
both shapes compile, because nothing reads the first and the second is only used by
inserts. Splitting the schema part into a following SQL migration would make the two identical, at
the price of a path that could drop the blob before copying it — which is the one state this plan
refuses to allow. (Also recorded in the `kashubian-run-test` skill.)

*Run for P4's frontend half, on 2026-12-29 (`../dictionary-fe`, `0e9a786`):* `ng build` clean;
`ng test` green, **122 specs** (108 before this phase; 14 new — the vocabulary as a form model, the
reader's tables and row pairing, the round trip from typed values back to the nested `variation`, and
one vocabulary request per sub type). `ng e2e` (Playwright, chromium) green against this backend at
1.0.16 with its 100-word seed: search *miesąc* → read its entry page → sign in → edit it → save →
read it back. That flow is also the write contract on the new read model: the entry's
**15 `word_form` rows are unchanged by saving it** — same slots, same values — while the note it
edited did change, and its entry page now renders the case table from rows and vocabulary.

Both queries the frontend sends were replayed against the running application: `ENTRY_DETAILS_QUERY`
answers 15 `wordForms` rows for entry 65 and selects no `variation` field anywhere; `FORM_SLOTS_QUERY`
answers 16 slots for `MASCULINE`. Rendering was then checked with real data rather than fixtures: the
whole `CONJUGATION_III` vocabulary (391 slots) with the 321 written forms of entry 114 (“lëdac”)
arranges into 15 tables and 8 single forms with **every** table title and row label a key of
`dict.en.ts` — nothing unnamed — and `INFLECTIV_ADJECTIVE` with entry 3566 (“miodny”) into one table
of 35 gender-variant rows. In a browser on the seeded dev DB: the case table of *miesąc* (seven cases,
both numbers), the present tense of *spiéwac* with its two plural variants joined in one cell and its
infinitive as a single form, the degrees of *dobri*; the editor of the same entries shows a group
“Inflection (14)” with 14 inputs labelled “Nominative Singular”, “Genitive Plural”, … prefilled from
the rows, a verb as 11 fields and 17 groups whose pre-past tenses read “Pre-past tense (1)” to “(3)”
and whose gerund grammatical type is a closed select. Typing a form the entry had never held
(`gerundiumVariations.nominative` on *spiéwac*) made a **new table, “Gerund”**, appear on its entry
page; clearing the field again left exactly the nine rows it had before.

## 5. Appendix: how §0 was measured

```bash
docker exec kas-db createdb -U kas kas_prod_look
docker run --rm --network container:kas-db -v "$PWD/../db":/d:ro postgres:14.5 \
  pg_restore -h 127.0.0.1 -U kas -d kas_prod_look -j2 /d/kas-prod-2026-12-28.dump
```

The slot inventory, used unchanged by D3's generator to cross-check the model classes:

```sql
with recursive walk as (
  select e.id, e.part_of_speech_sub_type st, k.key as path, k.value
  from kashubian_entry e, jsonb_each(e.variation) k where e.variation is not null
  union all
  select w.id, w.st, w.path || '.' || k.key, k.value
  from walk w, jsonb_each(w.value) k where jsonb_typeof(w.value) = 'object')
select st, path, count(*) filter (where jsonb_typeof(value) = 'string' and value #>> '{}' <> '')
from walk group by 1, 2
having count(*) filter (where jsonb_typeof(value) = 'string' and value #>> '{}' <> '') > 0;
-- 587 (sub type, slot) rows, 460 distinct slots, 198 330 values
```

The lookup-surface number: the same walk, selecting `count(distinct form)` over values that
differ from the entry's own `normalized_word` → 104 538.

F10 was measured on the same restore:

```sql
explain select id from kashubian_entry where normalized_word like 'wod%';     -- Seq Scan
create index on kashubian_entry (normalized_word text_pattern_ops);
explain select id from kashubian_entry where normalized_word like 'wod%';     -- Index Scan
```

The scratch database (`kas_prod_look`) was dropped after the measurements.
