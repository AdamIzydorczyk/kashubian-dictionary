# db/ — corpus artifacts the schema work rests on

Three kinds of file live here, and none of them is application data: they are records of the data.

| file | what it is |
|---|---|
| `gloss-rows-rejoined.csv` | the 52 gloss rows V1_0_27 joined back together, and the 22 sibling rows it left for a human (column 9) |
| `sense-merge-by-word-set.csv` | the word-set test behind the merge decisions (D9/D10) |
| `audit/` | the data-quality classes the 2026-12-31 SQL/linguistic audit measured — proposal sheets for the owner (D9/D10), not applied data |
| `kas-adam-2026-12-31-at-1.0.42.sql.xz` | **full restore point of the corpus** at the end of the migration run V1_0_33 … V1_0_42 |

## audit/ — proposal sheets from the 2026-12-31 audit

`kashubian_dictionary_database_audit.md` (root) audited the schema and the corpus at 1.0.42. Its
structural findings became migrations V1_0_43 … V1_0_47; what is *data* stayed here as proposals —
each class waits for the owner's per-class ruling (D9/D10). **Three classes are closed** (the targeted
claims by V1_0_48, the case-forms class by V1_0_49, the duplicate-definition class by V1_0_50); their
sheets now carry the measurements and the rulings, and every time the measured answer differed from
what the audit asserted — twice the class did not exist, once it was three classes in one sheet. All
four files were generated from a scratch restore of the 1.0.42 dump with V1_0_43 … V1_0_47 applied, so
their ids and texts are the state the migrated schema answers, not the audit's quoted event payloads.

