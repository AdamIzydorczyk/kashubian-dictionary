-- the second tier-1 pass: senses that the split made provably identical become one sense
-- (SENSE_PLAN.md P10; continues D2, D3; the data acceptance of §4)
--
-- `V1_0_19__sense_merge.sql` keyed a meaning by the definition text, the part of speech and one
-- whole translation *cell*. That was the shape at the time. `V1_0_20__translation_rows.sql` then
-- split every cell into one row per word, and under this shape "states the same translation"
-- means "states the same set of words" - a wider reading than the cell text allows: `òkrãcëc`
-- and `òwinąc` both wrote `òkrãcëc, òwinąc` and `òwinąc, òkrãcëc`, which are one cell text
-- written two ways and two identical word sets. Measured on the copy of the production corpus
-- rehearsed on 2026-12-30 (adam-server's `kas`, dumped at 1.0.17 and migrated here):
--
--     B'. definition + POS + byte-identical definition text      13 groups / 26 senses / 13 copies
--     C'. + the definition compared as the editor's prompt
--         compares it (lower case, whitespace collapsed)         22 groups / 44 senses / 22 copies  <- merged here
--
-- (C' is what the guards below leave: no sense with a blank definition is here - V1_0_20 deleted
-- those - and no sense whose definition or part of speech cannot be read as one value. The 192
-- senses that state no translation at all are outside this key, and this file says so without
-- touching them.)
--
-- So D2's rule - a sense that says what another sense says is one sense - is not finished on the
-- shape this chain itself created; §4's "zero groups of two senses sharing (definition,
-- translation, POS)" answers 22 until someone keys the merge the way the rows are stored. This
-- migration is that keying. The groups are listed in `../db/sense-merge-by-word-set.csv`, from
-- the state before anything here moved; the clearest one is entry `mòtór`, which holds two senses
-- word-for-word identical (21998 and 40848).
--
-- What merging keeps, and how, is exactly V1_0_19's rule (D3): every relation moves under the
-- sense that stays - the earliest id, because a sense id is what a client and the event log hold -
-- and the duplicates that creates go: children by identical text, edges by identical ends,
-- hypernym edges as before. Nothing that is not provably one fact is dropped.
--
-- One step differs, and it differs because the shape differs: the translation. The key already
-- says the group states the same set of words in every language, so a merged-away row can only
-- add a *spelling* of a word the sense that stays already states. Those rows go with the copy,
-- one spelling per word as V1_0_19 kept, and every group where the two spellings differed is
-- reported - the spelling itself is not noise, but a second row for one word in one language
-- would make the reverse dictionary answer one meaning twice.
--
-- What merging must not do is again V1_0_19's rule: change what any entry says. Every (entry,
-- definition) claim, every (entry, word) translation claim - this time measured by normalized
-- word, the identity the rows use - and every relation still stands through a link; the loudness
-- block checks all of it and aborts rather than leave a half-merged corpus.

-- ---------------------------------------------------------------------------
-- 1. the key, in the shape V1_0_20 left
-- ---------------------------------------------------------------------------
create temp table wordset_key as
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
       coalesce((select string_agg(w, chr(9) order by w)
                   from (select distinct t.language || '=' || t.normalized_text as w
                           from translation t
                          where t.sense_id = s.id) q), '')                            as wordset,
       s.origin
  from sense s;
-- no index here: the word set is a long string, a btree over it would run into the row-size
-- limit, and everything below reads this table once, which is a sequential scan anyway

-- what the corpus is before anything moves, for the loudness block
create temp table ws_before as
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

-- an entry's meaning as the claim it expresses, and the words it states: the things a merge may
-- not take away. The definition is held folded here, because that is what this key equates.
create temp table ws_before_meanings as
select distinct m.entry_id, lower(btrim(regexp_replace(k.def, '\s+', ' ', 'g'))) as folded
  from meaning m
  join wordset_key k on k.sense_id = m.sense_id
 where coalesce(btrim(k.def), '') <> '';

