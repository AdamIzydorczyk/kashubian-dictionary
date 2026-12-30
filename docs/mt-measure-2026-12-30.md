# MT measure — the corpus today, and the queue the batches will draw from

P0 of `../TRANSLATION_PLAN.md` (measured 2026-12-30, read-only against the live `kas-db`
on adam-server, schema 1.0.26 — migrations 1.0.25 and 1.0.26 were applied the same morning at
07:33, which is why these numbers are not the ones `SENSE_PLAN.md` §0 stated on 2026-12-29).
The four §7 queries ran verbatim through `docker exec kas-db psql` (one sudo ask, the wrapper
rule); every number below is their output, nothing is estimated.

## 1. size today

```
entries (kashubian_entry)                    35 147
senses (sense)                               43 557
meaning links (meaning)                      44 673
translation rows (all languages)             48 396
```

`translation`, one target word per row (the shape since `V1_0_20__translation_rows.sql`):

```
language   rows     distinct text   distinct normalized   senses
pl         48 383   36 919          36 503                43 363
de             12      12              12                     10
en              1       1               1                      1
uk              0       0               0                      0
```

`localized_text`, per field and language:

```
field       language   rows
definition      pl       43 557
note            pl       77 181
```

One non-blank definition per sense (43 557 = `count(sense)` — V1_0_20's loudness block keeps
that invariant), and no language but Polish anywhere. Notes are entry- and sense-level Polish
excerpts; the field split is not in this table because P8 does not start yet.

Against TRANSLATION_PLAN §0: `43 400` non-blank Polish *cell values* became `48 383` Polish
*rows* in the row split, and the 1 `en` / 12 `de` / 0 `uk` values are unchanged; senses moved
43 579 → 43 557 with what `V1_0_25`/`V1_0_26` applied this morning removed.

## 2. the D2 job size, measured

The distinct non-blank Polish gloss strings — one answer per distinct source, D2:

```
pl rows non-blank                    48 383
distinct text                       36 919
distinct normalized (case/accent-
  insensitive, NOT one meaning,
  kept apart per D2 tier 2)          36 503
```

So each target language is a job of **36 918** distinct glosses (one is already answered in
`en`), not 43 k, and the difference is what D2 dedup buys. This is bigger than the plan's
hope of "a few thousand lookups" — at P3's 40 rows per batch it is ~923 batches per target —
which is a P4 cost fact the owner should weigh before P4, not a reason to dedup less.

The 100-character `TranslationDto` cap asks about nothing: **0** pl gloss values exceed 100
characters (0 distinct ones too), and none contains a newline or leading/trailing space.
5 761 rows are multi-word (contain a space) — sentence-like glosses go to a human per D6.

## 3. the D7 queue

`not exists (… language = 'en')` — every **gloss row** of every sense with a Polish gloss and no
English one:

```
senses in the queue                       43 362   (43 363 with a pl gloss minus the one with an en answer)
gloss rows in the queue                   48 330   (one row per (sense, gloss) — this is the job)
distinct glosses in the queue             36 870   (≈ 922 batches of 40 at P3; D2 dedups the 7 551
                                                    strings several senses state alike)
max gloss rows per sense                       6   (the "most connected first" key of plan §7)
senses stating more than one gloss         4 236
```

Those are the numbers **after** P3.5 ran (2026-12-30 10:40, `V1_0_27` applied by the app at
startup): before it, the queue held 48 382 rows / 36 918 distinct strings, 104 of them split
halves. `V1_0_27` deleted 52 closing halves, rewrote 52 opening halves into complete glosses and
restated one gloss that had lost its negation, so the queue re-dumped from the same query has no
fragment rows in it. That build (`ba3c4b71…`) is kept as `queue-en.pre-batch001.csv`.

**After P7 applied batch-001** (2026-12-30 11:10, `kas-app` 0.0.3):

```
senses in the queue                       43 244   (−118 — the senses batch-001 answered)
gloss rows in the queue                   48 018   (−312: batch-001's 119 asked pairs, minus 193
                                                    more rows those same senses stated — a sense
                                                    answered once leaves the queue entirely)
distinct glosses in the queue             36 758   (−112: strings only answered senses stated)
```

