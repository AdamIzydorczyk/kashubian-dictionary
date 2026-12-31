# db/ — corpus artifacts the schema work rests on

Three kinds of file live here, and none of them is application data: they are records of the data.

| file | what it is |
|---|---|
| `gloss-rows-rejoined.csv` | the 52 gloss rows V1_0_27 joined back together, and the 22 sibling rows it left for a human (column 9) |
| `sense-merge-by-word-set.csv` | the word-set test behind the merge decisions (D9/D10) |
| `kas-adam-2026-12-31-at-1.0.42.sql.xz` | **full restore point of the corpus** at the end of the migration run V1_0_33 … V1_0_42 |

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
