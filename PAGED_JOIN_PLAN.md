# Plan: a paged read that answers — page the entries, then read their parts

> **Status: D1 chosen by the owner, written and live (2026-12-29).** §0 and §1 are the measurements
> that led here, against the production database on adam-server and against the statement the running
> application actually produces (taken from its own log). The page is now a joined derived table in
> `AllFinderBase.selectElements`: `./gradlew test` green (68 specs, the fully-joined paged query of
> F5 among them), deployed as the usual jar, and its own §4 gates re-measured against the deployed
> build — the whole-list page with every sense and all four languages joined answers in **10.9 ms**
> (`EXPLAIN ANALYZE` of the statement the new finder logs: a `Limit` over an index scan, the joined
> parts read per page row), 0.09–0.14 s through the API, the panel of `czë` 0.52 s, a Kaszubian
> search 0.08 s, a translation search 0.15 s. F2 is gone with it: a page of 10 holds **10 words**
> (`total 35 147`), where M8's page of 10 held 2.

A list of words that also shows what each word *means* is the one read the application cannot
answer. It is not slow at the edge: a page of six words with their senses costs 18.5 s, a page of ten
words of the whole dictionary does not answer at all, and a page that *is* answered can hold fewer
words than it asked for. Everything below is one statement, the one `AllFinderBase` builds.

## 0. Measured 2026-12-29

The statements were taken from the application's own log (`AllFinderBase.kt:116` logs `Select query:
$sql`) and run in `psql` on `kas-db` (PostgreSQL 14.5, 35 147 entries, 44 759 meanings, 44 759
translations, 233 477 word forms), with the values the application binds (`like 'reba%'`,
`offset 0 fetch next 10`). Times are `psql` `\timing`, one session, nothing else running.

| # | the read | measured |
|---|---|---|
| M1 | **the statement the application runs today** for a search of a Polish-typed word, listing entries and selecting their `meanings { translation }` and the counted columns | **18 490 ms**, 6 rows |
| M2 | the same page and joins, the ids reached first and the parts read only for them | **1.0 ms**, the same 6 rows |
| M3 | a page of 10 words of the whole dictionary (no criterion), senses joined — today's shape | **no answer**: cancelled at its 100 s statement timeout; through nginx it is the 504 the reader saw |
| M4 | the same page of 10, ids first, the joined rows and counted columns read for that page | **42.6 ms**, 11 rows |
| M5 | a page of 10 words, nothing joined, **with** `homographTotal` / `wordMeaningsCount` / `meaningsCount` | **882.8 ms** |
| M6 | the same page, **without** those three columns | **57.8 ms** |
| M7 | the same page, with only `meaningsCount` | **179.6 ms** |
| M8 | a page of 10 joined rows for a broad search (`normalized_form like 'cze%'`): rows vs words | 10 rows = **2 words** |
| M9 | the page sub-query on its own (`select distinct … order by word offset 0 fetch next 10`), narrow criterion | **5.1 ms** |
| M10 | the same senses read from the meaning side (`findAllMeanings` by one word) — what the frontend does today | ~1–2 s |

M2 and M4 are the same reads written the other way round, by hand, from the logged statement: the ids
of the page first, then its rows. (A literal rewrite of M1 with the page joined by hand failed to
parse — `invalid reference to FROM-clause entry for table "translation"` — which is a warning about
how delicate that statement is, not about the fix; M2/M4 are that rewrite done correctly.)

M8 is a defect the reader would see before any timing: a query that selects a word's parts and asks
for 10 of them pages **rows of the join**, so its page holds two words and its `total` still counts
them as ten.

## 1. Why: the page is a filter, not a join

`AllFinderBase.selectElements` (`AllFinderBase.kt:84-120`) builds

```sql
select <every selected column, joined collections included>
from kashubian_entry as entry
  left outer join meaning …  left outer join translation …      -- the selected parts
where entry.id in (select entry_id from
  (select distinct <the same columns> from entry
     left outer join word_form … where word_form.normalized_form like ?
   order by entry_word offset ? rows fetch next ? rows only) as entry)
