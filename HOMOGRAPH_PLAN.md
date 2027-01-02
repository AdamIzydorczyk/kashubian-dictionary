# Plan: homographs — move the sense numeral out of `word` and into data

> **Status: P1, P2, P3 and P4 done (2026-12-29), the backend half and the frontend half.** The whole
> plan is applied: `kashubian_entry.homograph_number` exists and the 272 suffixed headwords are clean,
> the uniqueness validators and their two messages are gone, the store assigns and keeps the number,
> the event contract is v4 and its replay restores recorded numbers, the GraphQL read model answers
> `homographNumber` / `homographTotal` / `wordMeaningsCount`, and the frontend composes every headword
> label in one place (`shared/headword-label.ts`) and folds a reader's list onto words with a sense
> picker under the row. Only P4.7 (the sibling-senses section on an entry page) is left, as it was
> marked optional — the component it needs (`entry/word-senses.ts`) is the one the picker uses.
> The direction (a `homograph_number` on the entry, grouped by the exact `word`, assigned by the store,
> never by the client; a list row that is a word, counting its
> senses and opening into a sense picker) and decisions D1–D9 were agreed with the owner on 2026-12-29. The
> numbers in §0 are measured, not estimated, on `../db/kas-prod-2026-12-28.dump`;
> how they were measured is §5. The four lists the cleanup needs are generated alongside the dump as
> `../db/homograph-*.csv`. Where a phase found the text of this plan imprecise, the correction is
> marked in place rather than rewritten; the gates of §4 were run against that dump (P1), against the
> specs named in each phase (P2–P4), and again over the real data when the plan was deployed
> (§4, *Run for the deploy*).

Two Kashubian entries may be spelled the same and mean different things: `czë` as a particle and `czë`
as a conjunction; `ksob` as an adverb, a preposition and an interjection. Today the schema forbids
that — `kashubian_entry_word_unique_index` (`V1_0_0__initdb.sql:18`) and the validators that mirror it
(`entry/out/validators/UniqueWord.kt`, `UnchangedWordToNonUnique.kt`) allow one row per word string —
so the second sense is stored **inside the word**: `czë (1)`, `czë (2)`. 272 rows in the production
corpus carry such a suffix.

This plan makes the numeral data instead of text, and leaves `word` holding a headword exactly as
spelled. It deliberately changes no lookup: `normalized_*`, `word_form` and both search indexes stay
as they are. It is a backend half (P1 schema and data, P2 the write path, P3 the read model) and a
frontend half (P4) — the label a reader sees is composed in `../dictionary-fe`, never stored, exactly
as the localized-text rule already composes a reader's language at read time. And in the reader's list,
a word with several senses becomes **one row that counts those senses and opens into a picker of them**
(D9), so a reader chooses a meaning instead of comparing near-identical rows.

## 0. What the data actually is (measured on `../db/kas-prod-2026-12-28.dump`)

| measured | value |
|---|---|
| entries | 35 147 |
| entries whose `word` ends in a `(n)` numeral | **272** (over 170 distinct suffixed spellings) |
| groups that share an **exact** `word` once the suffix is stripped | **140 groups / 285 entries** |
| of those, groups whose numeral can be copied straight through | 96 |
| groups needing renumbering (a bare entry sits in the group, or the numbering skips) | **44** — 43 contain an unnumbered entry |
| suffixed rows with **no sibling at all** after stripping (`Mrózk (2)`, `pò (2)`, `ùmarłi (2)`) | **30** |
| `word_form` lemma rows (`slot='word'`) carrying the same suffixed text | **272** — one copy per entry, and today `form = word` for all 35 147 of them (zero disagreements) |
| groups whose members differ in part of speech | 127 of 140; only **13** share one |
| collisions remaining if part of speech were used to disambiguate (`word + part_of_speech`) | 16 pairs / 32 entries — so POS is **not** a key |
| `normalized_word` shared by more than one entry | 658 forms / 1 350 entries — but only 132 of those are the same spelling; **526 are different spellings** (`atłas`/`atlas`, `Arab`/`arab`, `bãczec`/`baczëc`) |
| entries in the seed file with a numeral suffix | **0** — this is production data only; the migration is a no-op on a seeded database |
| groups carrying an **identical definition** | 1: `spódkã (1)` ADVERB / `spódkã (2)` PREPOSITION |
| numbered entries whose spelling has a near-twin elsewhere (`Mrózk`/`mrózk`, `łup*`/`łup!`) | 14 pairs |
| **the 140 same-word groups: what is behind them** | **285 entries** (that is what a reader would choose between — one entry = one sense) carrying **390 definitions** between them; max 8 definitions for one word (`lewi`), max 3 entries for one word; 56 of the 140 groups contain entries that themselves carry several meanings |
| definitions (the glosses) | 44 759, average 72 characters, **every one in Polish**, none in the other three languages — this is the only text that says what a sense means |
| entry **notes** | 11 661 of 35 147 entries (33 %); inside the same-word groups only **129 of 285 (45 %)**. Average 59 characters, max 596. They are remarks *about the word*, not glosses: 1 921 begin *Wyraz…/Znaczenia…* (source citations — "Wyraz i znaczenia za słownikiem Sychty (t. II, s. 363-364)"), 214 are *też: …* cross-references |

Two facts drive the whole plan. The numeral is **already invisible to search** — `shared.normalize()`
erases digits and punctuation (`Extensions.kt:10-14`), so `czë` and `czë (1)` both normalize to `cze`:
the suffix serves the unique index and the display string, nothing else. And the frontend already
expects several entries per word: `foldSuggestions` folds a word into `entryIds: []`
(`../dictionary-fe/src/app/modules/entry/graphql.service.ts:244-262`) and `search-page.ts:296-319`
chooses the list on purpose — *"several entries share the word (homonyms) … the list of them all is
the answer"*. The only thing distinguishing those rows is the suffix.

## 1. Findings

