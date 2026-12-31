-- the same-gloss merge, clean class (owner decision 2026-12-31: apply K1, and K2 where the POS
-- differs but the definition and every answer are identical). Source of truth:
-- tools/mt/sense-merge-proposal-001.md + merge-clean-groups.csv, measured on the live corpus.
--
-- These are sixteen pairs where two senses of DIFFERENT Kashubian words state byte-identical
-- definition text AND byte-identical answer rows in all four languages (pl/en/uk/de) — one sense
-- stated twice, exactly D2's rule ("a sense that says what another sense says is one sense") and
-- V1_0_19/V1_0_26's mechanism, re-keyed to the state the fills and V1_0_33 produced (seven merged
-- rows are V1_0_33 split-halves that turned out to duplicate an existing sense word-for-word:
-- 41758/46509/46538/46544/46590/46609/46725). The keeper is always the earliest id — a sense id is
-- what the client and the event log hold (V1_0_19/V1_0_26). Seven of the sixteen differ only in the
-- part of speech of their articles (K2); the owner ruled the identical definition + answer set is
-- what decides, so they merge too. The other 2 758 same-gloss groups the measurement found are NOT
-- here: they state DIFFERENT definition prose, which is the author keeping the senses apart —
-- synonym coverage, not duplication (recorded in the proposal as the measured correction).
--
-- Merging keeps, exactly as V1_0_19/V1_0_26: every relation moves under the keeper; children that
-- become duplicates (same text on one sense) go, edges that become self-links or repeated pairs go;
-- a keeper with no etymology takes the group's earliest; every word keeps its claim to the merged
-- sense; the merged sense's rows leave with it. Nothing not provably one fact is dropped. The
-- guard below aborts the whole thing if reality has moved from what the owner approved, and the
-- loudness block re-checks every claim afterwards rather than leave a half-merged corpus.

-- ---------------------------------------------------------------------------
-- 0. the approved merges, and a guard that they are still what was approved
-- ---------------------------------------------------------------------------
create temp table v34_merge (merged bigint primary key, keeper bigint not null);
insert into v34_merge (merged, keeper) values
    (5046,   5045),
    (16280,  16278),
    (32188,  13723),
    (12120,  12035),
    (46509,  32894),
    (46590,  11183),
    (24780,  24778),
    (46544,   8516),
    (5972,    5962),
    (46609,  12068),
    (41758,   4781),
    (46538,  46531),
    (34942,  16355),
    (24048,  24047),
    (46725,  25329),
    (24858,  24857);

-- whether this database is the corpus the review read: the merged senses it lists are here. the
-- loudness blocks ask their claims of that corpus only — an unseeded schema (CI, a spec's
-- Testcontainers database) is not it, and every statement of this file follows this list, so it
-- did no work there
create temp table p34_here as
select count(*) as listed_here from v34_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint;
begin
  select count(*) into c from v34_merge;
  if c <> 16 then raise exception 'p34: % approved pairs, expected 16', c; end if;

  if (select listed_here from p34_here) = 0 then return; end if;

  -- each merged and its keeper must still exist
  select count(*) into c from v34_merge m
    where not exists (select 1 from sense s where s.id = m.merged)
       or not exists (select 1 from sense s where s.id = m.keeper);
  if c <> 0 then raise exception 'p34: % pairs name a sense that no longer exists', c; end if;

  -- the definitions must still be byte-identical, one row each, non-blank
  select count(*) into c from v34_merge m
    join localized_text a on a.owner_table='sense' and a.owner_id=m.merged and a.field='definition' and a.language='pl'
    join localized_text b on b.owner_table='sense' and b.owner_id=m.keeper and b.field='definition' and b.language='pl'
    where a.content is distinct from b.content or btrim(a.content)='';
  if c <> 0 then raise exception 'p34: % pairs no longer state one identical definition', c; end if;
  select count(*) into c from v34_merge m
    where (select count(*) from localized_text lt where lt.owner_table='sense' and lt.owner_id=m.merged and lt.field='definition' and lt.language='pl') <> 1;
  if c <> 0 then raise exception 'p34: % merged senses not carrying exactly one definition', c; end if;

  -- the full answer set (pl+en+uk+de) must still be byte-identical both ways
  select count(*) into c from v34_merge m
    where exists (select 1 from translation t where t.sense_id=m.merged
                    and not exists (select 1 from translation k
                                     where k.sense_id=m.keeper and k.language=t.language and k.text=t.text))
       or exists (select 1 from translation k where k.sense_id=m.keeper
                    and not exists (select 1 from translation t
                                     where t.sense_id=m.merged and t.language=k.language and t.text=k.text));
  if c <> 0 then raise exception 'p34: % pairs no longer state one identical answer set', c; end if;

  raise notice 'p34: % approved pairs verified against live data', c;
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table p34_before_senses as select count(*) n from sense;
create temp table p34_before_meanings as
select distinct m.entry_id,
       (select lower(btrim(regexp_replace(lt.content,'\s+',' ','g')))
          from localized_text lt where lt.owner_table='sense' and lt.owner_id=m.sense_id
            and lt.field='definition' and lt.language='pl' limit 1) as folded
  from meaning m;