create temp table ws_before_words as
select distinct m.entry_id, t.language, t.normalized_text
  from translation t
  join meaning m on m.sense_id = t.sense_id;

-- and the same for the relations a merge re-points
create temp table ws_before_relations as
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
create temp table ws_before_synonym as
select id, sense_id, synonym_id from synonym;
create temp table ws_before_antonym as
select id, sense_id, antonym_id from antonym;

-- The merge groups. The guards are V1_0_19's: a blank definition is not a meaning, and a sense
-- whose own definition rows, parts of speech or absence of translations the key cannot read as
-- one statement is not a candidate. A sense with no translation rows at all is outside this key:
-- with nothing to answer with, "states the same words" says nothing about it.
create temp table ws_candidate as
select sense_id,
       lower(btrim(regexp_replace(def, '\s+', ' ', 'g')))                              as folded,
       pos, wordset,
       min(sense_id) over (partition by lower(btrim(regexp_replace(def, '\s+', ' ', 'g'))),
                                    pos, wordset)                                     as keeper,
       count(*) over (partition by lower(btrim(regexp_replace(def, '\s+', ' ', 'g'))),
                                    pos, wordset)                                     as members
  from wordset_key
 where coalesce(btrim(def), '') <> ''
   and definition_rows = 1
   and poss = 1
   and translation_rows >= 1;

create temp table ws_remap as
select sense_id, keeper
  from ws_candidate
 where members > 1
   and sense_id <> keeper;
create index on ws_remap (sense_id);
create index on ws_remap (keeper);

-- the text rows that go with them, counted while both are still there
create temp table ws_dropped_texts as
select field, count(*) as n
  from localized_text
 where owner_table = 'sense'
   and owner_id in (select sense_id from ws_remap)
 group by field;

-- What the corpus already repeats under one sense, before anything moves - the loudness block
-- says the merge's own duplicates apart from those.
create temp table ws_repeated_children as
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

create temp table ws_repeated_edges as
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
  from ws_remap r
 where s.hyperonym_id = r.sense_id;

create temp table ws_self_hypernyms as
select count(*) as n from sense where hyperonym_id = id;

update sense set hyperonym_id = null where hyperonym_id = id;

create temp table ws_hypernym_conflicts as
select count(*) filter (where k.hyperonym_id is null)                                as keeper_has_none,
       count(*) filter (where k.hyperonym_id is not null
                          and k.hyperonym_id is distinct from s.hyperonym_id)        as keepers_differ,
       count(*) filter (where k.hyperonym_id = s.hyperonym_id)                       as same_edge
  from sense s
  join ws_remap r on r.sense_id = s.id
  join sense k on k.id = r.keeper
 where s.hyperonym_id is not null;

update sense k
   set hyperonym_id = v.hyperonym_id
  from (select r.keeper,
               (array_agg(s.hyperonym_id order by s.id)
                  filter (where s.hyperonym_id is not null and s.hyperonym_id <> r.keeper))[1] as hyperonym_id
          from ws_remap r
          join sense s on s.id = r.sense_id
         group by r.keeper) v
 where k.id = v.keeper
   and k.hyperonym_id is null
   and v.hyperonym_id is not null;

create temp table ws_hypernyms_surviving as
select count(*) as n
  from sense s
 where s.hyperonym_id is not null
   and not exists (select 1 from ws_remap r where r.sense_id = s.id);

-- ---------------------------------------------------------------------------
-- 3. synonym and antonym edges: drop what one sense makes impossible *before* re-pointing,
--    because V1_0_19 left the constraints standing: a check that forbids a sense as both ends
--    and a unique index on the pair, both enforced per statement, not deferred.
-- ---------------------------------------------------------------------------
create temp table ws_syn_effective as
select sy.id,
       coalesce((select keeper from ws_remap r where r.sense_id = sy.sense_id), sy.sense_id)   as eff_s,
       coalesce((select keeper from ws_remap r where r.sense_id = sy.synonym_id), sy.synonym_id) as eff_y
  from synonym sy;
