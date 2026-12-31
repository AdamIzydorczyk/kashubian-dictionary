-- the same gloss stated twice, second batch (owner decisions 2026-12-31: „Apply as V1_0_39” for
-- the 17 clean pairs — 13 identical definition+POS+answers, 4 POS-differing under the standing
-- „identical definition + answer set decides” ruling — and „Merge them too” for 4 same-word exact
-- duplicates, a sub-shape proposal 001's key could not see). Source of truth:
-- tools/mt/sense-merge-proposal-002.md, measured on the live corpus after V1_0_38: the whole
-- same-gloss pile grew to 5 501 identical-answer-set groups because splits copy shared-language
-- rows and enrichments complete languages; the clean surface is 21 pairs, re-verified stable
-- against the live rows by the guard below. Three merged ids (46704, 46742, 46755) are senses
-- created by the split migrations of the same day — the split→merge interaction noted when those
-- were applied. The 4 same-word pairs (mscecsa, wej, wejtalewejtazle, oposladezewslade) state one
-- word's one sense twice with NOTHING differing anywhere — D2's rule with no nuance at all.
-- The 3 119 other candidate groups state DIFFERENT definition prose — the author keeping senses
-- apart, synonym coverage, left (unchanged measured rule).
--
-- Mechanics are V1_0_34's verbatim: keeper = earliest id (a sense id is what the client and the
-- event log hold); every relation moves under the keeper; children that become duplicates go,
-- edges that become self-links or repeated pairs go; a keeper with no etymology takes the group's
-- earliest; every word keeps its claim to the merged sense; the merged sense's rows leave with it.
-- Nothing not provably one fact is dropped. The guard aborts the whole thing if reality has moved
-- from what the owner approved; the loudness block re-checks every claim afterwards.

-- ---------------------------------------------------------------------------
-- 0. the approved merges, and a guard that they are still what was approved
-- ---------------------------------------------------------------------------
create temp table v39_merge (merged bigint primary key, keeper bigint not null);
insert into v39_merge (merged, keeper) values
    (23286,    989),
    (46704,   6146),
    (14701,   8175),
    (8920,    8581),
    (14278,  10980),
    (14364,  13393),
    (19804,  18128),
    (24043,  24042),
    (24454,  24453),
    (25314,  25310),
    (29961,  29960),
    (30625,  30622),
    (46742,  29931),
    (33665,   7096),
    (20038,   7778),
    (15388,  10595),
    (44220,  44218),
    (43729,   4652),
    (27929,   6234),
    (46755,   6241),
    (43037,  43036);

-- the review read a corpus. whether it is this database is answered by the merged senses being
-- here: the counts below are the counts of work done to that corpus, and every statement of
-- this file follows the list above, so an unseeded schema (CI, a spec's Testcontainers
-- database) met a file that did nothing
create temp table p39_here as
select count(*) as listed_here from v39_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint;
begin
  select count(*) into c from v39_merge;
  if c <> 21 then raise exception 'p39: % approved pairs, expected 21', c; end if;
  if (select listed_here from p39_here) = 0 then return; end if;

  -- each merged and its keeper must still exist
  select count(*) into c from v39_merge m
    where not exists (select 1 from sense s where s.id = m.merged)
       or not exists (select 1 from sense s where s.id = m.keeper);
  if c <> 0 then raise exception 'p39: % pairs name a sense that no longer exists', c; end if;

  -- the definitions must still be byte-identical, one row each, non-blank
  select count(*) into c from v39_merge m
    join localized_text a on a.owner_table='sense' and a.owner_id=m.merged and a.field='definition' and a.language='pl'
    join localized_text b on b.owner_table='sense' and b.owner_id=m.keeper and b.field='definition' and b.language='pl'
    where a.content is distinct from b.content or btrim(a.content)='';
  if c <> 0 then raise exception 'p39: % pairs no longer state one identical definition', c; end if;
  select count(*) into c from v39_merge m
    where (select count(*) from localized_text lt where lt.owner_table='sense' and lt.owner_id=m.merged and lt.field='definition' and lt.language='pl') <> 1;
  if c <> 0 then raise exception 'p39: % merged senses not carrying exactly one definition', c; end if;

  -- the full answer set (pl+en+uk+de) must still be byte-identical both ways
  select count(*) into c from v39_merge m
    where exists (select 1 from translation t where t.sense_id=m.merged
                    and not exists (select 1 from translation k
                                     where k.sense_id=m.keeper and k.language=t.language and k.text=t.text))
       or exists (select 1 from translation k where k.sense_id=m.keeper
                    and not exists (select 1 from translation t
                                     where t.sense_id=m.merged and t.language=k.language and t.text=k.text));
  if c <> 0 then raise exception 'p39: % pairs no longer state one identical answer set', c; end if;

  -- no sense takes a merged sense as its hypernym (then the delete cascades nothing hidden)
  select count(*) into c from sense s join v39_merge m on m.merged = s.hyperonym_id;
  if c <> 0 then raise exception 'p39: % senses hypernym a merged sense', c; end if;

  raise notice 'p39: % approved pairs verified against live data', 21;
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table p39_before_senses as select count(*) n from sense;
create temp table p39_before_meanings as
select distinct m.entry_id,
       (select lower(btrim(regexp_replace(lt.content,'\s+',' ','g')))
          from localized_text lt where lt.owner_table='sense' and lt.owner_id=m.sense_id
            and lt.field='definition' and lt.language='pl' limit 1) as folded
  from meaning m;