create temp table p34_before_words as
select distinct m.entry_id, t.language, t.normalized_text
  from translation t join meaning m on m.sense_id = t.sense_id;

-- ---------------------------------------------------------------------------
-- 2. the etymology: a keeper with none takes the group's earliest (V1_0_19's rule)
-- ---------------------------------------------------------------------------
update sense s
   set origin = (select min(s2.origin) from sense s2 join v34_merge r on r.merged = s2.id
                  where r.keeper = s.id and s2.origin is not null)
 where s.origin is null
   and exists (select 1 from v34_merge r join sense s2 on s2.id = r.merged
                where r.keeper = s.id and s2.origin is not null);

-- ---------------------------------------------------------------------------
-- 3. synonym / antonym edges: re-point at the keeper, then drop what one sense makes impossible
--    (self-links, repeated pairs) before updating — the pair constraints are per-statement (V1_0_26)
-- ---------------------------------------------------------------------------
create temp table p34_syn_eff as
select sy.id,
       coalesce((select keeper from v34_merge r where r.merged = sy.sense_id), sy.sense_id)   as eff_s,
       coalesce((select keeper from v34_merge r where r.merged = sy.synonym_id), sy.synonym_id) as eff_y
  from synonym sy;
create temp table p34_ant_eff as
select a.id,
       coalesce((select keeper from v34_merge r where r.merged = a.sense_id), a.sense_id)     as eff_s,
       coalesce((select keeper from v34_merge r where r.merged = a.antonym_id), a.antonym_id) as eff_y
  from antonym a;

delete from synonym sy where id in (select e.id from p34_syn_eff e
  where e.eff_s = e.eff_y
     or (e.eff_s <> e.eff_y and exists (select 1 from p34_syn_eff b where b.eff_s=e.eff_s and b.eff_y=e.eff_y and b.id < e.id)));
delete from antonym a where id in (select e.id from p34_ant_eff e
  where e.eff_s = e.eff_y
     or (e.eff_s <> e.eff_y and exists (select 1 from p34_ant_eff b where b.eff_s=e.eff_s and b.eff_y=e.eff_y and b.id < e.id)));

update synonym sy set sense_id = e.eff_s, synonym_id = e.eff_y from p34_syn_eff e where sy.id = e.id;
update antonym  a  set sense_id = e.eff_s, antonym_id  = e.eff_y from p34_ant_eff e where a.id  = e.id;

-- ---------------------------------------------------------------------------
-- 4. children move to the keeper, then duplicates by identical text go
-- ---------------------------------------------------------------------------
update example e set sense_id = m.keeper from v34_merge m where e.sense_id = m.merged;
update idiom   i set sense_id = m.keeper from v34_merge m where i.sense_id = m.merged;
update proverb p set sense_id = m.keeper from v34_merge m where p.sense_id = m.merged;
update "quote" q set sense_id = m.keeper from v34_merge m where q.sense_id = m.merged;

delete from example a using example b where a.sense_id=b.sense_id and a.example=b.example and a.id>b.id;
delete from idiom   a using idiom   b where a.sense_id=b.sense_id and a.idiom  =b.idiom   and a.id>b.id;
delete from proverb a using proverb b where a.sense_id=b.sense_id and a.proverb=b.proverb and a.id>b.id;
delete from "quote" a using "quote" b where a.sense_id=b.sense_id and a."quote"=b."quote" and a.id>b.id;

-- ---------------------------------------------------------------------------
-- 5. the answer rows: the keeper already states every word identically, so the copies leave
-- ---------------------------------------------------------------------------
delete from translation t using v34_merge m where t.sense_id = m.merged;

