#!/usr/bin/env bash
# Measures the sense-merge keys and emits the two review lists SENSE_PLAN.md P2 leaves to the
# editor (D2 tier 2, D6). The lists go next to the corpus dump, like the homograph lists of
# HOMOGRAPH_PLAN §5:
#
#   ../db/sense-merge-candidates.csv   every group of senses that shares one definition text
#                                      verbatim, with the sense's entry, POS, translation and
#                                      etymology beside it. Run after the merge this is the
#                                      editor's queue (D2 tier 2: `translation-differs`,
#                                      `pos-differs`, and the `same-entry` / `class-label` shapes);
#                                      run before it, the same query adds the groups the merge takes
#                                      (`merged-by-tier-1`, with the sense that stays) and so is the
#                                      audit of what it decided
#   ../db/sense-empty-definitions.csv  the senses whose definition text is empty, with the entry's
#                                      note and translation beside them: the editor needs the
#                                      context a definition would have carried
#
# The file in `../db` is the one the editor works from, so it is generated from the **merged**
# corpus; the pre-merge audit of the groups the merge took is the same mode against an unmerged
# copy, with `OUT_DIR` pointed somewhere else so the two cannot be confused.
#
#   scripts/sense-review.sh [--keys | --candidates | --empties | --all] [connection-string]
#   scripts/sense-review.sh                                  # default: --all
#   default connection: postgresql://kas:kas@localhost:5555/kas_prod   (a copy of the dump)
#
# `--keys` prints the table `V1_0_19__sense_merge.sql`'s header quotes: how many groups each key
# finds, in ascending strength (definition text; + normalized_polish; + part of speech).
#
# Output format is the homograph lists': `|`-separated, no quoting, no header line, one row per
# record; text columns have their newlines and pipes replaced. The columns are:
#
#   sense-merge-candidates.csv  senses in the group | why the tier-1 key does or does not take it
#                               (`merged-by-tier-1`, `translation-differs`, `pos-differs`) | the
#                               sense that stays | definition | sense id | entry id | word |
#                               homograph number | part of speech | translation | etymology |
#                               entries linking the sense | flags (`class-label`,
#                               `multi-linked-sense`, `same-entry`)
#   sense-empty-definitions.csv sense id | entry id | word | homograph number | part of speech |
#                               its word forms | entries linking it | the entry's note | translation
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# OUT_DIR can be pointed elsewhere to keep a second copy: the pre-merge audit of the merged groups
# and the post-merge editor's queue are the same query against two states of the corpus.
OUT_DIR="${OUT_DIR:-$REPO_ROOT/../db}"
PSQL_OPTS=(-X -q -v ON_ERROR_STOP=1 --no-align -t -F '|')

command="all"
dsn=""
for arg in "$@"; do
    case "$arg" in
        --keys|--candidates|--empties|--all) command="${arg#--}" ;;
        *) dsn="$arg" ;;
    esac
done
dsn="${dsn:-postgresql://kas:kas@localhost:5555/kas_prod}"

# The corpus lives in the `kas-db` container and this workstation may have no client binary, so the
# same query runs either way: through a host psql when there is one, through the container's when
# there is not. `kas-db` is the name docker-compose gives it (see kashubian/docker-compose.yml).
run_psql() {
    local extra=() db
    if [[ -n "${1:-}" ]]; then extra=(-F "$1"); fi
    if command -v psql >/dev/null 2>&1; then
        psql "${PSQL_OPTS[@]}" "${extra[@]}" "$dsn"
    else
        db="${dsn##*/}"
        db="${db%%\?*}"
        docker exec -i kas-db psql "${PSQL_OPTS[@]}" "${extra[@]}" -U kas -d "$db"
    fi
}

# The query works in either state of the corpus, so instead of demanding a version, the script says
# which list it is writing: `V1_0_19` leaves a unique index on the synonym pair, and that is what
# says whether the merge has run - a Flyway version number only says what was *meant* to be applied.
corpus_state() {
    local count
    count=$(run_psql <<'SQL' 2>/dev/null || true
select count(*) from pg_indexes where indexname = 'synonym_sense_id_synonym_id_unique_index';
SQL
)
    if [[ "${count//[^0-9]/}" == "0" || -z "${count//[^0-9]/}" ]]; then
        echo unmerged
    else
        echo merged
    fi
}