create temp table p39_before_words as
select distinct m.entry_id, t.language, t.normalized_text
  from translation t join meaning m on m.sense_id = t.sense_id;

-- ---------------------------------------------------------------------------
-- 2. the etymology: a keeper with none takes the group's earliest (V1_0_19's rule)
-- ---------------------------------------------------------------------------
update sense s
   set origin = (select min(s2.origin) from sense s2 join v39_merge r on r.merged = s2.id
                  where r.keeper = s.id and s2.origin is not null)
 where s.origin is null
   and exists (select 1 from v39_merge r join sense s2 on s2.id = r.merged
                where r.keeper = s.id and s2.origin is not null);

-- ---------------------------------------------------------------------------
-- 3. synonym / antonym edges: re-point at the keeper, then drop what one sense makes impossible
--    (self-links, repeated pairs) before updating — the pair constraints are per-statement (V1_0_26)
-- ---------------------------------------------------------------------------
create temp table p39_syn_eff as
select sy.id,
       coalesce((select keeper from v39_merge r where r.merged = sy.sense_id), sy.sense_id)   as eff_s,
       coalesce((select keeper from v39_merge r where r.merged = sy.synonym_id), sy.synonym_id) as eff_y
  from synonym sy;
create temp table p39_ant_eff as
select a.id,
       coalesce((select keeper from v39_merge r where r.merged = a.sense_id), a.sense_id)     as eff_s,
       coalesce((select keeper from v39_merge r where r.merged = a.antonym_id), a.antonym_id) as eff_y
  from antonym a;

delete from synonym sy where id in (select e.id from p39_syn_eff e
  where e.eff_s = e.eff_y
     or (e.eff_s <> e.eff_y and exists (select 1 from p39_syn_eff b where b.eff_s=e.eff_s and b.eff_y=e.eff_y and b.id < e.id)));
delete from antonym a where id in (select e.id from p39_ant_eff e
  where e.eff_s = e.eff_y
     or (e.eff_s <> e.eff_y and exists (select 1 from p39_ant_eff b where b.eff_s=e.eff_s and b.eff_y=e.eff_y and b.id < e.id)));

update synonym sy set sense_id = e.eff_s, synonym_id = e.eff_y from p39_syn_eff e where sy.id = e.id;
update antonym  a  set sense_id = e.eff_s, antonym_id  = e.eff_y from p39_ant_eff e where a.id  = e.id;

-- ---------------------------------------------------------------------------
-- 4. children move to the keeper, then duplicates by identical text go
-- ---------------------------------------------------------------------------
update example e set sense_id = m.keeper from v39_merge m where e.sense_id = m.merged;
update idiom   i set sense_id = m.keeper from v39_merge m where i.sense_id = m.merged;
update proverb p set sense_id = m.keeper from v39_merge m where p.sense_id = m.merged;
update "quote" q set sense_id = m.keeper from v39_merge m where q.sense_id = m.merged;

delete from example a using example b where a.sense_id=b.sense_id and a.example=b.example and a.id>b.id;
delete from idiom   a using idiom   b where a.sense_id=b.sense_id and a.idiom  =b.idiom   and a.id>b.id;
delete from proverb a using proverb b where a.sense_id=b.sense_id and a.proverb=b.proverb and a.id>b.id;
delete from "quote" a using "quote" b where a.sense_id=b.sense_id and a."quote"=b."quote" and a.id>b.id;