create temp table ws_ant_effective as
select a.id,
       coalesce((select keeper from ws_remap r where r.sense_id = a.sense_id), a.sense_id)     as eff_s,
       coalesce((select keeper from ws_remap r where r.sense_id = a.antonym_id), a.antonym_id) as eff_y
  from antonym a;

create temp table ws_dropped_edges as
select 'synonym self-link' as what, count(*) as n from ws_syn_effective where eff_s = eff_y
union all
select 'antonym self-link', count(*) from ws_ant_effective where eff_s = eff_y;

-- counted with the same rule the delete below uses: a pair repeated three times is one row with
-- two earlier twins, so a join would count it twice and the counts would lie
create temp table ws_dropped_duplicate_edges as
select 'synonym' as kind, count(*) as n
  from ws_syn_effective a
 where a.eff_s <> a.eff_y
   and exists (select 1 from ws_syn_effective b
                where b.eff_s = a.eff_s and b.eff_y = a.eff_y and b.id < a.id)
union all
select 'antonym', count(*)
  from ws_ant_effective a
 where a.eff_s <> a.eff_y
   and exists (select 1 from ws_ant_effective b
                where b.eff_s = a.eff_s and b.eff_y = a.eff_y and b.id < a.id);

delete from synonym sy
 where id in (select a.id from ws_syn_effective a
               where a.eff_s = a.eff_y
                  or (a.eff_s <> a.eff_y
                      and exists (select 1 from ws_syn_effective b
                                   where b.eff_s = a.eff_s and b.eff_y = a.eff_y and b.id < a.id)));

delete from antonym a
 where id in (select b.id from ws_ant_effective b
               where b.eff_s = b.eff_y
                  or (b.eff_s <> b.eff_y
                      and exists (select 1 from ws_ant_effective c
                                   where c.eff_s = b.eff_s and c.eff_y = b.eff_y and c.id < b.id)));

-- what is left can move: no remaining row becomes a self-link or a repeated pair
update synonym sy
   set sense_id = e.eff_s, synonym_id = e.eff_y
  from ws_syn_effective e
 where sy.id = e.id;

update antonym a
   set sense_id = e.eff_s, antonym_id = e.eff_y
  from ws_ant_effective e
 where a.id = e.id;

-- ---------------------------------------------------------------------------
-- 4. the children: examples, idioms, proverbs, quotes
-- ---------------------------------------------------------------------------
update example e
   set sense_id = r.keeper
  from ws_remap r
 where e.sense_id = r.sense_id;
update idiom i
   set sense_id = r.keeper
  from ws_remap r
 where i.sense_id = r.sense_id;
update proverb p
   set sense_id = r.keeper
  from ws_remap r
 where p.sense_id = r.sense_id;
update "quote" q
   set sense_id = r.keeper
  from ws_remap r
 where q.sense_id = r.sense_id;

create temp table ws_dropped_children as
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

create temp table ws_dropped_child_notes as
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
-- The key says the group states one word set, in every language: for every word a copy states,
-- the sense that stays states it too. What a merged-away row can add is a spelling. The oldest
-- sense's spelling wins, as the oldest id wins everywhere else here, and the groups where the
-- spellings differed are reported rather than quietly resolved.
create temp table ws_dropped_translations as
select count(*) as n from translation where sense_id in (select sense_id from ws_remap);

create temp table ws_spelling_groups as
select count(distinct r.keeper) as n
  from ws_remap r
  join translation c on c.sense_id = r.sense_id
  join translation k on k.sense_id = r.keeper
                   and k.language = c.language
                   and k.normalized_text = c.normalized_text
                   and k.text <> c.text;