order by entry_word, meaning_id, translation_id
```

`EXPLAIN (ANALYZE, BUFFERS)` of that statement, verbatim excerpt:

```
Sort  (actual time=19649.206..19649.334 rows=1 loops=1)
  ->  Hash Right Join  (actual time=16243.699..19649.253 rows=44759 loops=1)
        Filter: (SubPlan 7)
        Rows Removed by Filter: 44758
        Buffers: shared hit=2377135
        ->  Seq Scan on translation   (actual time=0.016..79.465 rows=44759 loops=1)
        ->  Hash → Seq Scan on meaning (actual time=0.022..77.031 rows=44759 loops=1)
        ->  Hash → Seq Scan on kashubian_entry entry (actual time=752.251..830.316 rows=35147 loops=1)
        SubPlan 7
          ->  Limit (actual time=0.377..0.395 rows=1 loops=44759)
                Buffers: shared hit=2372233
                ->  Unique → Sort → Nested Loop
                      ->  Index Scan using word_form_normalized_form_index (rows=4 loops=44759)
```

Read from the bottom: the page itself is cheap — an index scan and 0.4 ms. The plan **runs it 44 759
times**, once for every row of a full `entry × meaning × translation` join, because the page is
reached by `where id in (select … offset … fetch …)` and PostgreSQL applies that as a filter after
joining the whole tables rather than as a semi-join to the ten ids. Nothing about the data or the
indexes is wrong: `word_form_normalized_form_index`, `meaning_kashubian_entry_id_index` and
`translation_meaning_id_index` are all used the moment they are asked for.

The same shape explains M5–M7: the counted columns are correlated subqueries *inside* the
`select distinct`, so they are evaluated over every row the criterion matches, not over the ten rows
of the page.

## 2. Facts

| | | |
|---|---|---|
| F1 | The paged `IN (select …)` is planned as a per-row filter over the joined outer rows: `Filter: (SubPlan 7)`, `loops=44 759`, 2 372 233 buffer hits (M1's plan). Every selected one-to-many collection multiplies that outer row count. | P1 |
| F2 | A page of a query that joins a collection counts *joined rows*, not entries (M8: 10 rows = 2 words), while `countEntriesIfPaginationFieldsExists` counts entries. So a page can be short and its `total` inconsistent with it. | P1 |
| F3 | The counted columns (`homographTotal`, `wordMeaningsCount`, `meaningsCount`) are correlated subqueries inside the paged `distinct`, so their cost follows the criterion, not the page size: 882 ms for a page of 10 words with them, 58 ms without (M5–M7). | P1 |
| F4 | Nothing else is at fault. The same statement's page sub-query alone is 5 ms (M9); the same rows reached through the page ids are 1–43 ms (M2, M4); every needed index exists and is used. | — |
| F5 | What covers this is not a unit test of the finder but the Spock specs of `kashubian/app/src/test` (11 classes, Testcontainers): `graphQL/find_all_entries_all_fields.graphql` is a paged `findAllKashubianEntries` selecting *everything* — `wordForms`, `note`, `base`, `soundFile`, `others`, `meanings` — and `KashubianEntryControllerCRUDTest`, `WordFormsTest` and `HomographsTest` compare the answer it returns. That is the hardest case of the shape changed here, and it is the gate. | P1 |
| F6 | The frontend is already written for whatever is chosen: it reads words without their parts (`graphql.service.ts: entriesQuery`), reads a word's glosses from the meaning side beside the articles (`SENSE_GLOSSES_QUERY`), and the list rows already render a paired translation when the read carries one. | — |

## 3. The proposals

### D1 — page the ids, then read the page (recommended)

`AllFinderBase.selectElements` becomes two steps, or one statement whose page is *joined*:

```sql
select <every selected column>
from (select distinct entry.id, <only the order-by expressions>
      from entry <the joins the criteria need> where <criteria>
      order by … offset ? rows fetch next ? rows only) as page