-- ---------------------------------------------------------------------------
-- 6. the links: an entry that pointed at the merged copy now points at the keeper; no entry here
--    points at both, and the (entry_id, position) index is re-densified the same way V1_0_33 does
-- ---------------------------------------------------------------------------
delete from meaning m
 using (select gone.id
          from meaning gone
          join v34_merge mg on mg.merged = gone.sense_id
          join meaning earlier on earlier.entry_id = gone.entry_id and earlier.sense_id = mg.keeper
       ) dup
 where m.id = dup.id;

update meaning m set sense_id = mg.keeper from v34_merge mg where m.sense_id = mg.merged;

-- renumber each affected article's positions dense (sentinel-free: the merged links are gone, so
-- the surviving order is already the reader's; row_number by old position then id)
with affected as (
  select distinct entry_id from meaning where sense_id in (select keeper from v34_merge)
), ranked as (
  select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
    from meaning m join affected a on a.entry_id = m.entry_id
)
update meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 7. the merged senses go; their remaining rows follow by the triggers/cascades of V1_0_18
-- ---------------------------------------------------------------------------
delete from sense s using v34_merge m where s.id = m.merged;

-- ---------------------------------------------------------------------------
-- 8. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
  -- the same note as above: the counts below are the counts of work done to the reviewed corpus
  if (select listed_here from p34_here) = 0 then return; end if;

  -- exactly the sixteen merged, and no more senses lost
  select count(*) into c from sense;
  if c <> (select n from p34_before_senses) - 16 then
    raise exception 'p34: % senses after, expected % minus 16', c, (select n from p34_before_senses);
  end if;

  -- no word-claim or meaning-claim an entry stated is taken away (folded definition + normalized word)
  if exists (select 1 from p34_before_meanings b
              where coalesce(b.folded,'') <> ''
                and not exists (select 1 from meaning m2
                                 join localized_text lt on lt.owner_table='sense' and lt.owner_id=m2.sense_id
                                      and lt.field='definition' and lt.language='pl'
                                where m2.entry_id=b.entry_id
                                  and lower(btrim(regexp_replace(lt.content,'\s+',' ','g'))) = b.folded)) then
    raise exception 'p34: an entry lost a meaning claim';
  end if;
  if exists (select 1 from p34_before_words b
              where not exists (select 1 from translation t join meaning m on m.sense_id=t.sense_id
                                 where m.entry_id=b.entry_id and t.language=b.language and t.normalized_text=b.normalized_text)) then
    raise exception 'p34: an entry lost a word claim';
  end if;

  -- no sense survives without a definition, a link, or all three target languages
  if exists (select 1 from sense s where not exists (select 1 from localized_text lt
      where lt.owner_table='sense' and lt.owner_id=s.id and lt.field='definition' and btrim(lt.content)<>'')) then
    raise exception 'p34: a sense has no definition';
  end if;
  if exists (select 1 from sense s where not exists (select 1 from meaning m where m.sense_id=s.id)) then
    raise exception 'p34: a sense has no article link';
  end if;
  if exists (select 1 from sense s where
      not exists (select 1 from translation t where t.sense_id=s.id and t.language='en')
      or not exists (select 1 from translation t where t.sense_id=s.id and t.language='uk')
      or not exists (select 1 from translation t where t.sense_id=s.id and t.language='de')) then
    raise exception 'p34: a sense no longer states en, uk and de';
  end if;

  -- positions stay dense and unique per article
  if exists (select 1 from (select entry_id, count(*) n, max("position") mx, count(distinct "position") dp, min("position") mn
      from meaning group by entry_id having max("position")<>count(*) or count(distinct "position")<>count(*) or min("position")<>1) x) then
    raise exception 'p34: article positions are not dense';
  end if;

  -- none of the sixteen merged ids survives, and no keeper was touched
  select count(*) into c from sense where id in (select merged from v34_merge);
  if c <> 0 then raise exception 'p34: % of the merged senses still exist', c; end if;
  select count(*) into c from sense where id in (select keeper from v34_merge);
  if c <> 16 then raise exception 'p34: % keepers survive, expected 16', c; end if;

  raise notice 'p34: 16 senses merged, % senses remain, coverage 100 %% intact', (select count(*) from sense);
end
$do$;