-- ---------------------------------------------------------------------------
-- 5. the answer rows: the keeper already states every word identically, so the copies leave
-- ---------------------------------------------------------------------------
delete from translation t using v39_merge m where t.sense_id = m.merged;

-- ---------------------------------------------------------------------------
-- 6. the links: an entry that pointed at the merged copy now points at the keeper; an entry that
--    pointed at both keeps one link (the same-word pairs); the (entry_id, position) index is
--    re-densified exactly as V1_0_34
-- ---------------------------------------------------------------------------
delete from meaning m
 using (select gone.id
          from meaning gone
          join v39_merge mg on mg.merged = gone.sense_id
          join meaning earlier on earlier.entry_id = gone.entry_id and earlier.sense_id = mg.keeper
       ) dup
 where m.id = dup.id;

update meaning m set sense_id = mg.keeper from v39_merge mg where m.sense_id = mg.merged;

with affected as (
  select distinct entry_id from meaning where sense_id in (select keeper from v39_merge)
), ranked as (
  select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
    from meaning m join affected a on a.entry_id = m.entry_id
)
update meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 7. the merged senses go; their remaining rows follow by the triggers/cascades of V1_0_18
-- ---------------------------------------------------------------------------
delete from sense s using v39_merge m where s.id = m.merged;

-- ---------------------------------------------------------------------------
-- 8. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
  -- the counts of the work this file did to the reviewed corpus; where the list found no
  -- row here there was no work, and they are not askable
  if (select listed_here from p39_here) = 0 then return; end if;
  -- exactly the twenty-one merged, and no more senses lost
  select count(*) into c from sense;
  if c <> (select n from p39_before_senses) - 21 then
    raise exception 'p39: % senses after, expected % minus 21', c, (select n from p39_before_senses);
  end if;

  -- no word-claim or meaning-claim an entry stated is taken away (folded definition + normalized word)
  if exists (select 1 from p39_before_meanings b
              where coalesce(b.folded,'') <> ''
                and not exists (select 1 from meaning m2
                                 join localized_text lt on lt.owner_table='sense' and lt.owner_id=m2.sense_id
                                      and lt.field='definition' and lt.language='pl'
                                where m2.entry_id=b.entry_id
                                  and lower(btrim(regexp_replace(lt.content,'\s+',' ','g'))) = b.folded)) then
    raise exception 'p39: an entry lost a meaning claim';
  end if;
  if exists (select 1 from p39_before_words b
              where not exists (select 1 from translation t join meaning m on m.sense_id=t.sense_id
                                 where m.entry_id=b.entry_id and t.language=b.language and t.normalized_text=b.normalized_text)) then
    raise exception 'p39: an entry lost a word claim';
  end if;

  -- no sense survives without a definition, a link, or all three target languages
  if exists (select 1 from sense s where not exists (select 1 from localized_text lt
      where lt.owner_table='sense' and lt.owner_id=s.id and lt.field='definition' and btrim(lt.content)<>'')) then
    raise exception 'p39: a sense has no definition';
  end if;
  if exists (select 1 from sense s where not exists (select 1 from meaning m where m.sense_id=s.id)) then
    raise exception 'p39: a sense has no article link'; end if;
  if exists (select 1 from sense s where
      not exists (select 1 from translation t where t.sense_id=s.id and t.language='en')
      or not exists (select 1 from translation t where t.sense_id=s.id and t.language='uk')
      or not exists (select 1 from translation t where t.sense_id=s.id and t.language='de')) then
    raise exception 'p39: a sense no longer states en, uk and de';
  end if;

  -- positions stay dense and unique per article
  if exists (select 1 from (select entry_id, count(*) n, max("position") mx, count(distinct "position") dp, min("position") mn
      from meaning group by entry_id having max("position")<>count(*) or count(distinct "position")<>count(*) or min("position")<>1) x) then
    raise exception 'p39: article positions are not dense';
  end if;

  -- none of the merged ids survives, and every keeper does
  select count(*) into c from sense where id in (select merged from v39_merge);
  if c <> 0 then raise exception 'p39: % of the merged senses still exist', c; end if;
  select count(*) into c from sense where id in (select keeper from v39_merge);
  if c <> 21 then raise exception 'p39: % keepers survive, expected 21', c; end if;

  raise notice 'p39: 21 senses merged, % senses remain, coverage 100 %% intact', (select count(*) from sense);
end
$do$;
