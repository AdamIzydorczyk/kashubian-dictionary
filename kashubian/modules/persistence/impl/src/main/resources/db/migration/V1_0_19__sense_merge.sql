-- the tier-1 merge: senses that are provably one meaning become one sense (SENSE_PLAN.md P2, D2, D3)
--
-- `V1_0_18__sense.sql` split the fact in two and left the copies alone: 44 759 senses carried
-- 41 316 distinct definition texts. The copies are not similar text, they are one sense written
-- down once per entry - so this migration merges the ones whose identity is provable mechanically
-- and touches nothing else.
--
-- The key (D2, tier 1) is: the verbatim `pl` definition text, **and** the same part of speech,
-- **and** the same `normalized_polish` translation. Measured on this corpus, counted in the shape
-- this file computes it (`scripts/sense-review.sh --keys` prints the same table):
--
--     A. definition text only                                  2 358 groups / 5 711 senses / 3 353 copies
--     B. definition + translation                                921 / 2 027 / 1 106
--     C. definition + translation + POS = the tier-1 key         914 / 2 009 / 1 095   <- merged here
--
-- The only senses the guards (one definition row, one POS, one translation row, non-blank text)
-- add to C are the 91 senses whose definition text is empty: an empty definition is not a meaning,
-- and those senses go to `../db/sense-empty-definitions.csv` for the editor instead.
--
-- Three corrections to the plan, all measured, all written into SENSE_PLAN.md rather than smoothed
-- over:
--
--   * §0's "1 599 groups / 919 core" is not what the key produces: the strongest reading of
--     "shares the same Polish translation" is row B above (921 groups), and with the POS condition
--     it is C (914). Nothing in this corpus gives 1 599 or 919; the CSV row 3 (A) is the only
--     number that does, and it says 2 358.
--   * D6 (class senses) is not applied. `Imię męskie.` is 273 senses over 269 entries and
--     `Imię żeńskie.` 199 over 197; each of those senses carries *its own entry's* Polish name as
--     its translation (Adóm→Adam, Òlëwiô→Oliwia), and those 466 entries have four other
--     sense-links between them. Merging them would pile 272 translations on one sense and break
--     the reverse dictionary P3/P5 are built on, and there is no member sense to hang a hypernym
--     edge on. The class texts, and the 187 within-entry pairs §3 wanted merged first, go to
--     `../db/sense-merge-candidates.csv` for the editor instead (the owner chose this on
--     2026-12-29): a wrong auto-merge is the more expensive mistake (D2).
--   * §3's "within-entry duplicates merge first, unambiguous" is not unambiguous in the data: all
--     187 of those pairs have *different* translations under one definition text, so the key does
--     not reach them and merging would fold two target words into one sense.
--
-- What merging keeps (D3): every relation. A merged-away sense's examples, idioms, proverbs,
-- quotes, synonym and antonym edges and translation move under the sense that stays; the
-- duplicates that creates are removed (children by identical text, edges by identical ends, a
-- translation row per language-column value taken in id order). The sense that stays is the
-- earliest id, because a sense id is what a client and the event log hold. On this corpus that
-- removed 1 095 senses, 767 synonym edges that became a sense pointing at itself (two entries
-- whose "synonym" was one identical sense - the co-linking entries are what P6 shows instead), 216
-- repeated synonym edges, and 325 examples, 19 idioms, 14 proverbs and 24 quotes that repeated
-- themselves under one sense (319/16/13/24 of those the corpus already had under a single sense,
-- which is why the count is reported apart: the rule deduplicates one fact, whoever wrote it
-- twice). D3's aside about "the 1 junk same-normalized link" was not applied: nothing in this
-- corpus matches it (0 self-links, 0 edges between two senses of one entry, 62 edges between two
-- homographs of one headword - real edges - and 1 929 edges between senses sharing a translation,
-- which is tier-2 material). Only what identity itself makes impossible is dropped. No note row went with them: none of those rows carries a note (asserted, not assumed).
-- The hypernym column keeps its 24 edges: one was a sense pointing at itself and went, and one
-- copy's edge moved to the sense that stayed (the kept twin had none) - a case the first version of
-- this file dropped, which is why the counting below exists.
--
-- What merging must not do: change what any entry says. Every (entry, definition text) pair and
-- every (entry, example/idiom/proverb/quote) pair that existed still exists through a link, and
-- every synonym/antonym edge survives unless its two ends became one sense - which is a statement
-- about one meaning, not two. Those are the last things the loudness block checks, and it aborts
-- rather than leave a half-merged corpus.