join entry on entry.id = page.id
left outer join meaning … left outer join translation …
order by …
```

Measured as M2 and M4: 1 ms for the narrow case, 42.6 ms for the whole list, *with* the joined
parts and the counted columns — because the page is now a source of ten ids instead of a test applied
to 44 759 rows, and the counted columns and joined parts are evaluated for those ten only (F3 goes
with it: the counted columns move out of the paged `distinct`).

* What it fixes: every list query of both finders (`findAllKashubianEntries`, `findAllMeanings`),
  the reader's "what this word means beside the word" in every language, M3 and M8, and the 0.9 s the
  plain word list pays for F3.
* Where: `kashubian/modules/shared/src/main/kotlin/…/graph/AllFinderBase.kt` (`selectElements`, and
  the columns it puts in the page: ids + order expressions only — `distinct`, because `id(orderBy: ASC)`
  names the id twice and the page would then order by an ambiguous alias; `joinsForOrdering()` for the
  tables an order expression needs). No schema change, no GraphQL change, no change to the response
  shape: what changes is that the joined parts and the counted columns are now affordable beside a page,
  which is what `dictionary-fe` asks for again.
* Cost: contained (~30 lines) but shared — it changes the SQL of every paged query in the application.
  The gate is the specs of F5 run through `./gradlew test` plus §4. Deploy is the usual one: jar from HEAD,
  `backend/build/libs/kashubian-dic.jar`, `docker compose build app && docker compose up -d app`;
  rollback is the previous jar.

### D2 — ask for less: no counted columns in a list read

The frontend stops selecting `wordMeaningsCount` (and keeps a row's own `meaningsCount`), and the
sense count a badge shows is summed from the rows of the page. M5 → M6: 883 ms → 58 ms for a page of
10 words.

* Cheap, no backend change, and it removes most of the plain list's cost today.
* It is **wrong at a page boundary**: a word's articles are consecutive in `order by word` but not
  guaranteed to land on one page, which is why the count is the database's
  (`GraphQLColumnsAndTables.kt:133-141` says so). A badge would then under-count. It also does not
  touch M1–M4 at all: the feature the owner asked for still cannot be answered.

### D3 — copy the answer into the database

A view or column carrying, per entry, the first gloss of each language (and per word, its counts), so
a list read selects plain columns: no join, no correlated count, ~58 ms (M6) whatever it shows.

* It makes "a translation beside every word, any search" cheap, and it needs no change to the finder.
* It is a second copy of meaning data: it must be kept true on every write (a trigger, or a refresh
  with the store's transaction), and it can only ever answer *"the gloss of an entry"*, never the
  senses a reader is choosing between. A migration plus a refresh rule is more moving parts than D1,
  for a narrower answer.

### D4 — leave the read as it is

The pair stays where it is affordable — a search in Polish/English/German/Ukrainian already pays for
that table in its `where`, so the flag and the word appear there (0.1–0.2 s) — and a Kashubian search
says what a word means in the panel under its row (~1–2 s, M10) and on the article page.

* No risk, already live. The cost is that a Kashubian search never shows the gloss beside the row,
  and the app keeps a read shape that can hold the whole connection pool for a minute (which is what
  starved every other reader today).

## 4. Gates, if D1

1. `EXPLAIN (ANALYZE)` of the two statements the new finder logs, for the three cases of §0 (a narrow
   criterion, a broad one, none): no `SubPlan` with `loops` above the page size, and the page's rows
   ≤ its `limit` with `count(distinct id)` = the number of entries returned (F1, F2).
2. Timings recorded the same way as §0: M1 ≤ 100 ms, M3 answered (target ≤ 200 ms), M5 ≤ 100 ms.
3. Responses compared against the running build for `czë` (entries 18442/13531/13554,
   `homographTotal 3`, `wordMeaningsCount 6`) and for `ryba` in Polish: byte-identical except the
   parts the query selects, so the frontend needs no change.
4. `dictionary-fe`: 159 specs still green, then its list query selects the parts again
   (`meanings { translation … }`) and `/tmp/opencode/live-check7.mjs` — a browser pass over the
   deployed site in all four search languages — shows the paired word in the rows of a *Kaszubian*
   search too.
5. `docker logs kas-app` for a full browsing session: no `HikariPool-1` timeout, no statement above
   a second.

**Measured against the deployed build (2026-12-29).** 1 and 2: the statement the new finder logs for
the unfiltered list, page of 10, `meanings { translation }` joined — `Limit … Parallel Index Scan
using kashubian_entry_word_homograph_number_unique_index`, the collections read by `Nested Loop
Left Join … loops=10`, **Execution Time: 10.895 ms**; no `SubPlan` with `loops` above the page size.
3: the same reads through the API answer in 0.09–0.14 s (whole list), 0.63 s then 0.08 s (`reba`),
0.52 s (the three articles of `czë` with their senses and glosses), 0.15 s (`ryba` in Polish) —
the same words, numbers and glosses as before the change, only with the page now holding its
`limit`. 4: `dictionary-fe` asks for `meanings { translation { … } }` in its list, its field and
the panel of a word again. One defect the specs found first: a query ordering by `id(orderBy: ASC)`
put the id into the page twice and PostgreSQL answered `column reference "entry_id" is ambiguous` —
the page's columns are a set now.

## 5. How the numbers above were produced

`/tmp/{a-shape,b-page-size,c-counts,d-shapes,e-pagewidth,fix-shapes}.sql` on adam-server, run as
`docker exec -i kas-db psql -U kas -d kas < file`; the statement of M1/M2 from
`docker logs kas-app | grep 'Select query'` (`/tmp/sel.txt`). All removed afterwards; the statements
themselves are in this file's §0 and §1.