| file | rows | what it lists |
|---|---|---|
| `audit/audit-targeted-claims.csv` | 8 | **ruled and applied 2026-12-31 by `V1_0_48__the_owner_ruled_on_the_eight_named_claims_of_the_audit.sql`** — every individually-named claim of the audit's §5.1, re-verified against the corpus, with the owner's ruling for each recorded in the verdict column (`RULED` / `CLOSED` / `KEEP` / `FALSE POSITIVE`). Two claims turned out to be the audit's own errors seen again (the Ateńczik pair is a real modern/ancient distinction; aplikacjô's fingering is attested by the corpus's own example) — kept, with the sheet saying so |
| `audit/case-forms-stored-as-lemmas.csv` | 106 rows (101 entries) | **ruled and closed 2026-12-31 — the class claim did not survive measuring it, and every entry it names was kept.** Two new columns carry the result: `measured_verdict` says per row what the entry actually is (30 possessive adjectives — a real class with its own POS, 13 frozen instrumental adverbs, 6 the names of the grammatical cases themselves, 6 pronoun forms, 6 phrases, 33 separate lexemes; 19 of the headwords are *already* registered in `word_form` under their lemma, which is why the form search works), and `owner_ruling` records the owner's decision. The two sub-claims died on corpus evidence: the 47 `(genitive … of X)` notes name the **Polish pivot** word, not the Kashubian headword, and the "Polish instrumental `ą`" claim is the corpus's own convention (4023 feminine instrumental forms in `-ą`, 42 in `-ã`). What measuring found instead — six senses answering a homophonous word while defining another — was ruled sense by sense and applied by `V1_0_49__six_case_form_senses_answer_their_own_definition.sql` |
| `audit/umbrella-bleed-groups.csv` | 6 272 groups (2 696 entries) | §6.5: one row per (entry, language, gloss) that more than one sense of the entry carries verbatim — the cross-sense bleed; valid isomorphic polysemy and the bleed look identical here, which is why it is a sheet, not a migration |
| `audit/duplicate-definition-senses.csv` | 834 groups | **ruled and applied 2026-12-31 by `V1_0_50__a_sense_answered_in_the_same_words_twice_is_one_sense.sql` for the 45 pairs that were one sense; the rest of the class is closed as not-a-defect.** Measured on the live corpus the class is 832 groups (2 were already dissolved by the earlier rulings) and it is three different things, recorded per row in `measured_verdict` + `measured_identity` (how many languages answer identically) + `owner_ruling`: **628 `split-product`** — the duplicated definition is the split the owner approved (V1_0_33/35/36 copy a definition, they do not duplicate a sense); **159 `distinct-senses`** — one definition prose, answers disjoint in every language, i.e. the source's own polysemy (`co` = *which* and = *who*), kept apart and re-worded as a separate drafted effort (see the next row; **batch 1 done, 17 of its 33 definitions applied by `V1_0_51`**); **45 `near-pair`** — answers byte-identical in ≥1 language while only one language words the same synonym differently (`knieć błotna` / `kaczeniec błotny`): one sense stated twice, merged by V1_0_50 into 37 pairs. The evidence that decides is the answer rows, never the definition prose — 0 groups are identical in all four languages (that class closed with V1_0_34) |
| `audit/rewording-batch-01.csv` | 33 rows (16 groups) | The first batch of the re-wording the 159 `distinct-senses` groups need: one row per sense, with the definition as drafted from **that sense's own answers and example sentences** (`draft_definition_pl`), what it was drafted from (`grounded_in_evidence`), what drafting found in the source material (`finding_for_the_owner`), and the owner's ruling. `applied_definition_pl` holds the sentence V1_0_51 wrote, byte-for-byte as the corpus now states it — 17 rows, and where the applied sentence differs from the draft the ruling column says why (a Ukrainian or Kashubian gloss dropped out of a Polish definition, a clause the sense's own answers do not support). 16 rows have no applied text: 4 register-only pairs held for a later pass, and the rest are held because the finding about their material is the open question. Two findings closed as **not defects after measuring**: `kluta`'s „contradictory“ example is in the feminine, matching the feminine sense it stands on and the entry's own paradigm; `reno`'s sentence on two senses is the corpus's convention — 696 of its 34 792 distinct example sentences illustrate more than one sense (2 725 rows, worst case 776), because a sentence is attached to every word it contains |
| `audit/rewording-batch-02.csv` | 33 rows (16 units) | The second batch, **ruled and partly applied 2026-12-31 by `V1_0_52__the_second_batch_states_what_each_of_these_senses_means.sql`** — the owner kept 15 sentences (they describe their sense) and applied 11 of the 16 drafts; 5 held as near-duplicates — chosen by attestation, and keyed by *sense*, not by article: 20 of the remaining polysemy sets are carried by more than one headword (`darmò`/`darmôk`/`za darmôka` = one pair of senses; `nôrząd`/`òrgan`; `doniczëzna`/`nidoczëzna`), so one re-wording serves several articles. Per row: the current sentence as production states it byte-for-byte (verified 33/33), a verdict — **keep** (15: the shared sentence describes this sense correctly, so it stays), **re-word** (16 drafts, e.g. `bëniel` youth vs bachelor/suitor, `lësati` reddish colour vs red-haired, `drãdżi` hard to endure vs dotkliwy/painful, `żups!` a thud vs a splash, `szczëpka` a handful vs a pinch, `richtich` adv. duly/actually/suitably — the adverb mirror of the ruled adjective set), **merge candidate** (2, plus more flagged in the findings) — with the evidence each draft is written from and what drafting found: answers sitting on the wrong sense (`dba` carries `Satz (Grammatik)` / `sentence (grammar)` / `речення (грам.)` while its own definition and all three examples are about a belief — a `zdanie` impostor), answers copied between unrelated entries (one byte-identical block stands on exactly 2 senses, `łapica` 2788 and `szczëpka` 40271), a physics gloss with no attestation (`sztót` `Drehmoment`), an example on the wrong sense (`nôrząd`'s plant-organs question), and answers belonging to a sibling sense (`darmò`'s `vergeblich`/`in vain` vs the corpus's own `daremnie` sense) |
| `audit/rewording-batch-03.csv` | 34 rows (16 units) | **Drafted 2026-12-31 from live 1.0.53, approved by the owner as presented and applied the same day by `V1_0_54__rewording_batch_three_states_what_each_of_these_senses_means.sql` (28 definitions re-worded, 3 kept, 3 held; the `owner_ruling` column records each).** The pool was re-measured before drafting, and the earlier figure was wrong for this purpose: 732 groups counted the `split-product` groups the class-3 sheet already ruled to keep apart, and counted one sense-set once per headword. Keyed by **sense set** and filtered by the class-3 verdicts, the open pool at 1.0.53 is **93 sets / 194 senses** (291 senses were named by the `distinct-senses` rows; 18 have since been merged away by `V1_0_50`/`V1_0_53`, 66 were drafted in batches 1–2); **76 sets are attested by example sentences, 17 are not — and the owner ruled those 17 are skipped for now**, definition prose alone being no basis to re-word a sense. These 16 units are the top of the attested pool by evidence. Drafting also found the class-2 shape inside six senses — one sense whose own answer rows state a second meaning with no definition and no attestation (`méster` champion on the craft sense, `co` `gdy` and `że` together, `miesączka` `okres/era`, `przëbór` the rise of water, `tatk` `Dachpappe`/`Gesicht` for `papa`, `co` `to, co` for `ile`); each is recorded in `finding_for_the_owner` and needs its own ruling, not a definition edit — and after `V1_0_54` the migration itself asserts that **exactly two** definition wordings are still stated by two senses of this batch, the two pairs held for the register-only class (`tatk` 10487/40316, `òbleczënk` 8261/43226), which is where those two belong rather than here  Per verdict: 3 keeps are senses whose own sentence is accurate (`miesączka` 26684 the process, `tatk` 10487 daddy, `òbleczënk` 8261 clothes) — the defect was only that a *different* sense carried the same text — and 3 holds are rulings, not gaps: `òbleczënk` 43226 and `tatk` 40316 go to the register-only class, `sztócëk` 38851 to the merge question (its only sentence would sit on the other sense as well). **8 of the 16 units are among the 71 tier-3 near-duplicate pairs and are decided per pair here**, as D31 ruled: 7 judged genuinely distinct (`który` vs `kto`, `kurz` vs `pył`, `tłum` vs `rzesza`, the process vs having it, a trade vs a competition, `przybór` vs `sprzęt`, views vs things), 1 recommended for a merge |
| `audit/near-duplicate-pairs.csv` | 90 pairs | **Measured 2026-12-31 on live 1.0.52 and ruled the same day: tier 2 merged by `V1_0_53__the_same_sense_answered_twice_with_a_different_qualifier_is_one_sense.sql` (19 pairs, the `owner_ruling` column records each destination); tier 3 left to the re-wording batches, where each pair is read against its own material.** Two senses of one entry share their definition prose and their answer rows are the same meaning worded differently. Excluding every group the `duplicate-definition-senses` sheet already ruled (split-products, near-pairs, gone) leaves 138 pairs; **tier 1 — answer sets byte-identical in some language: 0** (V1_0_50 closed that tier completely); **tier 2 — identical once parenthetical qualifiers are stripped: 19**; **tier 3 — sharing a gloss in 1/2/3/4 languages without being identical: 13 / 27 / 45 / 5, 71 in total**, i.e. 90 of the 138. Six are exactly the pairs the batch-2 sheet flagged while drafting (`darmò`/`darmôk` `darmo` vs `bezpłatnie`, `rozmiec` `potrafić` vs `umieć`, `tuńce` `potańcówka` vs `zabawa taneczna`, `snôżo`, `doniczëzna`, `naszińc`). Per pair: the languages, both sides' Polish glosses, and the shared sentence  **Re-measured after `V1_0_53`: tier 2 is empty** among the groups the class-3 sheet left open, and the 71 tier-3 pairs stand — the pool the re-wording batches work through. Six pairs still have the tier-2 shape *inside* groups that sheet ruled `split-product`, and they are right to stay apart: `òpòsladë` `w tyle` vs `zewsladë` `z tyłu`, `niebëlnictwò` `niecność` vs `niegodziwość` — the bracketed English coincides over Polish words that do not. The boundary measured from both sides. |

## The full restore point

`kas-adam-2026-12-31-at-1.0.42.sql.xz` — kept here **temporarily**, so that the state the run
produced is readable without access to adam-server. It is the whole database: schema, data and
`flyway_schema_history`, so it restores at 1.0.42 without replaying any migration.

| | |
|---|---|
| made | 2026-12-31, on adam-server, from the live `kas-db` container (postgres 14.5) |
| command | `docker exec kas-db pg_dump -U kas -d kas \| xz -9e` |
| size | 9 484 064 B compressed → 63 678 469 B of plain SQL |
| sha256 | `fa780cdd9169ac8fc476ea94f802cc9b50541378c405173eb4de5bd4cd361fd7` |
| state it holds | Flyway 1.0.42 · 44 139 senses · 35 948 articles · 46 379 links · 238 785 word forms · gloss rows pl 48 351 / en 46 144 / uk 44 877 / de 45 364 |

### It was restored, not just written

The archive was loaded into a scratch database and compared with the live corpus before being kept:

- `xz -t` clean; transferred to the workstation with sha256 verified identical.
- Row counts identical for all 14 tables (`sense`, `kashubian_entry`, `meaning`, `word_form`,
  `translation`, `localized_text`, `example`, `idiom`, `proverb`, `quote`, `synonym`, `other`,
  `event`, `flyway_schema_history`).
- Content identical, not just countable: `md5(string_agg(t::text order by t::text))` equal for
  `sense`, `kashubian_entry`, `meaning`, `translation`, `localized_text`, `word_form`.
- The restored copy passes the invariants on its own: every sense has en+uk+de and a definition,
  positions dense and unique, no gloss row with an unclosed parenthesis (V1_0_27/V1_0_42).

### Restoring it

```bash
# any empty target database; the dump carries its own CREATE ROLE/SCHEMA statements
xz -dc kas-adam-2026-12-31-at-1.0.42.sql.xz | psql -U postgres -d kas_look
# or with the same container the corpus lives in
createdb kas_look && xz -dc kas-adam-2026-12-31-at-1.0.42.sql.xz | docker exec -i kas-db psql -U kas -d kas_look
```

Plain SQL, so no `pg_restore` and no `--disable-triggers` needed: the dump defers the circular
foreign keys on `sense`/`kashubian_entry` itself.

### Other formats of the same bytes

The same dump exists on **adam-server** as `/home/aiagent/work/kas-adam-2026-12-31-at-1.0.42.*`:
`.sql.gz` (14 474 529 B), `.zip` (14 474 672 B) and `-Fc9.dump` (14 525 337 B, `pg_restore` form),
with `SHA256SUMS` beside them. Those also sit next to the per-migration rollback dumps
`kas-pre-v1031 … v1042-*.sql.gz`; the run's ledger and those hashes are in
`../../tools/mt/audit-run-033-042.md`.

### Removing it again

This file is a snapshot, not a source. When it is no longer needed, `git rm db/kas-adam-2026-12-31-at-1.0.42.sql.xz`
removes it from the work tree; the bytes stay in history (~9 MiB) unless the history is rewritten.