-- ---------------------------------------------------------------------------
-- 1. the key, from the state V1_0_18 left
-- ---------------------------------------------------------------------------
create temp table sense_merge_key as
select s.id                                                                           as sense_id,
       (select lt.content
          from localized_text lt
         where lt.owner_table = 'sense'
           and lt.owner_id = s.id
           and lt.field = 'definition'
           and lt.language = 'pl'
         limit 1)                                                                     as def,
       (select count(*)
          from localized_text lt
         where lt.owner_table = 'sense'
           and lt.owner_id = s.id
           and lt.field = 'definition'
           and lt.language = 'pl')                                                    as definition_rows,
       (select count(distinct coalesce(ke.part_of_speech, ''))
          from meaning m
          join kashubian_entry ke on ke.id = m.entry_id
         where m.sense_id = s.id)                                                    as poss,
       (select min(coalesce(ke.part_of_speech, ''))
          from meaning m
          join kashubian_entry ke on ke.id = m.entry_id
         where m.sense_id = s.id)                                                    as pos,
       (select count(*) from translation t where t.sense_id = s.id)                   as translation_rows,
       coalesce((select min(t.normalized_polish)
                   from translation t
                  where t.sense_id = s.id), '')                                       as norm_pol,
       coalesce((select min(t.polish)
                   from translation t
                  where t.sense_id = s.id), '')                                       as polish,
       s.origin
  from sense s;
create index on sense_merge_key (def, pos, norm_pol);

-- what the corpus is before anything moves, for the loudness block
create temp table merge_before as
select (select count(*) from sense)                                                                     as senses,
       (select count(*) from meaning)                                                                   as links,
       (select count(*) from localized_text where owner_table = 'sense' and field = 'definition')       as definition_rows,
       (select count(*) from localized_text where owner_table = 'sense' and field <> 'definition')      as other_sense_texts,
       (select count(*) from example)                                                                   as examples,
       (select count(*) from idiom)                                                                     as idioms,
       (select count(*) from proverb)                                                                   as proverbs,
       (select count(*) from "quote")                                                                   as quotes,
       (select count(*) from translation)                                                               as translations,
       (select count(*) from synonym)                                                                   as synonyms,
       (select count(*) from antonym)                                                                   as antonyms,
       (select count(*) from sense where origin is not null)                                           as origins,
       (select count(*) from sense where hyperonym_id is not null)                                     as hypernyms;

-- an entry's meaning, as the text it expresses: the claim the merge must preserve
create temp table merge_before_meanings as
select distinct m.entry_id, k.def
  from meaning m
  join sense_merge_key k on k.sense_id = m.sense_id
 where coalesce(btrim(k.def), '') <> '';

-- and the same for the relations a merge re-points
create temp table merge_before_relations as
select 'example' as kind, m.entry_id, e.example as text
  from example e join meaning m on m.sense_id = e.sense_id
union all
select 'idiom', m.entry_id, i.idiom
  from idiom i join meaning m on m.sense_id = i.sense_id
union all
select 'proverb', m.entry_id, p.proverb
  from proverb p join meaning m on m.sense_id = p.sense_id
union all
select 'quote', m.entry_id, q."quote"
  from "quote" q join meaning m on m.sense_id = q.sense_id;

-- the edges as they are now, to be compared after re-pointing
create temp table merge_before_synonym as
select id, sense_id, synonym_id from synonym;
create temp table merge_before_antonym as
select id, sense_id, antonym_id from antonym;