| # | Finding | Fixed in |
|---|---|---|
| F1 | The sense numeral is text inside `word`. 272 rows carry it; the headword a reader sees, the value that goes into `normalized_word`, and the value of the `word_form` lemma row all contain it | P1, P3 |
| F2 | Uniqueness is stated three times: the index, `@UniqueWord` on create, `@UnchangedWordToNonUnique` on update (`KashubianEntryDto.kt:33-34`), backed by `KashubianEntryQuestionsImpl.kt:23-28`. It is why the suffix exists at all | P2 |
| F3 | The suffixed text is stored twice — `kashubian_entry.word` and the `word_form` row of `slot='word'` (`V1_0_13__headword_form_rows.sql`, written by `WordFormRows.lemmaRow`). Both copies must move in one step | P1 |
| F4 | The numbering in the data is broken: 44 groups are not contiguous from 1 (43 because an unnumbered entry is one of the senses), and 30 numerals have no sibling at all | P1 |
| F5 | `word + part_of_speech` does not disambiguate either (16 pairs / 32 entries), so an ordinal per same-word group is unavoidable | P1 (D2) |
| F6 | Grouping by `normalized_word` would be wrong: 526 of 658 collisions are different spellings. Numbering those would assert one word with several senses — `Arab` and `arab` are different lexemes, and capitalization is real in this orthography | P1 (D2) |
| F7 | Nothing in the schema or read model says how many senses a word has, so no client can decide whether to print the numeral at all | P3 |
| F8 | `spódkã (1)` and `spódkã (2)` carry the same Polish definition; 14 numbered entries have a near-twin spelling. These are editorial decisions, not something a migration may decide | reported, not fixed |
| F9 | A headword is rendered in **three unrelated places**, with no shared label: `shared/word-pill.ts` (the search rows `search-page.html:190,250`, the see-also chips `entry-page.html:145`, `word-of-the-day.html:5`), the entry page's own heading `entry-page.html:10` `<h1 class="headword">{{ e.word }}</h1>`, and the admin pages (`admin-entries-page.html:33`, `entry-edit-page.html:8` plus the chips at :140,162,172). Composing a label in one place is a thing that does not exist yet | P4 |
| F10 | The autocomplete keys on the word **string** (`foldSuggestions`, `graphql.service.ts:244-262`): today `czë`, `czë (1)`, `czë (2)` are three separate suggestions. With clean words they fold into one row carrying three entry ids, and `search-page.ts:306-311` opens an entry only when there is exactly one, otherwise keeps the list (:312-318). That is better behaviour, but it is a change, and nothing pins it | P4 (specs) |
| F11 | Word of the Day does not come from GraphQL: it is the REST `GET /custom-query/word-of-the-day`, whose record is `persistence/out/entry/view/WordOfTheDayRecord.kt:5 (entryId, word, definition)`. A word with three senses would show the same card text for three different entries | P3 |
| F12 | Nothing in `../dictionary-fe/src` reads or writes a `(n)` suffix — no parser, no fixture (grep over `src/`). Removing it from the data breaks no frontend logic, only what is displayed | recorded |
| F13 | The list badge counts the meanings **of one entry** (`search-page.html:204`, `entry.meaningsCount`), and the list is one row per entry. A word split across entries therefore shows itself three times, each claiming "1 znaczenie", while the word has three senses (`czë`, `mer`) — the badge under-reports exactly what the reader needs to know | P4.2, D9 |
| F14 | **An entry `note` is not a gloss and cannot label a sense — and it stays named `note`.** 11 661 of 35 147 entries have one (33 %); inside the same-word groups only 129 of 285 (45 %) — and their content is provenance and usage (*Wyraz i znaczenia za słownikiem Sychty…*, *też: abò*), not meaning. The text that says what a sense means is `meaning.definition`: 44 759 of them, all in Polish, already rendered as a numbered list `1. 2. 3.` on the entry page (`entry-page.html:76-77`) | P4.2 (D9) |

## 2. Decisions

* **D1 — the numeral becomes a column on the entry; `word` holds the headword as spelled.**
  `kashubian_entry.homograph_number smallint not null default 1`, unique with `word`. Rejected:
  leaving it in the word string (a headword that is not a headword; it lands in `normalized_word`,
  in the lemma row, and in any future export); giving the entry a synthetic "display label" column
  (a second representation of one fact, the thing `V1_0_8__localized_text.sql` refuses).
* **D2 — the group is the exact `word` string, not the normalized form.** Measured: exact spelling
  finds 140 groups, normalized finds 658 of which 526 are different words (F6). `normalize()` is a
  search device — it erases case, diacritics, punctuation and digits, and it is allowed to change
  (D4 of `VARIATION_PLAN.md`); identity must not move when a search rule does. The asymmetry is
  deliberate and already true today: the index is exact, the search is normalized.
* **D3 — part of speech is not part of the key.** It disambiguates only 127 of 140 groups (F5), and
  putting it in the key would make an entry's POS load-bearing for its identity while the data itself
  is inconsistent about POS (`spódkã`). POS stays an attribute; the numeral and the POS label are what
  a reader reads to tell senses apart.
* **D4 — the number is assigned by the store, not by the client, and not by the database.** No
  `homographNumber` in `KashubianEntryDto`: the admin never types it, so it cannot be skipped or
  duplicated — that is exactly how F4 happened. `KashubianEntryDraft.homographNumber: Int?` with
  `null` meaning *take the next free one*, assigned in `KashubianEntryStoreImpl.insertAggregate`
  (:98-118) beside the sequence ids, because "next free number for this word" is a fact about rows,
  not a text transformation. F9 of `VARIATION_PLAN.md` ("one rule, in Kotlin, never a SQL twin") is
  about `normalize()`; this is the same *kind* of thing as an id, and it lives where ids are taken.
  Rejected: a DB default or trigger (the rule would exist where no test looks), and assigning it in
  `DraftNormalization.withNormalizedFields()` (that function is pure — it derives a string from a
  string; this needs the database).
* **D5 — recovery restores the recorded number; it is never re-derived.** `KashubianEntryCreator
  .restore` already takes recorded ids, and `ReplayEntryLog` restores creates under them. Re-deriving
  would restore the 44 renumbered groups of F4 in the wrong order — their numbers come from this
  migration, not from the log. So the value joins the payload and `EVENT_CONTRACT_VERSION`
  (`entry/out/events/KashubianEntryApplicationEvent.kt:19`) becomes **4**. The stated rule stands: a
  v3 log is refused, not guessed at (`ReplayEntryLog.kt:60`) — recovering a v3 database means
  restoring `../db/kas-prod-*.dump`, not replaying it.
* **D6 — nothing links by the numeral.** Entry ids stay the link (`/entries/{id}`, `word-pill`,
  `others`, `base`). A number may therefore be reassigned when a sense is inserted before an existing
  one; that is not a broken reference. This is what makes D4 safe.
