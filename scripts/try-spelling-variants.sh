#!/usr/bin/env bash
# Rebuilds a scratch copy of the analysis corpus and runs the two vocabulary/data migrations of
# P8 against it, so their loudness block is read from real data rather than asserted in a comment.
# Not part of the build: Flyway runs these migrations itself on any schema; this is the measure.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MIGRATIONS="$REPO_ROOT/kashubian/modules/persistence/impl/src/main/resources/db/migration"
SOURCE_DB="${1:-kas_p3}"
SCRATCH="${2:-kas_p8}"

psql_in() { docker exec -i kas-db psql -U kas "$@"; }

psql_in -d postgres -q -Atc "drop database if exists $SCRATCH;" >/dev/null
psql_in -d postgres -q -Atc "create database $SCRATCH owner kas;"
docker exec kas-db pg_dump -U kas -d "$SOURCE_DB" | psql_in -d "$SCRATCH" -q -v ON_ERROR_STOP=1 >/dev/null
echo "$SOURCE_DB copied into $SCRATCH"

# The list of what is about to move, written from the state before it moves: same standing as the
# other review lists in ../db (sense-merge-candidates.csv and the rest) — what a migration removes
# has to be readable afterwards.
OUT_DIR="${OUT_DIR:-$REPO_ROOT/../db}"
mkdir -p "$OUT_DIR"
{
  echo '# what V1_0_24__spelling_variants_stop_being_prose.sql deletes from `other`, read from the'
  echo '# corpus before it is migrated: the note rows named here are the fact as prose, and they'
  echo '# do not exist afterwards. Which article each spelling moved onto is that migration'
  echo "# choice; read it back with: select * from word_form where slot like 'variant.%'."
  echo 'normalized_word|other_id|from_entry_id|from_word|note_that_was_the_fact|to_entry_id|to_word'
  psql_in -d "$SOURCE_DB" -At -F '|' <<SQL
select a.normalized_word, o.id, a.id, a.word,
       coalesce((select string_agg(lt.content, ' / ')
                 from localized_text lt
                 where lt.owner_table = 'other' and lt.owner_id = o.id), ''),
       b.id, b.word
from other o
         join kashubian_entry a on a.id = o.kashubian_entry_id
         join kashubian_entry b on b.id = o.other_id
where a.normalized_word = b.normalized_word and a.id <> b.id and a.word <> b.word
order by a.normalized_word, a.id;
SQL
} > "$OUT_DIR/spelling-variants-moved.csv"
echo "wrote $OUT_DIR/spelling-variants-moved.csv ($(( $(grep -vc '^#' "$OUT_DIR/spelling-variants-moved.csv") - 1 )) deleted rows plus its header)"

for file in V1_0_23__variant_spelling_vocabulary.sql V1_0_24__spelling_variants_stop_being_prose.sql; do
  echo "--- $file"
  psql_in -d "$SCRATCH" -v ON_ERROR_STOP=1 < "$MIGRATIONS/$file" | grep -E '^(NOTICE|ERROR|INSERT|DELETE)' || true
done

echo "--- the state after"
psql_in -d "$SCRATCH" -At <<'SQL'
select 'variant rows: ' || count(*) from word_form where slot like 'variant.%';
select 'other rows: ' || count(*) from other;
select 'pairs still said as a see-also: ' || count(*)
from other o join kashubian_entry a on a.id=o.kashubian_entry_id join kashubian_entry b on b.id=o.other_id
where a.normalized_word=b.normalized_word and a.id<>b.id and a.word <> b.word;
select 'host article ' || e.id || ' (' || e.word || ') states ' || wf.slot || ': ' || wf.form
from word_form wf join kashubian_entry e on e.id = wf.kashubian_entry_id
where wf.slot like 'variant.%' order by e.id;
SQL
