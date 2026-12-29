# Plan: make the event log trustworthy — atomic recording, versioned contracts, real recovery

> **Status: complete (2026-12-29).** P1 `80595d9`, P2 `b9327a0`, P3 `efc60b1`,
> P4 `303d197`, P5 = this commit; final gate 43/43 green (29 baseline + 14 added by the
> phases), `checkContractBoundary` passing. One recorded deviation: P4 expresses "never
> serialize the audit" as `@JsonProperty(access = WRITE_ONLY)`, not `@JsonIgnore` — a
> property the event class requires in its constructor cannot be missing on read either.

> Follow-up to the event-mechanism review (2026-12-29). The review is the issue list;
> this plan fixes all of it. Numbered issues (R1–R12) refer to the review findings as
> delivered in the review of `TransactionEventListener` / `KashubianEntryEventStore` /
> `SeedKashubianEntries`.

Rules of engagement (same as the refactor plan): every phase ends with the full gate
green — `DB_URL=jdbc:postgresql://localhost:5555/kas DB_USER=kas DB_PASSWORD=kas ./gradlew clean build bootJar`,
`checkContractBoundary` passing, all specs green (29 baseline **plus** every spec added by
a phase) — and is committed. The REST/GraphQL contracts and the seed behaviour stay frozen;
the *event table format* deliberately changes in P2 (with a recorded migration stance).

## 0. The findings this plan covers

| # | Finding (review) | Fixed in |
|---|---|---|
| R1 | Replay breaks on `UPDATE_ENTRY`: request-scope validators (`NotInUpdatedEntryBases` etc.) need `HttpServletRequest`, absent at startup | P3 |
| R2 | Replay assumes ids reproduce from fresh sequences; any rolled-back write misaligns them later (`@EntryExists` fails) | P2+P3 |
| R3 | The event mechanism has zero test coverage | P1–P4 (specs per phase) |
| R4 | The append is best-effort (`AFTER_COMMIT` + `REQUIRES_NEW` + `@Async`, errors swallowed) while being the only recovery path | P1 |
| R5 | Replay re-records every replayed operation: log grows N→2N→4N per recovery | P3 |
| R6 | Event order ≠ commit order (ids taken on async post-commit threads; `invoked_at` = request start) | P1 |
| R7 | Unknown event types are silently skipped by the replay `if`-chain | P3 |
| R8 | Payloads are unversioned snapshots of current DTO shapes; breaks exactly when recovery is needed | P2 |
| R9 | Audit data duplicated (columns + inside payload) | P4 |
| R10 | Sound bytes in jsonb — accepted trade-off, must be documented | P4 (docs only) |
| R11 | `fallbackExecution=false`: a write path without a transaction silently records nothing | P1 (now impossible) + P4 (documented contract) |
| R12 | `invoked_by`/`invoked_at` nullable though always filled | P2 (migration) |

## 1. Decisions (defaults are the recommendation; decide before implementing)

* **D1 — where the event is recorded.** *Same transaction as the write* — a plain
  transactional outbox, trivially valid because the event table is in the same database:
  `TransactionEventListener` loses `@Async` and `@Transactional(REQUIRES_NEW)`, and its
  `@TransactionalEventListener` moves to `phase = BEFORE_COMMIT` so the insert joins the
  write transaction. Rejected: recording inside the commands (the event log records
  REST-level operations with their exact payloads — the controller owns those), and
  keeping the async after-commit append (silently loses events, R4/R6).
* **D2 — event contract versioning.** A new `event_version integer not null` column
  (existing rows get `1` via default in the migration) plus `eventVersion(): Int` on
  `KashubianEntryApplicationEvent`; the sink stamps the column. **Version 2** extends
  `CreateEntryEvent` with the ids the write produced (`entryId`, `meaningIds`) — the
  event log records what it created, which is what recovery needs (R2). Events become
  v2 in place; v1 payloads are never re-parseable into v2 shapes.
* **D3 — legacy v1 log.** Replay supports v2 only and fails on a v1 row with a clear
  message ("legacy event log — recreate from seed or replay manually"). Accepted because
  the meaningful data is reproducible from the seed; a v1 log is not worth a best-effort
  remap that may misalign ids anyway.