delete from translation t
 using ws_remap r
 where t.sense_id = r.sense_id;

-- the etymology: a sense that had none takes the group's earliest one (V1_0_19's rule).
update sense s
   set origin = (select min(s2.origin)
                   from sense s2
                   join ws_remap r2 on r2.sense_id = s2.id
                  where r2.keeper = s.id
                    and s2.origin is not null)
 where s.origin is null
   and exists (select 1
                 from ws_remap r
                 join sense s2 on s2.id = r.sense_id
                where r.keeper = s.id
                  and s2.origin is not null);

create temp table ws_origin_conflicts as
select count(*) as n from (
    select c.folded, c.pos, c.wordset
      from ws_candidate c
      join wordset_key k on k.sense_id = c.sense_id
     where c.members > 1
       and k.origin is not null
     group by c.folded, c.pos, c.wordset
    having count(distinct k.origin) > 1) x;

-- ---------------------------------------------------------------------------
-- 6. the links: an entry that pointed at two copies now points at one sense
-- ---------------------------------------------------------------------------
create temp table ws_link_target as
select m.id as link_id,
       m.entry_id,
       m.position,
       coalesce(r.keeper, m.sense_id) as target_sense
  from meaning m
  left join ws_remap r on r.sense_id = m.sense_id;

create temp table ws_dropped_links as
select gone.link_id
  from ws_link_target gone
  join ws_link_target earlier
    on earlier.entry_id = gone.entry_id
   and earlier.target_sense = gone.target_sense
   and (earlier.position, earlier.link_id) < (gone.position, gone.link_id);

delete from meaning m
 using ws_dropped_links d
 where m.id = d.link_id;

update meaning m
   set sense_id = r.keeper
  from ws_remap r
 where m.sense_id = r.sense_id;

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
 using ws_remap r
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
    words_lost bigint;
    relations_lost bigint;
    edges_lost bigint;
    links_now bigint;
    positions_broken bigint;
    duplicate_pairs bigint;
    senses_without_definition bigint;
    senses_without_link bigint;
    definition_rows_now bigint;
    origins_now bigint;
    translations_now bigint;
    senses_without_translation bigint;
    note record;