* **D7 — the label is composed by the client.** The API carries `homographNumber` and `homographTotal`
  (how many entries share this word), never the string `czë (2)`. Consistent with how localized text
  already works: the backend carries facts, the reader's language and rendering are the client's call.
  `homographTotal` is a correlated scalar subquery in the finder, like `localizedTextColumns()` —
  never a join, which would multiply the page being paged.
* **D8 — no down migration.** `../db/kas-prod-*.dump` is the recovery point, as with the
  `localized_text` and `word_form` moves.
* **D9 — in the list, the row is a word, not an entry; what it counts and offers are senses.** One row
  per headword; its badge is the number of definitions the **word** has, across every entry sharing it
  (`czë` → 6, `lewi` → 8); opening the row lists exactly that many choices, grouped under the article
  they belong to (part of speech, and its numeral); choosing one opens that entry **at that meaning**.
  One rule, no special case: for a word with a single entry it is the number the badge shows today.
  Why senses and not entries: the badge string is `MEANINGS_COUNT` — *znaczenia* — and a znaczenie is a
  `meaning`; an entry is a dictionary article (POS + paradigm) that may hold several (56 of the 140
  groups). Counting entries would print 3 for a word that offers 6 choices.
  Labels come from `meaning.definition` (44 759, all in Polish); an entry `note`, where it exists, is a
  remark under the article header, never a label (F14). Rejected: one row per article labelled
  `czë (1)`, `czë (2)` — the first draft, which makes a reader compare near-identical rows instead of
  choosing; labelling from the note (45 % coverage and it says *"Wyraz i znaczenia za słownikiem
  Sychty…"*); and paging over words server-side, a second counting path through `AllFinderBase` (F6 of
  `VARIATION_PLAN.md`). The numeral of D1 stays, but it earns its place on the entry page and in the
  admin, where the reader is already inside one article.

  *Correction as applied (2026-12-29, after the owner's first look at the running site):* **what a row
  counts is what a row offers.** A row whose word has several articles offers articles, so its badge
  counts articles and says so with a label of its own — `DEFINITIONS_COUNT`, *3 definicje* /
  *3 definitions*, plural-aware in all five dictionaries. A row whose word has one article offers that
  article's senses, so it keeps `MEANINGS_COUNT` — *1 znaczenie*. The argument kept its conclusion only
  by moving the second number where it is true: the senses of the word are not counted at the row
  (a reader cannot be offered six things from it), they are counted per article inside the panel, and
  the panel's article rows are shaped like rows of the list — the round plate that opens that article,
  and its part of speech and its own senses on its right. `wordMeaningsCount` stays in the read model
  for exactly the cases where it is the number to show: a single-article word, and anywhere a word's
  senses are listed. The counts in this document (6 for `czë`, 8 for `lewi`) remain the right thing to
  measure for P3 — they are what the panel and the entry page are built from.

  *Correction as applied (2026-12-29, second look):* the panel lists **articles, not senses**. Six
  `.sense-line`s under three articles were a list the reader never asked for, so the panel now states
  one number per article — its own `meaningsCount`, the backend's, never one the page adds up —
  and under it the article's own `note`, where it has one. Choosing is done by the plate, which opens
  that article's page: that is where its senses are read, and no line of the panel links into one
  meaning. Plates are labelled `1. czë`, `2. czë`: in a list one counts in order to choose, so
  the number leads (`numberedHeadwordLabel` in `shared/headword-label.ts`, reached through
  `WordPill.labelStyle="numbered"`); the inline `czë (2)` label is unchanged everywhere else.
  F14 stands and is the reason the panel states `note` rather than dressing it up: that text is
  provenance and usage (*Wyraz i znaczenia za słownikiem Sychty…*, *też: abò*), not a gloss, and
  it is not the label of a sense.
  So the field is not renamed: `note` is the honest name for what these 11 661 rows hold, the
  reader never sees a field name, and renaming it would move the schema, the read model, the write
  API and every stored event payload to buy a word nobody reads. What the panel does with that text
  — showing it as the article's own words — is the whole of the change.

* **D10 — the group is the `word` string ignoring case (owner ruling, 2027-01-02).** The reader
  reported two words in the list where one word with two meanings should be: the conjunction `a`
  (entry 61) and the note `A` (entry 34878) as separate rows. Asked which to rule — renaming the
  note headwords, or the mechanism — the owner ruled the mechanism, for every word: „or not change
  case size only modyfy mehanism to be case insensitive in that case”, „for all real pairs should
  be insensitive”. What folds is the GROUP and everything computed over it — numbering, totals,
  the sense picker, the suggestion fold, the editor's same-word check. What does not fold is the
  spelling: headwords, cards and plates say `A` exactly as written (D1 stands), and the normalized
  form is still never the group (D2 stands: `czë` is not `cze`). The line drawn is measured, not
  liked: case is meaning-bearing in words — the corpus holds 75 pairs that differ only in case and
  are different lexemes (`Arab`/`arab`, `Kanadyjka`/`kanadyjka`) — but it is not meaning-bearing
  in a reader's search: one who searched a word wants every article of it, and a sense number is
  a fact about that word, not about one spelling of it.
  Applied by `V1_0_89`: every case-folded group is renumbered densely from 1 (measured: 75 groups,
  151 articles, 75 articles change number, no word moves; the reported `a`/`A` pair becomes 1 and
  2, the earlier spelling first), and the guard index `(word, homograph_number)` is replaced by
  `(lower(word), homograph_number)` — the honest guard, because a numbering race now falls into
  the fold too; a plain `(word)` index keeps the exact-word lookups served. In the read model the
  homograph counts compare `lower()` (D10 comment in `GraphQLColumnsAndTables.kt`); the store's
  `nextFreeHomographNumber` numbers the case-folded word and a case-only edit keeps the entry's
  number (the word did not change); `find_word_of_the_day` counts the same way; and the criteria
  layer gains `.EQ_IGNORE_CASE` — a string operator matching with the case erased, used for every
  read that names a word (the sense panel `wordSenses`, the sense search's same-word filter),
  while `.EQ` keeps its exact meaning everywhere else. The frontend folds rows and suggestions by
  the lower-cased string and titles a folded row by the spelling of its first article. No collation
  change and no change to `normalize()` — that is a search device (D2), and identity must not move
  when a search rule changes.

## 3. Phases

* **P1 — schema and data (`V1_0_17__homograph_number.sql`).** *(done; steps 2–3 became one statement
  and step 5 runs first, both marked below. Every assertion under "Loudness" passes on the dump:
  35 147 entries before and after, zero words matching `\([0-9]+\)$`, every group contiguous `1..n`,
  every lemma row agreeing with its entry, and the `czë` ids 13531/13554/18442 unchanged.)*
  One migration, both halves, in this
  order:
  1. `alter table kashubian_entry add column homograph_number smallint not null default 1`.
  2. Take the numeral out of `word`: `word = <stripped>`, `homograph_number` set from the suffix,
     for the 272 rows — the 30 with no sibling (list `../db/homograph-1-strip-noise-suffix.csv`)
     keep `1`.
  3. Renumber the 44 groups (list `../db/homograph-2-renumber-groups.csv`) so each is contiguous
     from 1: `row_number() over (partition by word order by coalesce(<old suffix>, 0), id)` — an
     unnumbered entry becomes sense 1 of its group, an existing numeral keeps its place relative to
     its siblings. *This preserves the existing order; it does not decide which sense ought to be
     first.* That is what the admin's reorder of P4 is for.
     *Correction as applied:* steps 2 and 3 became one `update … from (window function)` statement, which
     moves a word and its number together and cannot decide a number from a word the row no longer has.
     The 44 and 30 lists were not applied by hand: the same rule over the whole table produces exactly
     those lists, and the loudness checks below are what prove it.
  4. Move the lemma rows with the words: `update word_form set form = e.word …` for `slot='word'`
     (F3). `normalized_form` does not change — `normalize()` already dropped the digits — which is
     itself the check that the search path is untouched.
  5. `drop index kashubian_entry_word_unique_index`, then `create unique index
     kashubian_entry_word_homograph_number_unique_index on kashubian_entry (word, homograph_number)`.
     The new index has `word` as its leading column, so `notExistsEntriesByWord`'s `WORD.eq(word)`
     and any other exact-word lookup keep using an index; no extra index is added, and
     `kashubian_entry_normalized_word_index` (`text_pattern_ops`, `V1_0_11`) is not touched.
     *Correction as applied:* the `drop index` runs **before** step 2 — two rows becoming `czë` and `czë`
     would violate that word-only index in the middle of the migration — and the `create` stays where it
     is. Ordered like this, a migration that goes wrong fails on its own assertions, not on an index.
  * Loudness, as always in a move: after it, no `word` may match `\([0-9]+\)$`, no `word_form`
    lemma row may differ from its entry's `word`, every same-word group's numbers must be exactly
    `1..n`, and the count of entries must be unchanged at 35 147. Any of those failing aborts.
    *As applied:* the count is compared with a count taken in the same transaction before the update, so the
    migration says *unchanged* rather than trusting 35 147 — that number is a fact about this dump, not a
    rule for a seeded database. The group check also requires `count(distinct homograph_number)`, so a
    group of `1, 1, 2` is refused as loudly as a group of `2, 3`.
  * One thing this plan did not name: `find_word_of_the_day` (`V1_0_12__word_of_the_day.sql`) answers the
    word the card shows, and a card saying `czë` without saying which `czë` is F11. Its body is redefined
    in the same migration, with the same loudness, to answer `homograph_number` and `homograph_total` —
    SQL belongs to Flyway, and P3 cannot read a column the function does not give.
  * Not touched: the seed file (0 suffixed words, §0), `moveIdSequencesPastStoredIds` (no sequence
    involved), `trg_word_form_slot_matches_entry_sub_type`, and the four data defects of F8 — the
    migration must not "fix" them.
* **P2 — the write path.**
  *(done. The two validators, their messages, their two specs and their fixture are gone; `HomographsTest`
  pins that creating one word twice is not a rejection, that a third create takes `(3)`, and that a
  rename to an existing word takes the next free number while an ordinary update keeps the entry's own.
  `CreateEntryEvent` carries the number, a v3 row is refused with the existing message, and a v4 replay
  restores a recorded number rather than deriving one — including the case where an empty table would
  have answered `1` and the log says `2`.)*
  * Delete `entry/out/validators/UniqueWord.kt` and `UnchangedWordToNonUnique.kt`, their two messages
    in `shared/ValidationMessages.kt:23-24`, both annotations on `KashubianEntryDto.word` (:33-34),
    the two specs in `KashubianEntryControllerValidationTest.groovy:53,293` and the fixture
    `json/post_put_entry_non_unique_word.json`. `notExistsEntriesByWord` / `…ExcludeEntryId` stay:
    they answer "does this word already exist", which is now a question to inform the admin, not a
    reason to reject.
  * Store: assign the number in `insertAggregate` when the draft carries `null`, set it in
    `setEntryFields` (:204-218). A race — two concurrent creates of the same word — is caught by the
    unique index, which is the honest guard; the REST path is single-writer in practice.
  * Update: an entry whose `word` is changed to a word that already exists takes the next free number
    for it (D6 says that is safe). State it plainly in the code comment: an entry's number is stable
    while its word is.
  * Events: `CreateEntryEvent` payload carries `homographNumber`; `ReplayEntryLog` restores it instead
    of re-deriving; `EVENT_CONTRACT_VERSION` → 4.
* **P3 — the read model.** *(done; one addition beyond this text:
  `homographNumber` and `homographTotal` are on `KashubianEntrySimplified` too — a see-also or synonym
  chip that cannot say which `czë` it points at would be F9 again, and §4's byte-identity gate covers
  those chips. `wordMeaningsCount` stays on `KashubianEntry`: only a list of a word needs it. Measured
  on the migrated dump through the same correlated counts the finder emits: `czë` → 6 senses (3 articles),
  `lewi` → 8 (2 articles), and for a word with one article the number equals today's `meaningsCount`.)*
  `homographNumber`, `homographTotal` and `wordMeaningsCount` on the GraphQL
  `KashubianEntry` (next to `word` at `kashubian_entry.graphqls:190`), selected as a column plus
  correlated counts in `GraphQLColumnsAndTables`/`KashubianEntryQueryRelations`, mapped in
  `KashubianEntryGraphQLMapper` beside `normalizedWord` (:347). No criteria change: a reader does not
  search for a sense number, and a word search already returns every sense of the word (D2).
  * Word of the Day too (F11): `WordOfTheDayRecord.kt:5` gains the two values the label needs
    (`homographNumber`, `homographTotal`), so the card can name a sense. Without them the card is not
    *wrong*, only incomplete — but it is the one surface P4 cannot fix on its own.
  * `homographTotal` is a count for **lists** (a search page must not fire a query per row). For one
    entry the frontend can equally ask `where: { word: { EQ: … } }` — `StringCriteria.EQ` exists
    (`kashubian_entry.graphqls:151-155`) — so the sibling list of P4.7 and the picker of P4.2 need no
    new backend surface.
  * **`wordMeaningsCount` — the senses a word has, for the D9 badge.** A third `KashubianEntry` field:
    how many `meaning` rows exist across every entry sharing this `word` (`czë` → 6, `lewi` → 8; equal to
    today's `meaningsCount` for a word with one entry). A correlated scalar subquery in the style of
    `localizedTextColumns()` — never a join, which would multiply the page being paged (F6 of
    `VARIATION_PLAN.md`). It cannot be derived in the client: a word's articles can straddle a page
    boundary, so only the database knows the number.
  * Nothing new for the picker either. Its lines come from the ordinary
    `findAllKashubianEntries(where: { word: { EQ: … } })` selecting `meanings { id definition }` and
    `note` — both are already in the read model, and the entry page renders them today
    (`entry-page.html:18,75-77`). The only new work is P4.2's meaning anchor, and that is frontend.
    *As applied it asks the same read for `meaningsCount` and `note` instead of the senses
    themselves: the panel names and counts articles, it does not list their meanings.*
* **P4 — the frontend half** (`../dictionary-fe`, `46a4584`). *(done below except P4.7, which stays
  optional; 150 unit specs there, and the ones named per phase are its gates.)*
  * **P4.1 one label, one place (F9).** *(done — `shared/headword-label.ts`, and every site named below calls it: the entry page heading,
  see-also/base/hyperonym/synonym/antonym labels, the search list and its last-added chips, the Word of
  the Day card, the admin table and the admin heading. A query that displays a word displays its numbers,
  and a label with missing numbers is still the word — the spec says so.)* A new `headwordLabel({ word, homographNumber, homographTotal })`
    in `src/app/modules/shared/`, beside `word-pill.ts`: it prints the numeral **only when
    `homographTotal > 1`**, in the shape `czë (2)` the data displays today. All three render sites call
    it — `word-pill.ts` (covering `search-page.html:190,250`, the see-also chips `entry-page.html:145`,
    `word-of-the-day.html:5`), the entry page's own heading `entry-page.html:10` `h1.headword` (a
    heading, not a pill — it must not become one), and the admin list, heading and chips
    (`admin-entries-page.html:33`, `entry-edit-page.html:8,140,162,172`). One rule everywhere, the admin
    included: a second behaviour for editors is how `spódkã` happened. The numeral belongs where the
    reader is already inside one sense — an entry page, an admin table. In the reader's **list** it is
    not the disambiguator: that is P4.2.
  * **P4.2 the list row is a word, and opening it chooses a sense (D9, F13, F14).**
    *(done; one precision about when the row opens a picker rather than linking. A row opens the picker
    when **the word has more than one article** (`homographTotal > 1`, falling back to the entries of the
    page when a query carries neither): that is when one click could land the reader on an arbitrary
    article. A word with a single article keeps its link, and that article's page *is* the list of the
    senses its badge counts — which is what leaves those rows untouched, as this phase asks. The badge
    was `wordMeaningsCount` in both cases; a later correction split it — a group row counts the
    articles it is about to offer (`homographTotal`, labelled *definicje*), a single-article row keeps
    the senses. See D9.)*
    * Fold by the exact `word`: `search-page.html:187` iterates `filteredResults()`, and folding is one
      step in a pipeline that already filters rows client-side. A word whose senses reached the page
      through several entries renders **one** row.
    * The badge is a count of what the row offers: `MEANINGS_COUNT` fed by the senses of a
      single-article word — exactly the number such a row shows today, so 35 007 words are untouched —
      and `DEFINITIONS_COUNT` fed by `homographTotal` for a word with several articles: `czë` reads
      "3 definicje", the three articles its panel will list, not three rows each claiming one and not a
      six the row cannot hand over. *That split is the correction above.*
    * The expansion lists those senses, **grouped under the article they belong to**: a header line with
      the part of speech, that entry's `note` under it
      as a remark where one exists, then one line per definition — `mer` offers ADJECTIVE *"Bardzo
      zmęczony czymś; osłabiony, strudzony"* and *"…"*, NOUN *"Urzędnik państwowy we Francji"*.
      Definition text is the only label that is always present (F14).
      *As applied (D9's second correction), the expansion lists the articles and stops there: numbered
      plate, part of speech, that article's `meaningsCount`, and its own `note` where it has one. The
      senses of an article are read on the page its plate opens.*
    * No new string: `MEANINGS_COUNT` is already pluralised in all four dictionaries
      (`i18n.service.spec.ts:21-44` — *1 znaczenie / 2 znaczenia / 5 znaczeń*). Only the scope of the
      number changes.
    * Opening a row is a **disclosure, not a navigation**: `aria-expanded` on the toggle, the senses
      listed under the row, each in the reader's language — measured: all 44 759 definitions exist in
      Polish and in no other language, so `localized-text.ts` falls back to Polish and already marks it
      as another language.
    * Choosing a line opens **that entry at that meaning**. The entry page renders meanings as bare
      `<div class="meaning">` with no anchor (`entry-page.html:73-76`); it needs `id="meaning-{id}"` and
      a scroll to it, or a `?meaning=` parameter. Without it, choosing a sense lands the reader at the top
      of an entry and they still have to hunt.
    * Paging stays entry-based: `total`, `page` and the page's own filter (`search-page.html:181-184`)
      keep counting entries; the fold is render-time only. Consequence, stated plainly: a page of 20
      entries can render fewer rows, and a word's senses can straddle a page boundary — which is exactly
      why the badge comes from `wordMeaningsCount` and the expansion fetches the whole group with
      `word: { EQ: … }` instead of trusting what happens to be in the page.
    * A translation search keeps the matched translation beside each sense line
      (`search-page.html:193-200`), so folding never hides which translation matched.
  * **P4.3 types and selections.** *(done.)* `entry.models.ts` (`KashubianEntry:11`, the Word-of-the-Day record
    :23, the shapes at :45,72,133) gains `homographNumber`, `homographTotal` and `wordMeaningsCount`;
    every query in
    `graphql.service.ts` that selects `word` for display
    (:50,64,80,143,284,303,320,342,369,391) selects them next to it, so a missing one fails in review
    instead of rendering blank.
  * **P4.4 the autocomplete changes, on purpose (F10).** *(done; no production code changed, as
    predicted — `foldSuggestions` already folded every row of one word into one suggestion, and did so
    for homonyms before the migration made homographs legal (`graphql.service.spec.ts` pins that at the
    service level today). A corpus of three real `czë` rows is what could still falsify it, so the
    reader-level case is now a spec too: `abe78da` types `czë`, answers the query with 18442/13531/13554,
    and counts **one** rendered `.mat-mdc-option` whose model carries all three ids; choosing it keeps
    the folded list. A single-article word still navigates.)* Clean words make `foldSuggestions`
    (`graphql.service.ts:244-262`) fold every sense of `czë` into **one** suggestion row carrying
    `entryIds: [ … ]`; `suggestionSelected` then keeps the list instead of jumping, which is already the
    coded intent (`search-page.ts:306-318`). That list is the folded one of P4.2 — so choosing a word
    with several senses no longer drops the reader on an arbitrary one of them. Pin it in specs: one row
    per word, not per sense; a single-sense word still opens its entry; the freed slots show other words.
  * **P4.5 Word of the Day** *(done; `find_word_of_the_day`, `WordOfTheDayRecord`, `WordOfTheDay` and the card all carry the two
  numbers, and the card composes `czë (2)`.)* (`word-of-the-day.html:5`) renders through `headwordLabel` once P3 feeds
    it. Land that pair together.
  * **P4.6 the admin, where the deleted validator used to speak.** *(done; the line is `SENSES_OF_THIS_WORD` plus `WILL_BE_SENSE_N`, and the second one names the headword
  the entry will read — “czë (3)” — because that, not a bare number, is what an editor is deciding about.
  It is asked on leaving the word field, it is never a blocker, the form carries no number field, and the
  table keeps one row per entry with their numbers in the labels.)* `entry-edit-page.ts` learns of a
    duplicate word today only from a rejected save (`errorText`/`fieldErrors`, :299-334). Instead: on
    word blur, `findAllKashubianEntries(page: {0,5}, where: { word: { EQ: <word> } })`, and an
    informational line — "this word already has N senses; this will be sense N+1". Never a blocker:
    refusing the save is exactly what pushed the numeral into the word. The form carries no number field
    (D4); the edit page shows what the server assigned. The admin table deliberately **keeps one row per
    entry** — an editor works on entries and labels them with their number; P4.2's folding is for
    readers.
  * **P4.7 sibling senses on the entry page (optional, second pass).** *(left undone, as marked. Everything it needs exists: the picker is a component of its own,
  `entry/word-senses.ts`, asked by a word, and `homographTotal` is what would decide whether the section
  renders at all.)* "inne znaczenia" under the
    heading, built from the same component and the same `EQ` query as the P4.2 picker; `homographTotal`
    only decides whether the section renders at all.
  * **P4.8 reordering is *not* in this plan (correction).** The first draft of P4 promised a reorder
    control. D4 gives the number to the server and no use case renumbers a group, so reordering needs a
    mutation (`MoveHomographSense`) with its event contract and replay handler — a decision of its own,
    not a control on a form. Recorded as open rather than deferred silently.
  * **P4.9 i18n.** *(done — `CHOOSE_MEANING`, `SENSES_OF_THIS_WORD`, `WILL_BE_SENSE_N` in the five dictionaries the app
  carries; `MEANINGS_COUNT` reused unchanged, and the key parity spec covers the new keys.)* The count reuses `MEANINGS_COUNT`; the numeral is not translatable text. New keys:
    the admin's line (`SENSES_OF_THIS_WORD`, `WILL_BE_SENSE_N`) and, if the disclosure wants one, a
    prompt for the picker (`CHOOSE_MEANING`) — in the dictionaries the app already carries.

## 4. Gates

Every phase ends with the whole gate green and is committed:
`DB_URL=jdbc:postgresql://localhost:5555/kas DB_USER=kas DB_PASSWORD=kas ./gradlew build` (the dev
`kas-db` container up, since `generateJooq` and `flywayMigrate` need it), every spec in
`kashubian/app/src/test/groovy` — 63 feature methods at P2, 68 at P3, the five of
`homograph/HomographsTest` among them — and on the frontend `npx ng build` and `npx ng test`
(150 specs in 17 files). P2 and P3 were each re-run as a commit, in a worktree at that commit, so
the history builds and tests at every step: the port sources that had been swallowed by the `out/`
ignore rule (`a3e6fa3`) made that possible, and one of them (`WordOfTheDayRecord`) had to be
recorded without this plan's two fields for P2 to compile on its own.

*Run for P1, on 2026-12-29:* the dump was restored into a scratch `postgres:18.6-alpine` container
(`kas-homo`, port 5557, `kas`/`kas`) and Flyway applied the whole chain to **1.0.17** —
`flyway_schema_history` there holds 17 rows, `1.0.17 homograph number` last. *(One thing to know
about that run, recorded here rather than hidden: 17 rows is 6 from the dump plus 11 applied, not
12 — `1.0.10 Backfill word forms` is not among them, because that run went through the build's
`flywayMigrate`/`generateJooq` path, which loads no Java migrations, exactly as that migration's
own comment says it cannot. So that corpus carries only the 35 147 lemma rows in `word_form` (the
SQL of `1.0.13` writes those in both paths) and still has the `variation` column. Nothing above
depends on paradigm rows — the lemma gate reads `slot='word'`, which is lemma rows — but the path
an application takes when it upgrades a database was not what ran here. It ran for the deploy, at
the end of this section, and that is where the numbers of the full path are recorded.)* After it: 35 147
entries and 44 759 definitions, both unchanged from before the update; **0** rows matching
`word ~ '\([0-9]+\)$'`; **0** same-word groups whose numbers are not exactly `1..n` (the check
counts distinct numbers too); **0** `word_form` `slot='word'` rows differing from their entry's
`word`; the same-word groups being 140 groups over 285 entries; `normalized_word` unchanged for
every one of the 35 147 rows, which is the search path saying it was not touched; and
`select id … where normalized_word = 'cze'` still answering 13531, 13554, 18442 — now numbered 2, 3,
1. `lewi` reads 1 and 2, `spódkã`, `Mrózk` and `abò` were spot-checked by hand, and
`\d kashubian_entry` shows `kashubian_entry_word_unique_index` gone and
`kashubian_entry_word_homograph_number_unique_index` in its place. The dev `kas` database is left at
the migrated schema (jOOQ needs it), and the scratch one is left running under the name `kas-homo`:
P3's counts and the re-runs of this section are measured on that corpus, not on a seeded database.

*Run for P3, on 2026-12-29:* the same migrated corpus, queried through the two correlated counts the
finder emits, verbatim: `czë` → `homographTotal` 3 and `wordMeaningsCount` 6 for each of 13531,
13554 and 18442; `lewi` → 2 and 8 for 2195 and 32312; and a word with one article answers
`wordMeaningsCount` equal to the `meaningsCount` it answers today, which is what leaves a
single-article row unchanged in P4. Nothing about paging is in that query: a page's `total` is a
distinct count of entries, which is what `HomographsTest`'s paging spec checks on top of it.

*Run for P4, on 2026-12-29:* `ng build` has no error; the pre-existing `anyComponentStyle` warning on
`search-page.css` moves from 7.39 kB to 7.99 kB of the 4 kB warning budget (8 kB error budget
unmet by design — the sense picker's styles live in its own component, which is why the page's file
grew by 44 lines and not by the picker). `ng test` is 150 green. The byte-identity gate is
`entry-page.spec.ts`: an h1 of `czë` article two renders `czë (2)` and a see-also chip to article
three renders `czë (3)`, both composed from numbers. The folding gates are `search-page.spec.ts`
(one row for a word held by two articles of three; that row says `3 definitions`, the articles it
offers, and not the 6 senses it cannot hand over; its panel renders `czë (1)`, `czë (2)` and `czë (3)`
as plates linking to 18442, 13531 and 13554, each with `particle 2 meanings` / `noun 1 meaning` /
`conjunction 3 meanings` beside it and six `.sense-line`s under them; the Sychta note only as a remark;
a chosen line linking `/entries/13531?meaning=43`; a lone word still a plain pill, its badge
`1 meaning` and never the word for articles), `i18n.service.spec.ts` (the Slavic categories of the new
label: 1 definicjô / 2 definicje / 5 definicjów, 1 definicja / 2 definicje / 5 definicji), `word-of-the-day.spec.ts` (`czë (2)` from a
pick that carries the numbers), `admin-entries-page.spec.ts` (three entries, three rows, two of them
`czë (1)` and `czë (2)`) and `entry-edit-page.spec.ts` (typing `czë` yields a line naming `czë (3)`
without any field holding a number, and saving is not blocked). The autocomplete gate is the three
specs added to `search-page.spec.ts` in `abe78da`: typing `czë` and answering the suggestion query with the three
articles the corpus really has renders **one** option (`document.querySelectorAll('.mat-mdc-option')`,
the panel actually opened), whose model carries all three entry ids; choosing it navigates nowhere and
re-asks the list by that word, while a word with one article still goes straight to `/entries/65`.
Nothing in `search-page.ts` or `graphql.service.ts` had to change for that: the fold is
`foldSuggestions`, and `graphql.service.spec.ts` already pinned it for homonyms — "suggests Kashubian
headwords as pairs with themselves" answers two rows of one word and expects one row carrying both
entry ids, and "suggests deduplicated translation pairs of the searched language" shows a limit of 3
filling its third slot with another word once the duplicates folded ("the freed slots show other
words"). Homographs go through that same rule, which is the point F10 makes about the data being the
only thing that changed. `grep` over `src` finds no word with a `(n)` suffix typed into it.

*Run for the panel's second shape, on 2026-12-29:* `ng test` is 154 green. The D9 gates now read
`1. czë`, `2. czë`, `3. czë` as plates opening 18442/13531/13554, each with `particle 3
meanings` / `conjunction 2 meanings` / `particle 1 meaning` beside it and the article's own `note`
under the ones that have one — and no `.sense-line`, no link into a single meaning. `word-pill.spec.ts`
and `headword-label.spec.ts` hold the numbered label next to the inline one, and a gate reads the
panel's invitation, which says *choose a definition* because that is what the badge counted. Checked
through the real domain in headless Chromium in four reader languages (csb/pl/uk/de): badge and
invitation use the same noun in every one, and the panel renders the three numbered articles. No
backend change was needed for any of it: `meaningsCount` and `note` are already in the read model.

*Run for the deploy, on 2026-12-29:* the live site was asked about — and it was 31 commits and
twelve migrations behind (`master` at `0c0ed42`, a November jar, `flyway_schema_history` at 1.0.5,
`272` words still carrying their numeral, and no `localized_text`, `word_form` or `form_slot` at
all). `release` was fast-forwarded into `master` and pushed, so CI ran green for `0d5a36a`, and the
stack on `adam-server` was updated. Rehearsed first on the Postgres production actually runs: the
same dump restored into a scratch `postgres:14.5` container (`kas-pg14`, port 5559) and the built jar
started against it, so it was **the application's own Flyway** that applied all twelve pending
migrations — `1.0.10 Backfill word forms` among them, five seconds and its self-checks over 35 147
real rows — up to 1.0.17, and that instance answered `czë` as `homographNumber` 1, 2, 3 with
`homographTotal` 3 and `wordMeaningsCount` 6. That is why `kas-db` staying at 14.5 is a decision
rather than an oversight. Then on the server: `pg_dump -Fc` first
(`/home/aiagent/backups/2026-12-29-175733-kas-before-1.0.17/`, `7da5dcca…`), the jar uploaded and
sha256-verified, the base image moved to `eclipse-temurin:25-jdk-alpine`, `up -d app`. Startup
applied the twelve (`now at version v1.0.17`); seven of its 7:48 were one `alter table` waiting
behind four `active` sessions of the replaced container whose client had gone — `pg_terminate_backend`
on those abandoned reads and the chain went through. Re-read on the real database afterwards: 35 147
entries and 44 759 definitions, **0** suffixed words, **0** groups that are not `1..n`, **0** lemma
rows disagreeing, 140 groups over 285 entries, `czë` = 18442/13531/13554 numbered 1/2/3, the
word-only index gone with `kashubian_entry_word_homograph_number_unique_index` in its place,
`word_form` 233 477 rows and `localized_text` 122 366 — those two tables existing there for the
first time. Its event log is the first v1 log anywhere: V1_0_6 stamps all 81 948 rows version 1, and
this build refuses to replay a v1 row — which is harmless only because a replay runs when the entries
are missing and the log is not (`SeedKashubianEntries` asks `countEvents() > 0 && countAllEntries() <= 0`),
and because D8 makes a dump restore the recovery path for this data. Through the domain:
`where:{word:{EQ:"czë (2)"}}` now returns `total: 0` and `where:{word:{EQ:"czë"}}` returns the three
articles with their numbers, `/custom-query/word-of-the-day` carries both numbers, and the SPA under
`/kashubian/` is the `abe78da` build (`main-VBTXEJAI.js` → `main-7BFH7CGY.js`). `kas-pg14` is left
running next to `kas-homo`: it is the production-shaped copy on the production Postgres version.

* P1: the assertions under "Loudness" pass on the dump, and `select word from kashubian_entry where word
  ~ '\([0-9]+\)$'` returns zero rows on a migrated database. A search for `czë` returns the same entry
  ids before and after the migration (normalized text unchanged — this is the gate that proves the
  lookup was not touched).
* P2: creating `czë` twice yields `(1)` and `(2)` and both survive; creating it a third time yields
  `(3)`; a v4 `CREATE_ENTRY` replay restores the recorded numbers, and a v3 row is refused with the
  existing message; a rename to an existing word takes the next free number.
* P3: `homographTotal` is 1 for a lone word and n for a group of articles; `wordMeaningsCount` is the
  senses of the word (`czë` → 6, `lewi` → 8) and equals today's `meaningsCount` for a word with one
  article; a page's `total` is unaffected (correlated subqueries, no join — F6 of `VARIATION_PLAN.md` is
  the trap). The Word-of-the-Day record carries the two label fields.
* P4:
  * `headwordLabel` spec: a lone word renders bare, `homographTotal > 1` renders `word (k)`, and missing
    fields render the bare word — never `undefined`, never an empty label.
  * Unchanged for a reader, deliberately: the entry heading, see-also chips, Word-of-the-Day card and
    the admin surfaces read `czë (1)`/`czë (2)`/`czë (3)` — **byte-identical to what those 272 rows
    display today**. That is the gate saying the migration itself is invisible.
  * *Correction to the first draft:* the search list is **not** part of that equality — D9 changes it on
    purpose. Its gates are the other way round: a word with several articles appears **once**; its badge
    is the senses of the word (`czë` → 6, `lewi` → 8), not of one article; opening it lists **exactly
    that many choices**, grouped under their article, without navigating; choosing one opens its entry
    **at that meaning**; an entry `note` shows only as a remark under its article header, never as a line
    label; a word with one article looks exactly as it does today.
  * Paging is untouched: `total` and the page size still count entries, and a search for `czë` returns
    the same entry ids as before (F13's folding must not change what is found, only how it is grouped).
  * Autocomplete: typing `czë` offers one suggestion, not three; choosing it keeps the folded list when the
    word has several entries and opens the entry when it has one (F10).
  * Admin: creating a second `czë` is **not** rejected, the form says it will be sense 2, and after the
    save the entry page reads `czë (2)`. Nothing in the form let the admin type that number. The admin
    table still shows one row per entry.
  * No spec or fixture grows a `(n)` suffix in a word by hand (F12) — the numeral comes from data.

## 5. Appendix: how §0 was measured

All against `kas-prod-2026-12-28.dump` loaded into a scratch container, SQL kept in
`/tmp/opencode/q_*.sql` and `l[1-4].sql` at the time of writing.

```sql
-- suffixed rows, and the exact-spelling groups after stripping
WITH st AS (SELECT id, word, btrim(regexp_replace(word, '[[:space:]]*\([0-9]+\)$', '')) AS base,
                   coalesce((regexp_match(word, '\(([0-9]+)\)$'))[1]::int, 0) AS sn
            FROM kashubian_entry)
SELECT count(*) FILTER (WHERE word ~ '\([0-9]+\)$')                        AS suffixed_rows,
       (SELECT count(*) FROM (SELECT base FROM st GROUP BY base HAVING count(*) > 1) t) AS groups,
       (SELECT count(*) FROM (SELECT base FROM st GROUP BY base HAVING count(*) > 1) t
          JOIN st s ON s.base = t.base)                                   AS entries_in_groups
FROM st;

-- copy-straight vs renumber, and the noise suffixes
WITH st AS (… the same st …), g AS (SELECT base, count(*) n, max(sn) mx, min(sn) mn,
                                        count(DISTINCT sn) ds
                                 FROM st GROUP BY base HAVING count(*) > 1)
SELECT count(*) FILTER (WHERE mn = 1 AND mx = n AND ds = n) AS copy_straight,
       count(*) FILTER (WHERE NOT (mn = 1 AND mx = n AND ds = n)) AS need_renumbering,
       count(*) FILTER (WHERE mn = 0) AS groups_with_a_bare_entry
FROM g;
```

The four lists the cleanup needs, one CSV per list, next to the dump:

| file | rows | what it is |
|---|---|---|
| `../db/homograph-1-strip-noise-suffix.csv` | 30 | a numeral with no sibling: `Mrózk (2)` → `Mrózk`. P1 step 2 deletes these |
| `../db/homograph-2-renumber-groups.csv` | 44 | groups not contiguous from 1, with their members. P1 step 3 renumbers them |
| `../db/homograph-3-identical-definition.csv` | 2 | `spódkã (1)` ADVERB / `spódkã (2)` PREPOSITION, same definition. **Editorial** (F8) |
| `../db/homograph-4-spelling-neighbours.csv` | 14 | numbered entries with a near-twin entry: `Mrózk`/`mrózk`, `łup*`/`łup!`, `grob`/`grób`, `dróbka`/`drôbka`, `pół`/`pôl`, `reno`/`rëno`, `wiele`/`Wielé`, `kąsk`/`kask`, `kôrba`/`kòrba`, `przepasc`/`przëpasc`, `łësy`/`lësy`, `gòlgòta`/`Gòlgòta`. **Editorial**: same lexeme with a variant spelling, or two words. Not the migration's call (F8) |