note_corpus_state() {
    if [[ "$(corpus_state)" == "unmerged" ]]; then
        echo "$dsn is a corpus before V1_0_19: the same query there lists the groups the merge" \
             "takes as merged-by-tier-1, which is the audit, not the editor's queue." >&2
        echo "Write the audit copy with OUT_DIR=\"$REPO_ROOT/../db/audit\" $0 --candidates $dsn" >&2
    fi
}

# The empty-definition list reads `sense`-owned definitions, which V1_0_18 is what introduces.
require_sense_owner() {
    local count
    count=$(run_psql <<'SQL' 2>/dev/null || true
select count(*) from localized_text where owner_table = 'sense';
SQL
)
    if [[ "${count//[^0-9]/}" == "0" ]]; then
        echo "$dsn has no sense-owned definitions - it is older than V1_0_18" >&2
        exit 1
    fi
}

# The key of the merge, in the shape V1_0_19__sense_merge.sql computes it: the verbatim `pl`
# definition text, the part of speech of the entry the sense is linked from, and the
# `normalized_polish` of its translation. `clean` is what the merge accepts: a sense with one
# definition row, one part of speech and one translation row, none of them blank - the key cannot
# say what a sense with two of anything means, so the merge says nothing about it. The only senses
# the guards drop are the ones whose definition text is empty.
#
# Temp tables rather than one query with CTEs: the key is then computed once, and the list queries
# below read a materialized 44k-row table instead of re-deriving it per reference.
key_tables_sql() {
    cat <<'SQL'
create temp table sense_key as
select s.id                                          as sense_id,
       coalesce(dt.def, '')                          as def,
       coalesce(dt.definition_rows, 0)               as definition_rows,
       coalesce(po.poss, 0)                          as poss,
       coalesce(po.pos, '')                          as pos,
       coalesce(tr.translation_rows, 0)              as translation_rows,
       coalesce(tr.norm_pol, '')                     as norm_pol,
       coalesce(tr.polish, '')                       as polish,
       s.origin
  from sense s
  left join (
        select owner_id,
               min(content) filter (where language = 'pl') as def,
               count(*) filter (where language = 'pl')     as definition_rows
          from localized_text
         where owner_table = 'sense' and field = 'definition'
         group by owner_id
  ) dt on dt.owner_id = s.id
  left join (
        select m.sense_id,
               count(distinct coalesce(ke.part_of_speech, '')) as poss,
               min(coalesce(ke.part_of_speech, ''))            as pos
          from meaning m
          join kashubian_entry ke on ke.id = m.entry_id
         group by m.sense_id
  ) po on po.sense_id = s.id
  left join (
        select sense_id,
               count(*)              as translation_rows,
               min(normalized_polish) as norm_pol,
               min(polish)            as polish
          from translation
         group by sense_id
  ) tr on tr.sense_id = s.id;

create temp table clean as
select * from sense_key
 where coalesce(btrim(def), '') <> ''
   and definition_rows = 1 and poss = 1 and translation_rows = 1;
create index on clean (def, pos, norm_pol);

-- key_members > 1 is what the tier-1 key takes, and keeper is the sense it keeps: the earliest id,
-- because a sense id is what a client and the event log hold
create temp table keyed as
select *,
       count(*)      over (partition by def, pos, norm_pol) as key_members,
       min(sense_id) over (partition by def, pos, norm_pol) as keeper
  from clean;

-- one definition text used by two or more senses; norms/poss say how many different translations
-- and parts of speech the group holds, which is why the key does or does not reach it
create temp table grouped as
select def,
       count(*)                 as senses,
       count(distinct norm_pol) as norms,
       count(distinct pos)      as poss
  from keyed
 group by def
having count(*) > 1;

-- one row per (sense, link): a sense two words link appears twice, because the editor decides per
-- word; senses_of_this_word is the 187 within-entry pairs
create temp table sense_links as
select k.def, k.sense_id, m.entry_id,
       count(*) over (partition by k.sense_id) as links
  from keyed k
  join meaning m on m.sense_id = k.sense_id;

create temp table same_entry as
select def, entry_id, count(distinct sense_id) as senses_of_this_word
  from sense_links
 group by def, entry_id;
SQL
}