begin
    select count(*) into merged from ws_remap;
    select count(*) into merge_groups from (select distinct folded, pos, wordset from ws_candidate where members > 1) g;
    select count(*) into senses_now from sense;

    if senses_now <> (select senses from ws_before) - merged then
        raise exception 'the merge left % senses where % minus the % merged copies expected %',
            senses_now, (select senses from ws_before), merged, (select senses from ws_before) - merged;
    end if;
    if merged = 0 then
        raise notice 'the second pass found nothing to do';
    end if;
    raise notice 'the second pass kept one sense per group: % groups, % copies removed, % senses remain',
        merge_groups, merged, senses_now;

    -- no sense was merged that the key excludes
    select count(*) into bad_keys
      from ws_remap r
      join wordset_key k on k.sense_id = r.sense_id
     where coalesce(btrim(k.def), '') = ''
        or k.definition_rows <> 1
        or k.poss <> 1
        or k.translation_rows < 1;
    if bad_keys <> 0 then
        raise exception 'the second pass moved % senses the word-set key does not describe', bad_keys;
    end if;

    -- the point of the key, and §4's data acceptance under this shape: after the merge, no two
    -- describable senses state the same definition (folded as the editor's prompt folds it), a
    -- part of speech and a word set.
    select count(*) into still_one_meaning from (
        select lower(btrim(regexp_replace(k.def, '\s+', ' ', 'g'))) as folded, k.pos, k.wordset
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
                   coalesce((select string_agg(w, chr(9) order by w)
                               from (select distinct t.language || '=' || t.normalized_text as w
                                       from translation t
                                      where t.sense_id = s.id) q), '')                     as wordset
              from sense s
          ) k
         where coalesce(btrim(k.def), '') <> ''
           and k.definition_rows = 1
           and k.poss = 1
           and k.translation_rows >= 1
         group by 1, 2, 3
        having count(*) > 1) x;
    if still_one_meaning <> 0 then
        raise exception 'the second pass left % groups of senses sharing a definition, a POS and a word set',
            still_one_meaning;
    end if;

    -- nothing an entry said is gone: every (entry, definition) claim still stands, compared the
    -- way this key compares it
    select count(*) into meanings_lost
      from ws_before_meanings b
     where not exists (select 1
                         from meaning m
                         join localized_text lt on lt.owner_table = 'sense'
                                               and lt.owner_id = m.sense_id
                                               and lt.field = 'definition'
                                               and lt.language = 'pl'
                        where m.entry_id = b.entry_id
                          and lower(btrim(regexp_replace(lt.content, '\s+', ' ', 'g'))) = b.folded);
    if meanings_lost <> 0 then
        raise exception 'the merge took % meanings away from the entries that had them', meanings_lost;
    end if;

    -- nothing an entry translates to is gone either: every (entry, language, normalized word)
    -- fact the corpus held still stands through a link. The spelling of a word is the one thing
    -- the key says is not a second fact, and it is reported above, not asserted away silently.
    select count(*) into words_lost
      from ws_before_words b
     where not exists (select 1
                         from meaning m
                         join translation t on t.sense_id = m.sense_id
                        where m.entry_id = b.entry_id
                          and t.language = b.language
                          and t.normalized_text = b.normalized_text);
    if words_lost <> 0 then
        raise exception 'the merge took % translated words away from the entries that stated them', words_lost;
    end if;

    -- and no relation of any entry is gone either (D3)
    select count(*) into relations_lost
      from ws_before_relations b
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

    -- every edge that was not a statement about one sense still joins the same two senses
    select count(*) into edges_lost
      from ws_before_synonym b
     where coalesce((select keeper from ws_remap where sense_id = b.sense_id), b.sense_id)
         <> coalesce((select keeper from ws_remap where sense_id = b.synonym_id), b.synonym_id)
       and not exists (select 1 from synonym sy
                        where sy.sense_id = coalesce((select keeper from ws_remap where sense_id = b.sense_id), b.sense_id)
                          and sy.synonym_id = coalesce((select keeper from ws_remap where sense_id = b.synonym_id), b.synonym_id));
    select edges_lost + count(*) into edges_lost
      from ws_before_antonym b
     where coalesce((select keeper from ws_remap where sense_id = b.sense_id), b.sense_id)
         <> coalesce((select keeper from ws_remap where sense_id = b.antonym_id), b.antonym_id)
       and not exists (select 1 from antonym an
                        where an.sense_id = coalesce((select keeper from ws_remap where sense_id = b.sense_id), b.sense_id)
                          and an.antonym_id = coalesce((select keeper from ws_remap where sense_id = b.antonym_id), b.antonym_id));
    if edges_lost <> 0 then
        raise exception 'the merge lost % synonym or antonym edges between senses that stayed apart', edges_lost;
    end if;

    -- links: the only links that may go are the duplicates this migration picked before deleting
    select count(*) into links_now from meaning;
    if links_now <> (select links from ws_before) - (select count(*) from ws_dropped_links) then
        raise exception 'the merge left % links where % minus the % duplicate links expected %',
            links_now, (select links from ws_before), (select count(*) from ws_dropped_links),
            (select links from ws_before) - (select count(*) from ws_dropped_links);
    end if;
    if (select count(*) from ws_dropped_links) > 0 then
        raise notice 'the merge removed % links that said the same thing twice',
            (select count(*) from ws_dropped_links);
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

    -- a merged sense is still a sense: a definition, at least one entry meaning it, and words to
    -- answer with (this key only merges senses that state a word set, and the keeper states it)
    select count(*) into senses_without_definition
      from sense s
     where not exists (select 1 from localized_text lt
                        where lt.owner_table = 'sense' and lt.owner_id = s.id and lt.field = 'definition');
    select count(*) into senses_without_link
      from sense s
     where not exists (select 1 from meaning m where m.sense_id = s.id);
    select count(*) into senses_without_translation
      from ws_candidate c
     where exists (select 1 from sense s where s.id = c.sense_id)
       and not exists (select 1 from translation t where t.sense_id = c.sense_id);
    if senses_without_definition <> 0 or senses_without_link <> 0 or senses_without_translation <> 0 then
        raise exception 'the merge left % senses without a definition, % without a link, % of the described senses without a translation',
            senses_without_definition, senses_without_link, senses_without_translation;
    end if;

    -- no row disappeared except the ones this migration counted before deleting them
    select count(*) into definition_rows_now from localized_text
     where owner_table = 'sense' and field = 'definition';
    if definition_rows_now <> (select definition_rows from ws_before)
                                 - coalesce((select n from ws_dropped_texts where field = 'definition'), 0) then
        raise exception 'the merge left % definition rows; only the % rows of the % merged senses may go',
            definition_rows_now, coalesce((select n from ws_dropped_texts where field = 'definition'), 0), merged;
    end if;

    if (select count(*) from localized_text where owner_table = 'sense' and field <> 'definition')
        <> (select other_sense_texts from ws_before)
           - coalesce((select sum(n) from ws_dropped_texts where field <> 'definition'), 0) then
        raise exception 'the merge lost or invented sense texts that are not definitions';
    end if;

    -- no note text went away with a repeated row
    if (select n from ws_dropped_child_notes) <> 0 then
        raise exception 'the merge would remove % rows carrying a note; the note has to move to the row that stays',
            (select n from ws_dropped_child_notes);
    end if;

    select count(*) into translations_now from translation;
    if translations_now <> (select translations from ws_before) - (select n from ws_dropped_translations) then
        raise exception 'the merge left % translation rows where % minus the % rows of merged senses expected %',
            translations_now, (select translations from ws_before), (select n from ws_dropped_translations),
            (select translations from ws_before) - (select n from ws_dropped_translations);
    end if;

    if (select count(*) from example) <> (select examples from ws_before)
                                       - (select n from ws_dropped_children where kind = 'example') then
        raise exception 'the merge lost example rows it did not count as duplicates';
    end if;
    if (select count(*) from idiom) <> (select idioms from ws_before)
                                    - (select n from ws_dropped_children where kind = 'idiom') then
        raise exception 'the merge lost idiom rows it did not count as duplicates';
    end if;
    if (select count(*) from proverb) <> (select proverbs from ws_before)
                                      - (select n from ws_dropped_children where kind = 'proverb') then
        raise exception 'the merge lost proverb rows it did not count as duplicates';
    end if;
    if (select count(*) from "quote") <> (select quotes from ws_before)
                                      - (select n from ws_dropped_children where kind = 'quote') then
        raise exception 'the merge lost quote rows it did not count as duplicates';
    end if;
    if (select count(*) from synonym) <> (select synonyms from ws_before)
                                       - (select n from ws_dropped_edges where what = 'synonym self-link')
                                       - (select n from ws_dropped_duplicate_edges where kind = 'synonym') then
        raise exception 'the merge lost synonym rows it did not count';
    end if;
    if (select count(*) from antonym) <> (select antonyms from ws_before)
                                      - (select n from ws_dropped_edges where what = 'antonym self-link')
                                      - (select n from ws_dropped_duplicate_edges where kind = 'antonym') then
        raise exception 'the merge lost antonym rows it did not count';
    end if;

    for note in
        select d.kind, d.n as removed, coalesce(r.n, 0) as repeated_before, d.n - coalesce(r.n, 0) as joined_by_the_merge
          from ws_dropped_children d
          left join ws_repeated_children r on r.kind = d.kind
         where d.n > 0
    loop
        raise notice 'the merge removed % % rows repeating themselves under one sense (% the corpus already had, % the merge brought together)',
            note.removed, note.kind, note.repeated_before, note.joined_by_the_merge;
    end loop;
    for note in select kind, self_links, repeats from ws_repeated_edges where self_links > 0 or repeats > 0
    loop
        raise notice 'the corpus already had % % edges pointing at one sense and % repeating a pair',
            note.self_links, note.kind, note.repeats;
    end loop;
    for note in select what, n from ws_dropped_edges where n > 0
    loop
        raise notice 'the merge removed % %', note.n, note.what;
    end loop;
    for note in select kind, n from ws_dropped_duplicate_edges where n > 0
    loop
        raise notice 'the merge removed % duplicate % edges', note.n, note.kind;
    end loop;

    -- the etymology and the spelling: never lost silently, reported when they conflict
    select count(*) into origins_now from sense where origin is not null;
    if origins_now > (select origins from ws_before) then
        raise exception 'the merge invented % origin values', origins_now - (select origins from ws_before);
    end if;
    if (select n from ws_origin_conflicts) > 0 then
        raise notice 'the merge had to choose between two etymologies in % groups (see sense-merge-by-word-set.csv)',
            (select n from ws_origin_conflicts);
    end if;
    if (select n from ws_spelling_groups) > 0 then
        raise notice 'the merge kept one spelling of the translation where % groups wrote two (see sense-merge-by-word-set.csv)',
            (select n from ws_spelling_groups);
    end if;

    -- the hypernym edges, counted the way V1_0_19 counts them
    if (select count(*) from sense where hyperonym_id is not null) <> (select n from ws_hypernyms_surviving) then
        raise exception 'the merge left % hypernym edges where the % edges of surviving senses were expected',
            (select count(*) from sense where hyperonym_id is not null), (select n from ws_hypernyms_surviving);
    end if;
    if (select count(*) from sense where hyperonym_id is not null)
         < (select hypernyms from ws_before) - (select n from ws_self_hypernyms)
           - (select same_edge from ws_hypernym_conflicts) - (select keepers_differ from ws_hypernym_conflicts) then
        raise exception 'the merge lost hypernym edges it did not count: % were there, % are left',
            (select hypernyms from ws_before), (select count(*) from sense where hyperonym_id is not null);
    end if;
    if (select n from ws_self_hypernyms) > 0 then
        raise notice 'the merge removed % hypernym edges that pointed a sense at itself',
            (select n from ws_self_hypernyms);
    end if;
    if (select keeper_has_none from ws_hypernym_conflicts) > 0 then
        raise notice 'the merge moved % hypernym edges to the sense that stayed',
            (select keeper_has_none from ws_hypernym_conflicts);
    end if;
    if (select keepers_differ from ws_hypernym_conflicts) > 0 then
        raise notice '% senses named a different hypernym than the sense they were merged into; the kept one stands',
            (select keepers_differ from ws_hypernym_conflicts);
    end if;
end $$;

drop table ws_before;
drop table ws_before_meanings;
drop table ws_before_words;
drop table ws_before_relations;
drop table ws_before_synonym;
drop table ws_before_antonym;
drop table wordset_key;
drop table ws_candidate;
drop table ws_remap;
drop table ws_dropped_texts;
drop table ws_dropped_child_notes;
drop table ws_repeated_children;
drop table ws_repeated_edges;
drop table ws_dropped_edges;
drop table ws_dropped_duplicate_edges;
drop table ws_syn_effective;
drop table ws_ant_effective;
drop table ws_dropped_children;
drop table ws_dropped_links;
drop table ws_link_target;
drop table ws_dropped_translations;
drop table ws_spelling_groups;
drop table ws_origin_conflicts;
drop table ws_self_hypernyms;
drop table ws_hypernym_conflicts;
drop table ws_hypernyms_surviving;
