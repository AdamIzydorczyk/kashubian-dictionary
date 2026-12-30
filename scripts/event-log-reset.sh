#!/usr/bin/env bash
# D10 of SENSE_PLAN.md: the deploy step that begins recording event contract v5.
#
# The `event` table of a production that has never been recreated holds rows the current build
# cannot replay — every one of them of an event contract it refuses (EVENT_LOG_PLAN.md D3), audit
# rather than recovery. D10 archives them and starts the log clean, so that "the log is the
# recovery path" is true from here on instead of mostly true.
#
#   scripts/event-log-reset.sh [--apply] [connection-string]
#   scripts/event-log-reset.sh                    # dry run: reports, changes nothing
#   scripts/event-log-reset.sh --apply            # dumps, verifies the dump, truncates
#   default connection: postgresql://kas:kas@localhost:5555/kas
#
# What it does with `--apply`, in the order D10 states it:
#   1. `pg_dump -t public.event` into `$OUT_DIR` (default `/home/aiagent/backups`, the directory
#      the server's own backups live in — set `OUT_DIR` if you are running this elsewhere; the
#      script says so loudly rather than writing somewhere surprising),
#   2. verifies the dump is not empty and holds the row count it counted first, and prints its
#      sha256 next to the count it archives,
#   3. `TRUNCATE "public"."event"` and `setval` its sequence back to 1, unanswered,
#   4. verifies the table is empty and the sequence is where a first insert starts.
#
# Without `--apply` nothing is written: the versions in the table are printed, because the answer
# to "what is in here" is the reason for the reset and belongs in the deploy log.
#
# Deliberately not offered: a v1→v5 mapping (there is none — those payloads predate meanings
# owning their definitions, let alone senses) and synthesizing v5 creates from the current state
# (it would invent authors and timestamps). The recovery story after this point is the seed, a
# dump of the database, and the v5 log from here.
set -euo pipefail

apply="no"
dsn=""
out_dir="${OUT_DIR:-/home/aiagent/backups}"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) apply="yes" ;;
        *) dsn="$1" ;;
    esac
    shift
done
dsn="${dsn:-postgresql://kas:kas@localhost:5555/kas}"

PSQL_OPTS=(-v ON_ERROR_STOP=1 -X -q -t -A)

# The corpus lives in the `kas-db` container and this workstation may have no client binaries, so
# the same statement runs either way: through a host client when there is one, through the
# container's when there is not. `kas-db` is the name docker-compose gives it.
database="${dsn##*/}"
database="${database%%\?*}"
run_psql() {
    if command -v psql >/dev/null 2>&1; then
        psql "${PSQL_OPTS[@]}" "$dsn"
    else
        docker exec -i kas-db psql "${PSQL_OPTS[@]}" -U kas -d "$database"
    fi
}
run_pg_dump() {
    if command -v pg_dump >/dev/null 2>&1; then
        pg_dump -d "$dsn" -t public.event --data-only --no-owner --no-privileges
    else
        docker exec kas-db pg_dump -U kas -d "$database" -t public.event --data-only \
                --no-owner --no-privileges
    fi
}

table_exists=$(run_psql <<'SQL'
select count(*) from pg_tables where schemaname = 'public' and tablename = 'event';
SQL
)
if [[ "${table_exists//[^0-9]/}" != "1" ]]; then
    echo "refusing: this database has no public.event table - the migrations have not run" >&2
    exit 1
fi

rows=$(run_psql <<'SQL'
select count(*) from public.event;
SQL
)
rows="${rows//[^0-9]/}"
echo "public.event holds $rows rows"
if [[ "$rows" == "0" ]]; then
    echo "nothing to archive: the log is already empty, and a v5 log is what this build writes"
    exit 0
fi

echo "event contract versions in it:"
run_psql <<'SQL'
select coalesce(event_version::text, '(no version column value)') || ' -> ' || count(*)::text || ' rows, '
       || min(invoked_at)::date::text || ' .. ' || max(invoked_at)::date::text
  from public.event
 group by event_version
 order by event_version nulls first;
SQL

if [[ "$apply" != "yes" ]]; then
    echo
    echo "dry run: nothing written. With --apply this dumps public.event to $out_dir,"
    echo "then truncates the table and resets its sequence."
    exit 0
fi

if [[ ! -d "$out_dir" || ! -w "$out_dir" ]]; then
    echo "refusing: $out_dir is not a writable directory - point OUT_DIR at one and rerun." >&2
    exit 1
fi

stamp=$(date +%Y-%m-%dT%H:%M:%S)
dump="$out_dir/event-before-v5-$stamp.sql"

echo
echo "dumping public.event -> $dump"
run_pg_dump > "$dump"

# pg_dump writes the rows as one COPY block, so the rows are the lines between its header and the
# terminating `\.`. Counting them is how the dump is checked against the count taken before it:
# an archive that lost rows would be worse than no archive at all.
dump_rows=$(sed -n '/^COPY public\.event/,/^\\\.$/p' "$dump" | sed '1d;$d' | wc -l)
if [[ ! -s "$dump" ]]; then
    echo "refusing to truncate: the dump is empty" >&2
    exit 1
fi
if [[ "${dump_rows//[^0-9]/}" != "$rows" ]]; then
    echo "refusing to truncate: the dump holds ${dump_rows//[^0-9]/} rows, the table holds $rows rows" >&2
    exit 1
fi
echo "dump verified: $rows rows, sha256 $(sha256sum "$dump" | cut -d' ' -f1)"

echo "truncating public.event and resetting its sequence"
# The sequence is named, not owned: V1_0_5__event.sql creates it beside the table and the store
# asks it for ids by name, so this names it too rather than asking which sequence a column
# "owns" - there is no such link here, and pg_get_serial_sequence would answer null.
run_psql >/dev/null <<'SQL'
truncate table public.event;
select setval('public.event_id_sequence', 1, false);
SQL

left=$(run_psql <<'SQL'
select count(*) from public.event;
SQL
)
next=$(run_psql <<'SQL'
select nextval('public.event_id_sequence');
SQL
)
if [[ "${left//[^0-9]/}" != "0" || "${next//[^0-9]/}" != "1" ]]; then
    echo "the reset did not land: $left rows left, the sequence answers $next" >&2
    exit 1
fi
echo "public.event is empty and its sequence starts at 1; the archived log is $dump"