-- The merge groups. A sense whose definition text is blank is never a candidate (an empty
-- definition is not a meaning; the 91 of them are the editor's list, not a merge input), and
-- neither is a sense whose own part of speech, definition rows or translation rows the key cannot
-- read as one value - the key cannot say what it means, so the merge says nothing about it.
create temp table merge_candidate as
select sense_id, def, pos, norm_pol,
       min(sense_id) over (partition by def, pos, norm_pol) as keeper,
       count(*) over (partition by def, pos, norm_pol)      as members
  from sense_merge_key
 where coalesce(btrim(def), '') <> ''
   and definition_rows = 1
   and poss = 1
   and translation_rows = 1;

create temp table merge_remap as
select sense_id, keeper
  from merge_candidate
 where members > 1
   and sense_id <> keeper;
create index on merge_remap (sense_id);
create index on merge_remap (keeper);

-- the text rows that go with them, counted while both are still there
create temp table merge_dropped_texts as
select field, count(*) as n
  from localized_text
 where owner_table = 'sense'
   and owner_id in (select sense_id from merge_remap)
 group by field;

-- What the corpus already repeats under one sense, before anything moves. The dedup below removes
-- those rows too, and the loudness block says so apart from the duplicates the merge itself
-- creates: on this corpus the corpus is the author of most of them (319 example rows, 16 idioms,
-- 13 proverbs and 24 quotes repeat a row under the same sense; 0 synonym or antonym edges are
-- self-links, 1 synonym pair was already stored twice). Nothing here was invented by the merge -
-- the merge only makes those duplicates visible, and one row that repeats another under the same
-- sense is one fact, not two.
create temp table merge_repeated_children as
select 'example' as kind, count(*) as n
  from example a
 where exists (select 1 from example b
                where b.sense_id = a.sense_id and b.example = a.example and b.id < a.id)
union all
select 'idiom', count(*)
  from idiom a
 where exists (select 1 from idiom b
                where b.sense_id = a.sense_id and b.idiom = a.idiom and b.id < a.id)
union all
select 'proverb', count(*)
  from proverb a
 where exists (select 1 from proverb b
                where b.sense_id = a.sense_id and b.proverb = a.proverb and b.id < a.id)
union all
select 'quote', count(*)
  from "quote" a
 where exists (select 1 from "quote" b
                where b.sense_id = a.sense_id and b."quote" = a."quote" and b.id < a.id);

create temp table merge_repeated_edges as
select 'synonym' as kind,
       (select count(*) from synonym where sense_id = synonym_id) as self_links,
       (select count(*) from synonym a
         where exists (select 1 from synonym b
                        where b.sense_id = a.sense_id and b.synonym_id = a.synonym_id and b.id < a.id)) as repeats
union all
select 'antonym',
       (select count(*) from antonym where sense_id = antonym_id),
       (select count(*) from antonym a
         where exists (select 1 from antonym b
                        where b.sense_id = a.sense_id and b.antonym_id = a.antonym_id and b.id < a.id));

-- ---------------------------------------------------------------------------
-- 2. the hypernym edge: it pointed at a copy, it points at what the copy became
-- ---------------------------------------------------------------------------
update sense s
   set hyperonym_id = r.keeper
  from merge_remap r
 where s.hyperonym_id = r.sense_id;

-- counted while they are still there: an edge that merged onto itself is no edge
create temp table merge_self_hypernyms as
select count(*) as n from sense where hyperonym_id = id;

update sense set hyperonym_id = null where hyperonym_id = id;

-- a copy's own hypernym: the sense that stays either states the same edge, states a different one
-- (a conflict, reported), or states none at all - and then the edge moves to it, because the copy
-- and the kept sense are the one meaning that has that hypernym
create temp table merge_hypernym_conflicts as
select count(*) filter (where k.hyperonym_id is null)                                as keeper_has_none,
       count(*) filter (where k.hyperonym_id is not null
                          and k.hyperonym_id is distinct from s.hyperonym_id)        as keepers_differ,
       count(*) filter (where k.hyperonym_id = s.hyperonym_id)                       as same_edge
  from sense s
  join merge_remap r on r.sense_id = s.id
  join sense k on k.id = r.keeper
 where s.hyperonym_id is not null;

update sense k
   set hyperonym_id = v.hyperonym_id
  from (select r.keeper,
               (array_agg(s.hyperonym_id order by s.id)
                  filter (where s.hyperonym_id is not null and s.hyperonym_id <> r.keeper))[1] as hyperonym_id
          from merge_remap r
          join sense s on s.id = r.sense_id
         group by r.keeper) v
 where k.id = v.keeper
   and k.hyperonym_id is null
   and v.hyperonym_id is not null;

create temp table merge_hypernyms_surviving as
select count(*) as n
  from sense s
 where s.hyperonym_id is not null
   and not exists (select 1 from merge_remap r where r.sense_id = s.id);

-- ---------------------------------------------------------------------------
-- 3. synonym and antonym edges: re-point both ends, then drop what one sense makes impossible
-- ---------------------------------------------------------------------------
update synonym sy
   set sense_id = r.keeper
  from merge_remap r
 where sy.sense_id = r.sense_id;
update synonym sy
   set synonym_id = r.keeper
  from merge_remap r
 where sy.synonym_id = r.sense_id;

update antonym a
   set sense_id = r.keeper
  from merge_remap r
 where a.sense_id = r.sense_id;
update antonym a
   set antonym_id = r.keeper
  from merge_remap r
 where a.antonym_id = r.sense_id;

-- counted before they go, so the loudness block can say what disappeared and why
create temp table merge_dropped_edges as
select 'synonym self-link' as what, count(*) as n from synonym where sense_id = synonym_id
union all
select 'antonym self-link', count(*) from antonym where sense_id = antonym_id;

delete from synonym where sense_id = synonym_id;
delete from antonym where sense_id = antonym_id;

-- counted with `exists`, the way `delete ... using` deletes: a text repeated three times is one
-- row with two earlier twins, so a join would count it twice and the counts would lie
create temp table merge_dropped_duplicate_edges as
select 'synonym' as kind, count(*) as n
  from synonym a
 where exists (select 1 from synonym b
                where b.sense_id = a.sense_id and b.synonym_id = a.synonym_id and b.id < a.id)
union all
select 'antonym', count(*)
  from antonym a
 where exists (select 1 from antonym b
                where b.sense_id = a.sense_id and b.antonym_id = a.antonym_id and b.id < a.id);

delete from synonym a
 using synonym b
 where a.sense_id = b.sense_id and a.synonym_id = b.synonym_id and a.id > b.id;

delete from antonym a
 using antonym b
 where a.sense_id = b.sense_id and a.antonym_id = b.antonym_id and a.id > b.id;

-- D3 asks for both of these, and the corpus now satisfies them: an edge from a sense to itself is
-- not an edge, and the same pair of senses is not two facts
alter table synonym
  add constraint synonym_ends_are_different check (sense_id <> synonym_id);
create unique index synonym_sense_id_synonym_id_unique_index on synonym (sense_id, synonym_id);
alter table antonym
  add constraint antonym_ends_are_different check (sense_id <> antonym_id);
create unique index antonym_sense_id_antonym_id_unique_index on antonym (sense_id, antonym_id);

-- ---------------------------------------------------------------------------
-- 4. the children: examples, idioms, proverbs, quotes
-- ---------------------------------------------------------------------------
update example e
   set sense_id = r.keeper
  from merge_remap r
 where e.sense_id = r.sense_id;
update idiom i
   set sense_id = r.keeper
  from merge_remap r
 where i.sense_id = r.sense_id;
update proverb p
   set sense_id = r.keeper
  from merge_remap r
 where p.sense_id = r.sense_id;
update "quote" q
   set sense_id = r.keeper
  from merge_remap r
 where q.sense_id = r.sense_id;

-- a child that says the same thing under one sense twice is one fact. The oldest row stays - its
-- id is what any recorded reference holds - and that row's own trigger takes its notes with it.
create temp table merge_dropped_children as
select 'example' as kind, count(*) as n
  from example a
 where exists (select 1 from example b
                where b.sense_id = a.sense_id and b.example = a.example and b.id < a.id)
union all
select 'idiom', count(*)
  from idiom a
 where exists (select 1 from idiom b
                where b.sense_id = a.sense_id and b.idiom = a.idiom and b.id < a.id)
union all
select 'proverb', count(*)
  from proverb a
 where exists (select 1 from proverb b
                where b.sense_id = a.sense_id and b.proverb = a.proverb and b.id < a.id)
union all
select 'quote', count(*)
  from "quote" a
 where exists (select 1 from "quote" b
                where b.sense_id = a.sense_id and b."quote" = a."quote" and b.id < a.id);

-- A child row's own trigger takes its note rows with it when the row goes. In this corpus no
-- repeated row carries a note (254 note rows exist, none on a row the dedup removes), so nothing
-- but the repeated text disappears. If that ever stops being true, the note has to move to the row
-- that stays before the merge is allowed to remove anything - hence an assertion, not a comment.
create temp table merge_dropped_child_notes as
select count(*) as n
  from localized_text lt
 where lt.field = 'note'
   and coalesce(btrim(lt.content), '') <> ''
   and (   (lt.owner_table = 'example' and lt.owner_id in (select a.id from example a
             where exists (select 1 from example b where b.sense_id = a.sense_id
                                                      and b.example = a.example and b.id < a.id)))
        or (lt.owner_table = 'idiom' and lt.owner_id in (select a.id from idiom a
             where exists (select 1 from idiom b where b.sense_id = a.sense_id
                                                      and b.idiom = a.idiom and b.id < a.id)))
        or (lt.owner_table = 'proverb' and lt.owner_id in (select a.id from proverb a
             where exists (select 1 from proverb b where b.sense_id = a.sense_id
                                                      and b.proverb = a.proverb and b.id < a.id)))
        or (lt.owner_table = 'quote' and lt.owner_id in (select a.id from "quote" a
             where exists (select 1 from "quote" b where b.sense_id = a.sense_id
                                                      and b."quote" = a."quote" and b.id < a.id))));

delete from example a
 using example b
 where a.sense_id = b.sense_id and a.example = b.example and a.id > b.id;
delete from idiom a
 using idiom b
 where a.sense_id = b.sense_id and a.idiom = b.idiom and a.id > b.id;
delete from proverb a
 using proverb b
 where a.sense_id = b.sense_id and a.proverb = b.proverb and a.id > b.id;
delete from "quote" a
 using "quote" b
 where a.sense_id = b.sense_id and a."quote" = b."quote" and a.id > b.id;

-- ---------------------------------------------------------------------------
-- 5. the translation, and the etymology
-- ---------------------------------------------------------------------------
-- The key already says a group's `normalized_polish` is one value, so all a merged-away row can
-- add is a value in a language the sense that stays did not have. The earliest sense's value wins,
-- in id order - the same rule as the children.
create temp table merge_translation_values as
select r.keeper as sense_id,
       (array_agg(t.english order by t.sense_id) filter (where t.english is not null))[1]                           as english,
       (array_agg(t.normalized_english order by t.sense_id) filter (where t.normalized_english is not null))[1]     as normalized_english,
       (array_agg(t.german order by t.sense_id) filter (where t.german is not null))[1]                            as german,
       (array_agg(t.normalized_german order by t.sense_id) filter (where t.normalized_german is not null))[1]       as normalized_german,
       (array_agg(t.polish order by t.sense_id) filter (where t.polish is not null))[1]                            as polish,
       (array_agg(t.normalized_polish order by t.sense_id) filter (where t.normalized_polish is not null))[1]       as normalized_polish,
       (array_agg(t.ukrainian order by t.sense_id) filter (where t.ukrainian is not null))[1]                      as ukrainian,
       (array_agg(t.normalized_ukrainian order by t.sense_id) filter (where t.normalized_ukrainian is not null))[1] as normalized_ukrainian
  from (select distinct keeper from merge_remap) r
  join translation t on t.sense_id = r.keeper
                     or t.sense_id in (select sense_id from merge_remap m2 where m2.keeper = r.keeper)
 group by r.keeper;

update translation t
   set english              = coalesce(t.english, v.english),
       normalized_english   = coalesce(t.normalized_english, v.normalized_english),
       german               = coalesce(t.german, v.german),
       normalized_german    = coalesce(t.normalized_german, v.normalized_german),
       polish               = coalesce(t.polish, v.polish),
       normalized_polish    = coalesce(t.normalized_polish, v.normalized_polish),
       ukrainian            = coalesce(t.ukrainian, v.ukrainian),
       normalized_ukrainian = coalesce(t.normalized_ukrainian, v.normalized_ukrainian)
  from merge_translation_values v
 where t.sense_id = v.sense_id;

-- a sense that had no row of its own gets one, addressed by its own id: that is how the store
-- reaches a translation, and the merge does not change it
insert into translation (id, english, normalized_english, german, normalized_german,
                        polish, normalized_polish, ukrainian, normalized_ukrainian, sense_id)
select v.sense_id, v.english, v.normalized_english, v.german, v.normalized_german,
       v.polish, v.normalized_polish, v.ukrainian, v.normalized_ukrainian, v.sense_id
  from merge_translation_values v
 where not exists (select 1 from translation t where t.sense_id = v.sense_id);

delete from translation t
 using merge_remap r
 where t.sense_id = r.sense_id;

-- the etymology: a sense that had none takes the group's earliest one. Two different etymologies
-- on senses the key says are one meaning is a fact a single row cannot hold; the merge keeps the
-- earliest and says how often that happened, and `scripts/sense-review.sh` lists the groups.
update sense s
   set origin = (select min(s2.origin)
                   from sense s2
                   join merge_remap r2 on r2.sense_id = s2.id
                  where r2.keeper = s.id
                    and s2.origin is not null)
 where s.origin is null
   and exists (select 1
                 from merge_remap r
                 join sense s2 on s2.id = r.sense_id
                where r.keeper = s.id
                  and s2.origin is not null);

-- ---------------------------------------------------------------------------
-- 6. the links: an entry that pointed at two copies now points at one sense
-- ---------------------------------------------------------------------------
-- Every link is asked where it will point once the copies are gone. Two links of one entry
-- answering the same sense say one thing twice - D1's UNIQUE(entry_id, sense_id) says so outright
-- - and the one that goes is the one the reader counted later.
create temp table merge_link_target as
select m.id as link_id,
       m.entry_id,
       m.position,
       coalesce(r.keeper, m.sense_id) as target_sense
  from meaning m
  left join merge_remap r on r.sense_id = m.sense_id;

create temp table merge_dropped_links as
select gone.link_id
  from merge_link_target gone
  join merge_link_target earlier
    on earlier.entry_id = gone.entry_id
   and earlier.target_sense = gone.target_sense
   and (earlier.position, earlier.link_id) < (gone.position, gone.link_id);

delete from meaning m
 using merge_dropped_links d
 where m.id = d.link_id;

update meaning m
   set sense_id = r.keeper
  from merge_remap r
 where m.sense_id = r.sense_id;

-- positions are dense from 1 per entry, the way V1_0_17 renumbered homograph numbers
with ranked as (
    select id, row_number() over (partition by entry_id order by position, id)::smallint as position
      from meaning
)
update meaning m
   set position = r.position
  from ranked r
 where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 7. the senses that were copies go; their texts and any row still hanging off them follow by
--    the triggers and cascades V1_0_18 put in place
-- ---------------------------------------------------------------------------
delete from sense s
 using merge_remap r
 where s.id = r.sense_id;

-- ---------------------------------------------------------------------------
-- 8. loudness: every claim this migration makes about its own result is checked here, and any
--    failure aborts rather than leave a half-merged corpus
-- ---------------------------------------------------------------------------
do $$
declare
    merged bigint;
    merge_groups bigint;
    senses_now bigint;
    bad_keys bigint;
    still_one_meaning bigint;
    meanings_lost bigint;
    relations_lost bigint;
    edges_lost bigint;
    links_now bigint;
    positions_broken bigint;
    duplicate_pairs bigint;
    senses_without_definition bigint;
    senses_without_link bigint;
    definition_rows_now bigint;
    origins_now bigint;
    origin_conflicts bigint;
    spelling_conflicts bigint;
    note record;
begin
    select count(*) into merged from merge_remap;
    select count(*) into merge_groups from (select distinct def, pos, norm_pol from merge_candidate where members > 1) g;
    select count(*) into senses_now from sense;

    -- the merge removed exactly the senses the key said were copies, and no others
    if senses_now <> (select senses from merge_before) - merged then
        raise exception 'the merge left % senses where % minus the % merged copies expected %',
            senses_now, (select senses from merge_before), merged, (select senses from merge_before) - merged;
    end if;
    if merged = 0 then
        raise notice 'the merge found nothing to do';
    end if;
    raise notice 'the merge kept one sense per group: % groups, % copies removed, % senses remain',
        merge_groups, merged, senses_now;

    -- no sense was merged that the key excludes
    select count(*) into bad_keys
      from merge_remap r
      join sense_merge_key k on k.sense_id = r.sense_id
     where coalesce(btrim(k.def), '') = ''
        or k.definition_rows <> 1
        or k.poss <> 1
        or k.translation_rows <> 1;
    if bad_keys <> 0 then
        raise exception 'the merge moved % senses the tier-1 key does not describe', bad_keys;
    end if;

    -- the point of the key: after the merge, no two senses share a definition text, a part of
    -- speech and a translation (§4's data acceptance). Senses the key cannot describe are not
    -- counted: the merge never promised anything about them.
    select count(*) into still_one_meaning from (
        select k.def, k.pos, k.norm_pol
          from (
            select s.id                                                                     as sense_id,
                   (select lt.content
                      from localized_text lt
                     where lt.owner_table = 'sense'
                       and lt.owner_id = s.id
                       and lt.field = 'definition'
                       and lt.language = 'pl'
                     limit 1)                                                               as def,
                   (select count(*)
                      from localized_text lt
                     where lt.owner_table = 'sense'
                       and lt.owner_id = s.id
                       and lt.field = 'definition'
                       and lt.language = 'pl')                                              as definition_rows,
                   (select count(distinct coalesce(ke.part_of_speech, ''))
                      from meaning m
                      join kashubian_entry ke on ke.id = m.entry_id
                     where m.sense_id = s.id)                                              as poss,
                   (select min(coalesce(ke.part_of_speech, ''))
                      from meaning m
                      join kashubian_entry ke on ke.id = m.entry_id
                     where m.sense_id = s.id)                                              as pos,
                   (select count(*) from translation t where t.sense_id = s.id)            as translation_rows,
                   coalesce((select min(t.normalized_polish)
                               from translation t where t.sense_id = s.id), '')           as norm_pol
              from sense s
          ) k
         where coalesce(btrim(k.def), '') <> ''
           and k.definition_rows = 1
           and k.poss = 1
           and k.translation_rows = 1
         group by k.def, k.pos, k.norm_pol
        having count(*) > 1) x;
    if still_one_meaning <> 0 then
        raise exception 'the merge left % groups of senses sharing a definition, a POS and a translation',
            still_one_meaning;
    end if;

    -- nothing an entry said is gone: every (entry, definition text) pair still stands through a
    -- link of that entry to a sense with that text
    select count(*) into meanings_lost
      from merge_before_meanings b
     where not exists (select 1
                         from meaning m
                         join localized_text lt on lt.owner_table = 'sense'
                                               and lt.owner_id = m.sense_id
                                               and lt.field = 'definition'
                                               and lt.language = 'pl'
                        where m.entry_id = b.entry_id
                          and lt.content = b.def);
    if meanings_lost <> 0 then
        raise exception 'the merge took % meanings away from the entries that had them', meanings_lost;
    end if;

    -- and no relation of any entry is gone either (D3): a child that was reachable from an entry
    -- is still reachable from it
    select count(*) into relations_lost
      from merge_before_relations b
     where not exists (select 1
                         from meaning m
                         join example e on e.sense_id = m.sense_id and b.kind = 'example' and e.example = b.text
                        where m.entry_id = b.entry_id
                        union all
                        select 1
                          from meaning m2
                          join idiom i on i.sense_id = m2.sense_id and b.kind = 'idiom' and i.idiom = b.text
                         where m2.entry_id = b.entry_id
                        union all
                        select 1
                          from meaning m3
                          join proverb p on p.sense_id = m3.sense_id and b.kind = 'proverb' and p.proverb = b.text
                         where m3.entry_id = b.entry_id
                        union all
                        select 1
                          from meaning m4
                          join "quote" q on q.sense_id = m4.sense_id and b.kind = 'quote' and q."quote" = b.text
                         where m4.entry_id = b.entry_id);
    if relations_lost <> 0 then
        raise exception 'the merge took % relations away from the entries that had them', relations_lost;
    end if;

    -- every edge that was not a statement about one sense still joins the same two entries' senses
    select count(*) into edges_lost
      from merge_before_synonym b
     where coalesce((select keeper from merge_remap where sense_id = b.sense_id), b.sense_id)
        <> coalesce((select keeper from merge_remap where sense_id = b.synonym_id), b.synonym_id)
       and not exists (select 1 from synonym sy
                        where sy.sense_id = coalesce((select keeper from merge_remap where sense_id = b.sense_id), b.sense_id)
                          and sy.synonym_id = coalesce((select keeper from merge_remap where sense_id = b.synonym_id), b.synonym_id));
    select edges_lost + count(*) into edges_lost
      from merge_before_antonym b
     where coalesce((select keeper from merge_remap where sense_id = b.sense_id), b.sense_id)
        <> coalesce((select keeper from merge_remap where sense_id = b.antonym_id), b.antonym_id)
       and not exists (select 1 from antonym an
                        where an.sense_id = coalesce((select keeper from merge_remap where sense_id = b.sense_id), b.sense_id)
                          and an.antonym_id = coalesce((select keeper from merge_remap where sense_id = b.antonym_id), b.antonym_id));
    if edges_lost <> 0 then
        raise exception 'the merge lost % synonym or antonym edges between senses that stayed apart', edges_lost;
    end if;

    -- links: the only links that may go are the duplicates this migration picked before deleting
    select count(*) into links_now from meaning;
    if links_now <> (select links from merge_before) - (select count(*) from merge_dropped_links) then
        raise exception 'the merge left % links where % minus the % duplicate links expected %',
            links_now, (select links from merge_before), (select count(*) from merge_dropped_links),
            (select links from merge_before) - (select count(*) from merge_dropped_links);
    end if;
    if (select count(*) from merge_dropped_links) > 0 then
        raise notice 'the merge removed % links that said the same thing twice',
            (select count(*) from merge_dropped_links);
    end if;

    select count(*) into positions_broken from (
        select entry_id
          from meaning
         group by entry_id
        having min(position) <> 1
            or max(position) <> count(*)
            or count(distinct position) <> count(*)
    ) x;
    if positions_broken <> 0 then
        raise exception 'the merge left % entries whose positions are not dense from 1', positions_broken;
    end if;

    select count(*) into duplicate_pairs from (
        select entry_id, sense_id from meaning group by entry_id, sense_id having count(*) > 1
    ) x;
    if duplicate_pairs <> 0 then
        raise exception 'the merge left % entries linking one sense twice', duplicate_pairs;
    end if;

    -- a merged sense is still a sense: a definition, and at least one entry meaning it
    select count(*) into senses_without_definition
      from sense s
     where not exists (select 1 from localized_text lt
                        where lt.owner_table = 'sense' and lt.owner_id = s.id and lt.field = 'definition');
    select count(*) into senses_without_link
      from sense s
     where not exists (select 1 from meaning m where m.sense_id = s.id);
    if senses_without_definition <> 0 or senses_without_link <> 0 then
        raise exception 'the merge left % senses without a definition and % without a link',
            senses_without_definition, senses_without_link;
    end if;

    -- no row disappeared except the ones this migration counted before deleting them
    select count(*) into definition_rows_now from localized_text
     where owner_table = 'sense' and field = 'definition';
    if definition_rows_now <> (select definition_rows from merge_before)
                                 - coalesce((select n from merge_dropped_texts where field = 'definition'), 0) then
        raise exception 'the merge left % definition rows; only the % rows of the % merged senses may go',
            definition_rows_now, coalesce((select n from merge_dropped_texts where field = 'definition'), 0), merged;
    end if;

    if (select count(*) from localized_text where owner_table = 'sense' and field <> 'definition')
        <> (select other_sense_texts from merge_before)
           - coalesce((select sum(n) from merge_dropped_texts where field <> 'definition'), 0) then
        raise exception 'the merge lost or invented sense texts that are not definitions';
    end if;

    -- no note text went away with a repeated row
    if (select n from merge_dropped_child_notes) <> 0 then
        raise exception 'the merge would remove % rows carrying a note; the note has to move to the row that stays',
            (select n from merge_dropped_child_notes);
    end if;

    if (select count(*) from example) <> (select examples from merge_before)
                                       - (select n from merge_dropped_children where kind = 'example') then
        raise exception 'the merge lost example rows it did not count as duplicates';
    end if;
    if (select count(*) from idiom) <> (select idioms from merge_before)
                                    - (select n from merge_dropped_children where kind = 'idiom') then
        raise exception 'the merge lost idiom rows it did not count as duplicates';
    end if;
    if (select count(*) from proverb) <> (select proverbs from merge_before)
                                      - (select n from merge_dropped_children where kind = 'proverb') then
        raise exception 'the merge lost proverb rows it did not count as duplicates';
    end if;
    if (select count(*) from "quote") <> (select quotes from merge_before)
                                      - (select n from merge_dropped_children where kind = 'quote') then
        raise exception 'the merge lost quote rows it did not count as duplicates';
    end if;
    if (select count(*) from synonym) <> (select synonyms from merge_before)
                                       - (select n from merge_dropped_edges where what = 'synonym self-link')
                                       - (select n from merge_dropped_duplicate_edges where kind = 'synonym') then
        raise exception 'the merge lost synonym rows it did not count';
    end if;
    if (select count(*) from antonym) <> (select antonyms from merge_before)
                                      - (select n from merge_dropped_edges where what = 'antonym self-link')
                                      - (select n from merge_dropped_duplicate_edges where kind = 'antonym') then
        raise exception 'the merge lost antonym rows it did not count';
    end if;

    -- what disappeared, said apart by who made it a duplicate: the corpus already repeated rows
    -- under one sense, and the merge brought more of them together
    for note in
        select d.kind, d.n as removed, coalesce(r.n, 0) as repeated_before, d.n - coalesce(r.n, 0) as joined_by_the_merge
          from merge_dropped_children d
          left join merge_repeated_children r on r.kind = d.kind
         where d.n > 0
    loop
        raise notice 'the merge removed % % rows repeating themselves under one sense (% the corpus already had, % the merge brought together)',
            note.removed, note.kind, note.repeated_before, note.joined_by_the_merge;
    end loop;
    for note in select kind, self_links, repeats from merge_repeated_edges where self_links > 0 or repeats > 0
    loop
        raise notice 'the corpus already had % % edges pointing at one sense and % repeating a pair',
            note.self_links, note.kind, note.repeats;
    end loop;
    for note in select what, n from merge_dropped_edges where n > 0
    loop
        raise notice 'the merge removed % %', note.n, note.what;
    end loop;
    for note in select kind, n from merge_dropped_duplicate_edges where n > 0
    loop
        raise notice 'the merge removed % duplicate % edges', note.n, note.kind;
    end loop;

    -- the etymology: a sense's own is never lost, and the groups where two etymologies cannot
    -- both survive are reported rather than quietly resolved
    select count(*) into origins_now from sense where origin is not null;
    if origins_now > (select origins from merge_before) then
        raise exception 'the merge invented % origin values', origins_now - (select origins from merge_before);
    end if;
    select count(*) into origin_conflicts from (
        select c.def, c.pos, c.norm_pol
          from merge_candidate c
          join sense_merge_key k on k.sense_id = c.sense_id
         where c.members > 1
           and k.origin is not null
         group by c.def, c.pos, c.norm_pol
        having count(distinct k.origin) > 1) x;
    if origin_conflicts > 0 then
        raise notice 'the merge had to choose between two etymologies in % groups (see sense-merge-candidates.csv)',
            origin_conflicts;
    end if;
    select count(*) into spelling_conflicts from (
        select c.def, c.pos, c.norm_pol
          from merge_candidate c
          join sense_merge_key k on k.sense_id = c.sense_id
         where c.members > 1
         group by c.def, c.pos, c.norm_pol
        having count(distinct k.polish) > 1) x;
    if spelling_conflicts > 0 then
        raise notice 'the merge kept one spelling of the translation where % groups wrote two', spelling_conflicts;
    end if;

    -- the hypernym edges: an edge disappears only when it was a sense pointing at itself, or when
    -- the sense that stays already names a hypernym (the same edge, or a different one - the latter
    -- reported); an edge whose kept twin had none moved to it
    if (select count(*) from sense where hyperonym_id is not null) <> (select n from merge_hypernyms_surviving) then
        raise exception 'the merge left % hypernym edges where the % edges of surviving senses were expected',
            (select count(*) from sense where hyperonym_id is not null), (select n from merge_hypernyms_surviving);
    end if;
    if (select count(*) from sense where hyperonym_id is not null)
         < (select hypernyms from merge_before) - (select n from merge_self_hypernyms)
           - (select same_edge from merge_hypernym_conflicts) - (select keepers_differ from merge_hypernym_conflicts) then
        raise exception 'the merge lost hypernym edges it did not count: % were there, % are left',
            (select hypernyms from merge_before), (select count(*) from sense where hyperonym_id is not null);
    end if;
    if (select n from merge_self_hypernyms) > 0 then
        raise notice 'the merge removed % hypernym edges that pointed a sense at itself',
            (select n from merge_self_hypernyms);
    end if;
    if (select keeper_has_none from merge_hypernym_conflicts) > 0 then
        raise notice 'the merge moved % hypernym edges to the sense that stayed',
            (select keeper_has_none from merge_hypernym_conflicts);
    end if;
    if (select keepers_differ from merge_hypernym_conflicts) > 0 then
        raise notice '% senses named a different hypernym than the sense they were merged into; the kept one stands',
            (select keepers_differ from merge_hypernym_conflicts);
    end if;

    -- a translation stays addressed by its sense's id, and stays one row per sense
    if exists (select 1 from translation where id <> sense_id) then
        raise exception 'the merge left a translation row not addressed by its sense id';
    end if;
    if exists (select 1 from translation group by sense_id having count(*) > 1) then
        raise exception 'the merge left a sense with more than one translation row';
    end if;
end $$;

drop table merge_before;
drop table merge_self_hypernyms;
drop table merge_hypernym_conflicts;
drop table merge_hypernyms_surviving;
drop table merge_before_meanings;
drop table merge_before_relations;
drop table merge_before_synonym;
drop table merge_before_antonym;
drop table sense_merge_key;
drop table merge_candidate;
drop table merge_remap;
drop table merge_dropped_texts;
drop table merge_dropped_child_notes;
drop table merge_repeated_children;
drop table merge_repeated_edges;
drop table merge_dropped_edges;
drop table merge_dropped_duplicate_edges;
drop table merge_dropped_children;
drop table merge_dropped_links;
drop table merge_link_target;
drop table merge_translation_values;