keys_query() {
    cat <<SQL
$(key_tables_sql)
select 'A. definition text only' as key, count(*) as groups, sum(n) as senses, sum(n) - count(*) as copies
  from (select def, count(*) as n from sense_key where coalesce(btrim(def), '') <> ''
         group by def having count(*) > 1) a
union all
select 'B. + normalized_polish', count(*), sum(n), sum(n) - count(*)
  from (select def, norm_pol, count(*) as n from sense_key where coalesce(btrim(def), '') <> ''
         group by def, norm_pol having count(*) > 1) b
union all
select 'C. + part of speech (the tier-1 key the merge applies)', count(*), sum(n), sum(n) - count(*)
  from (select def, norm_pol, pos, count(*) as n from clean
         group by def, norm_pol, pos having count(*) > 1) c
union all
select 'senses the guards drop (blank definition text)', count(*), count(*), 0
  from sense_key where not (coalesce(btrim(def), '') <> ''
                            and definition_rows = 1 and poss = 1 and translation_rows = 1)
 order by 1;
SQL
}

candidates_query() {
    cat <<SQL
$(key_tables_sql)
select g.senses::text,
       case when k.key_members > 1 then 'merged-by-tier-1'
            when g.norms > 1 then 'translation-differs'
            else 'pos-differs'
       end,
       k.keeper::text,
       replace(replace(k.def, E'\n', ' '), '|', '/'),
       k.sense_id::text,
       sl.entry_id::text,
       coalesce(ke.word, ''),
       coalesce(ke.homograph_number::text, ''),
       k.pos,
       replace(k.polish, '|', '/'),
       replace(replace(coalesce(k.origin, ''), E'\n', ' '), '|', '/'),
       sl.links::text,
       concat_ws(';',
           case when k.def in ('Imię męskie.', 'Imię żeńskie.') then 'class-label' end,
           case when sl.links > 1 then 'multi-linked-sense' end,
           case when se.senses_of_this_word > 1 then 'same-entry' end)
  from keyed k
  join grouped g on g.def = k.def
  join sense_links sl on sl.sense_id = k.sense_id
  join same_entry se on se.def = k.def and se.entry_id = sl.entry_id
  left join kashubian_entry ke on ke.id = sl.entry_id
 order by 1 desc, 4, 5, 6;
SQL
}

# An empty definition is not a meaning. The sense exists because an entry links it, and the note of
# that entry is the only thing left saying why - hence the note, the forms and the translation here.
empties_query() {
    cat <<'SQL'
with blank as (
    select s.id as sense_id,
           (select lt.content
              from localized_text lt
             where lt.owner_table = 'sense' and lt.owner_id = s.id
               and lt.field = 'definition' and lt.language = 'pl'
             limit 1) as def
      from sense s
), one_link as (
    select b.sense_id,
           (select m.entry_id from meaning m where m.sense_id = b.sense_id limit 1) as entry_id,
           (select count(*)     from meaning m where m.sense_id = b.sense_id)       as links
      from blank b
     where coalesce(btrim(b.def), '') = ''
)
select o.sense_id::text,
       coalesce(o.entry_id::text, ''),
       coalesce((select ke.word from kashubian_entry ke where ke.id = o.entry_id), ''),
       coalesce((select ke.homograph_number::text from kashubian_entry ke where ke.id = o.entry_id), ''),
       coalesce((select ke.part_of_speech from kashubian_entry ke where ke.id = o.entry_id), ''),
       coalesce((select string_agg(wf.slot || '=' || wf.form, ' ')
                   from word_form wf where wf.kashubian_entry_id = o.entry_id), ''),
       o.links::text,
       replace(replace(coalesce((select lt.content from localized_text lt
                                  where lt.owner_table = 'kashubian_entry'
                                    and lt.field = 'note'
                                    and lt.owner_id = o.entry_id
                                  limit 1), ''), E'\n', ' '), '|', '/'),
       replace(coalesce((select t.polish from translation t where t.sense_id = o.sense_id), ''), '|', '/')
  from one_link o
 order by 3;
SQL
}

generate() { # $1 = file, $2 = query function
    local file="$OUT_DIR/$1"
    mkdir -p "$OUT_DIR"
    "$2" | run_psql > "$file"
    printf '%s: %s rows\n' "$file" "$(wc -l < "$file")"
}

main() {
    case "$command" in
        keys)
            keys_query | run_psql $'\t'
            ;;
        candidates)
            note_corpus_state
            generate sense-merge-candidates.csv candidates_query
            ;;
        empties)
            require_sense_owner
            generate sense-empty-definitions.csv empties_query
            ;;
        all)
            "$0" --keys "$dsn"
            "$0" --candidates "$dsn"
            "$0" --empties "$dsn"
            ;;
    esac
}

main