**After P7 applied batch-002** (2026-12-30 11:58, same build — no deploy, the endpoint was
already live; rollback dump `kas-pre-batch002.sql.gz`, sha `9e37c9cc…`):

```
senses in the queue                       43 153   (−91 — batch-002 answered 91 distinct senses)
gloss rows in the queue                   47 843   (−175: 126 asked pairs + 49 more rows those
                                                    senses stated)
distinct glosses in the queue             36 703   (−55)
```

Two counts worth noting, both expected: the 19 `made: false` answers were senses batch-001 had
already answered (D2 shares the string across senses, and a sense answered once is gone from the
queue — so a later batch listing that sense states the same word and changes nothing); and 40
batch rows can touch far fewer than 40× senses, since glosses pile up on one sense (`nieprosti`
states four of batch-002's, `wënëkac sã` three).

**After P7 applied batch-003** (2026-12-30 14:2x, same build; rollback dump `kas-pre-batch003.sql.gz`,
sha `1026b6ed…`) — the first batch run under the dictionary-attestation rule (D9): 40 rows drawn,
27 backed by the reference dictionary and applied, 11 held for want of attestation (`hold-003.txt`
states the reason per row), 1 `NEEDS REVIEW`. **64 rows on 49 senses written, 3 `made: false`, 0
refused**; `verify-apply.mjs`: 64/64 present, 0 wrong search keys, 0 missing, and all 16 held
(sense, text) pairs confirmed **absent** — nothing held leaked in.

```
senses in the queue                       43 104   (−49 — the senses batch-003 answered)
gloss rows in the queue                   47 739   (−104)
distinct glosses in the queue             36 656   (−47)
```

Current file: `tools/mt/queue-en.csv`, sha256
`95e48bad482df93216f9132f1519e5b5a28992a4a734ad6e48157f426a0b2b25`; superseded builds are
`queue-en.run1-one-gloss-per-sense.csv`, `queue-en.pre-batch001.csv`,
`queue-en.pre-batch002.csv` and `queue-en.pre-batch003.csv`. The query that produces it is now a
file in the pipeline (`tools/mt/queue-dump.sql`), not a snippet in this note.

Previous file: `tools/mt/queue-en.csv`, sha256
`943cbc2d5b13fb4aaac32890f0cee7b5ec3130b762c246f16e2b2ecb236f1047`; the superseded builds are
`queue-en.run1-one-gloss-per-sense.csv`, `queue-en.pre-batch001.csv` and
`queue-en.pre-batch002.csv`.

**Corrected the same day, and the correction is the point.** The first version of this queue used
plan §7's query as written, which grouped by sense and took `min(t.text)`: **one row per sense**,
43 362 rows, 34 376 distinct strings. Measured against the table, that drops 5 020 answers — a
sense answering five Polish glosses (`nieprosti`: `nie taki`, `niewłaściwy`, `podejrzany`, `zły`,
`jak być powinien`) would have had one of them translated and four left blank. §7 now queues one
row per (sense, gloss); the superseded one-gloss-per-sense build is kept as
`queue-en.run1-one-gloss-per-sense.csv`.

What P3 must still skip: nothing — the fragments are gone. Verified after the migration: 0 rows
with an unbalanced parenthesis in the queue, the 52 repaired glosses present
(`stokrotka (pospolita, łąkowa)`, `spiczasty (-a, -e)`, `nie jak być powinien`).

P7's apply makes a re-run idempotent through
the unique index on `(sense_id, language, text)`.

## 4. what P3/P4 must carry besides the gloss

D1's context (headwords, part of speech, the sense's Polish definition) lives in
`kashubian_entry.word` / `.part_of_speech`, `meaning` and `localized_text(field='definition')`
and is joined at batch extraction, not stored here. Distinct glosses shared by several senses
appear once in the batch file with all their sense ids, because D2 says one answer is applied
to every sense that has the text.