* **D4 — the replay path.** A dedicated `ReplayEntryLog` use case (in `entry.impl`),
  *not* the REST controller: it maps each event to the commands (`KashubianEntryMapper.toDraft`
  + `DraftNormalization` + Creator/Updater/Remover/sound commands) with the audit from the
  `invoked_by`/`invoked_at` columns. It publishes no events (kills R5), runs no
  Bean-Validation (the log is the trusted source — recorded data was valid at record time;
  kills R1), and throws on unknown event types/versions (kills R7).
* **D5 — deterministic ids in recovery.** v2 `CREATE_ENTRY` events carry the generated ids;
  the store port grows a restore-shaped create (`createEntry(draft, audit, entryId,
  meaningIds)` on `KashubianEntryStore` — the jOOQ adapter inserts explicit ids and skips
  `nextval`); after replay, every used sequence is `setval`-ed past the highest used id.
  Recovery no longer assumes anything about original sequence consumption (R2).
* **D6 — replay failures are loud.** Any problem aborts the `ApplicationRunner` (container
  fails to start) instead of leaving partial data that the next start silently accepts.

## 2. Phases

* **P1 — atomic, synchronous recording** (R4, R6, R3-part, guards R11).
  * `TransactionEventListener`: drop `@Async` and `@Transactional(REQUIRES_NEW)`;
    `@TransactionalEventListener(phase = BEFORE_COMMIT)` — the append commits or rolls
    back with the write, and event ids are taken in commit order inside it.
  * If `@Async` has no other use (verify by grep), delete `AsyncConfig` too.
  * Specs: after every write kind returns, its `event` row already exists (no waiting —
    this was a race before); a rolled-back write records nothing; an event that cannot be
    inserted rolls the write back (probe listener).
* **P2 — event contract v2 + event schema** (R8, R12, R2-part).
  * Migration `V1_0_6__event_version.sql`: add `event_version` (default 1 for old rows),
    make `invoked_by`/`invoked_at` `not null`; regenerate jOOQ (`generateJooq` is the
    schema check).
  * `eventVersion(): Int` on the event interface; the sink writes the column.
  * The controller runs the command first, then publishes — `CreateEntryEvent` v2
    includes the produced `entryId`/`meaningIds` (still inside the same transaction).
  * Specs: a create's event carries the same ids the response returned and
    `event_version = 2`; old rows stay readable as version 1 (the store returns the column
    in `EventRecord`).
* **P3 — real recovery: `ReplayEntryLog`** (R1, R2, R5, R7, R3-part).
  * Store port: the restore create from D5; `EventRecord` gains `eventVersion`.
  * `SeedKashubianEntries` keeps only the "seed vs replay" decision and delegates to
    `ReplayEntryLog`: version gate (D3), per-type handler → commands (D4), explicit-id
    creates, sequence `setval` at the end, hard failure on unknown type/version (D6).
  * Specs: record a scenario with cross-entry references + update + sound upload + delete,
    then wipe entries **and sequences**, run replay, and assert the state is identical
    (via the read models) and `countEvents()` did not grow; a v1 row or unknown type
    aborts replay with a clear error; a mid-replay failure leaves startup failed (loud).
* **P4 — payload hygiene** (R9, R10, R11-doc).
  * `auditingInformation` stops being serialized into the payload (`@JsonIgnore` on the
    interface property) — the columns carry it, and replay already reads the columns.
    Recorded v2 rows that contain it are simply ignored on read.
  * Document the accepted trade-offs (sound bytes in jsonb under the 512 KB upload cap;
    `fallbackExecution=false` contract: every write path must run in a transaction —
    the spec from P1 pins this).
* **P5 — docs and skills.** The backend-architecture skill gains an "event log" section
  (same-transaction outbox, v2 contract, replay semantics and its loud-failure rule);
  README stack notes; this plan marked complete.

## 3. Explicit non-goals

* No outbox table / polling worker / external event bus — the consumer is in-process and
  same-DB, the outbox is the `event` table itself.
* No event compaction/snapshotting (the log is replayed whole; at this scale that is fine,
  P3 removes the exponential growth that made it not-fine).
* No retro-fitting v1 payloads into v2 semantics (D3).
