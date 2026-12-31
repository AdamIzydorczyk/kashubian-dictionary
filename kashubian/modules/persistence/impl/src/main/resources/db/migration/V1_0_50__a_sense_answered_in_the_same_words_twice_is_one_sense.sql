-- Audit class 3 (`dictionary/db/audit/duplicate-definition-senses.csv`, 834 groups) measured on the
-- live corpus and ruled by the owner, 2026-12-31. Measured at 1.0.49 the class is 832 groups /
-- 1 683 senses / 811 entries, and it is four different things:
--
--   * 628 groups are the product of this project's own split migrations (V1_0_33 / V1_0_35 / V1_0_36
--     copy a definition to the new sense and partition the answers). The duplicated definition IS
--     the split the owner approved; they are not defects and are not here.
--   * 0 groups are identical in all four languages. That class closed with V1_0_34, and the run
--     ledger re-measured 10 584 identical-answer-set pairs with none of them sharing a definition.
--   * 159 groups state one definition prose but answer differently in every language: they are the
--     source's own polysemy (Kashubian `co` = *which* and = *who*; `procëm` = *against* and
--     = *towards*). They stay two senses. Their definitions are being re-worded as a separate,
--     drafted effort (the answers say which sense is which) — not here.
--   * 45 pairs state one meaning and prove it: their answer sets are byte-identical in at least one
--     language, and differ at most in how one language words the same synonym. 37 of them are one
--     sense after the shared-sense rows are folded (8 of the 45 are the same sense pair seen from
--     two synonym headwords). These are the merges below.
--
-- So the evidence that decides is not the definition text, which the source repeats for convenience,
-- but the answer rows: `kaczélc` and its twin answer `Sumpfdotterblume (Caltha palustris)` /
-- `marsh marigold` / `калюжниця болотяна` identically and differ only in Polish `knieć błotna`
-- versus `kaczeniec błotny` — two Polish names of one plant. The owner ruled: merge on that
-- evidence, keeping both wordings as answers of the one sense, and keep the polysemy apart.
--
-- The mechanism is V1_0_34's, itself V1_0_19/V1_0_26's: the keeper is always the earliest sense id,
-- because that is what the client and the event log hold. Every answer row the merged sense states
-- and the keeper does not already state moves to the keeper (93 rows; the corpus holds several
-- answers per language in 7 413 places already, so both Polish names of the plant simply live
-- together); the copies the keeper already has go (60 byte-identical, and one more that differs
-- only in the apostrophe code point and so has the same search key). Example sentences, the idiom
-- and the two quotations travel with the sense — 15 examples including the one that proves `pazura`
-- and the grammar examples of the indicative — because a merge may not lose attestation. The 45
-- meaning rows of merged senses are all claims by an entry that already claims the keeper, so they
-- simply go and the article's positions are re-densified; every entry keeps at least one meaning.
-- No merged sense carries an etymology, a hyperonym, or a definition in any language the keeper does
-- not already carry byte for byte — asserted below rather than assumed, since the trigger of V1_0_18
-- takes a deleted sense's text with it. Nothing not provably one fact is dropped.
--
-- The guard aborts the whole thing if reality has moved from what the owner approved; the loudness
-- block re-checks every claim afterwards.

-- ---------------------------------------------------------------------------
-- 0. the approved merges. `which` records the languages in which the two senses answer each other
--    byte for byte, the evidence the ruling was made on; the guard re-measures it.
-- ---------------------------------------------------------------------------
create temp table v50_merge (merged bigint primary key, keeper bigint not null, which text not null);
insert into v50_merge (merged, keeper, which) values
    (39327,  2560, 'de,uk'),      -- lëchi
    (6295,   6294, 'de,uk'),      -- naprzecywkò
    (39848, 11125, 'uk'),         -- pazura
    (36952, 11624, 'de'),         -- szrôc
    (13461, 13460, 'uk'),         -- smród
    (18405, 14163, 'uk'),         -- piscowanié
    (27125, 14259, 'uk'),         -- schód
    (14440, 14439, 'uk'),         -- rozegnac
    (39203, 15086, 'uk'),         -- zgniélc
    (40338, 15339, 'de,uk'),      -- córulka
    (41408, 15432, 'uk'),         -- knôrz
    (40651, 15764, 'en'),         -- rozgòrzëc
    (26908, 17810, 'uk'),         -- grôf
    (26906, 17828, 'de,uk'),      -- grôfka / grafinô
    (18408, 18407, 'de,uk'),      -- piscôrz / piscownik
    (18470, 18469, 'de,uk'),      -- piscôrka / piscownica
    (18887, 18525, 'de'),         -- Bruno
    (27750, 20979, 'en,uk'),      -- alpinizm
    (44106, 21017, 'en'),         -- zoo
    (27974, 27971, 'de'),         -- krëchòwizna
    (28745, 28744, 'de,en'),      -- dëbelt żeniałi
    (44187, 32177, 'de,en,uk'),   -- òznajmòwi spòsób / òznajmùjący nôdżib: the indicative
    (44188, 32178, 'de,en,uk'),   -- rozkazowi spòsób / rozkazëjący nôdżib: the imperative
    (44189, 32179, 'de,uk'),      -- zastrzégòwi spòsób / nôdżib: the conditional
    (44073, 33699, 'de,en,uk'),   -- kaczélc: Caltha palustris
    (35490, 35489, 'de,uk'),      -- łgôcz
    (37772, 37771, 'uk'),         -- stãgnienié / stãgniãcé
    (38557, 38556, 'de'),         -- ògnicha / ògniszczka
    (39852, 39851, 'uk'),         -- grabc
    (42664, 42660, 'uk'),         -- midzëréga
    (42823, 42822, 'de'),         -- nimòwòlë
    (42957, 42956, 'en,uk'),      -- mioceńsczi
    (43232, 43231, 'de'),         -- plotłi
    (43498, 43497, 'de,en'),      -- òpùchel
    (43945, 43944, 'de,uk'),      -- piżama
    (45320, 45318, 'de'),         -- nadzanié (1)
    (45321, 45319, 'de');         -- nadzanié (2)

-- whether this database is the corpus the ruling read. An unseeded schema (CI, a spec's
-- Testcontainers database) holds none of these senses, and then nothing here was measured and
-- nothing is ruled: every statement below follows this list.
create temp table p50_here as
select count(*) as listed_here from v50_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint;
begin
    select count(*) into c from v50_merge;
    if c <> 37 then raise exception 'v50: % approved pairs, expected 37', c; end if;

    if (select listed_here from p50_here) = 0 then return; end if;

    -- both senses of every pair are here, the keeper is the earlier id, and no pair chains
    select count(*) into c from v50_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v50: % pairs name a sense that no longer exists', c; end if;
    select count(*) into c from v50_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v50: % pairs do not keep the earliest sense id', c; end if;
    select count(*) into c from v50_merge m where exists (select 1 from v50_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v50: % keepers are themselves being merged into another sense', c; end if;

    -- the definitions are still the identical pair of rows the class was found on, one each
    select count(*) into c from v50_merge m
      join public.localized_text a on a.owner_table = 'sense' and a.owner_id = m.merged
           and a.field = 'definition' and a.language = 'pl'
      join public.localized_text b on b.owner_table = 'sense' and b.owner_id = m.keeper
           and b.field = 'definition' and b.language = 'pl'
      where a.content = b.content and btrim(a.content) <> '';
    if c <> 37 then raise exception 'v50: % pairs still state one identical definition, expected 37', c; end if;
    select count(*) into c from v50_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v50: % pairs not carrying exactly one definition each', c; end if;

    -- the ruling's evidence: at least one language answers identically both ways, and the recorded
    -- evidence is exactly the set of languages that still do
    select count(*) into c from v50_merge m where m.which <> (
        select coalesce(string_agg(l.lang, ',' order by l.lang), '(none)')
          from (values ('de'), ('en'), ('pl'), ('uk')) l(lang)
         where (select string_agg(md5(t.text), ',' order by t.text) from public.translation t
                 where t.sense_id = m.merged and t.language = l.lang)
               is not distinct from
               (select string_agg(md5(k.text), ',' order by k.text) from public.translation k
                 where k.sense_id = m.keeper and k.language = l.lang));
    if c <> 0 then raise exception 'v50: % pairs no longer answer identically in the languages the ruling read', c; end if;

    -- what the merge will do, re-measured rather than taken from the review
    select count(*) into c from v50_merge m
      where (select count(*) from public.translation t where t.sense_id = m.merged) = 0;
    if c <> 0 then raise exception 'v50: % merged senses hold no answer rows at all', c; end if;
    select count(*) into c from public.translation t join v50_merge m on m.merged = t.sense_id;
    if c <> 153 then raise exception 'v50: % answer rows on the merged senses, expected the 153 measured', c; end if;
    select count(*) into c from public.translation t join v50_merge m on m.merged = t.sense_id
      where exists (select 1 from public.translation k where k.sense_id = m.keeper
                      and k.language = t.language and k.normalized_text = t.normalized_text);
    if c <> 61 then raise exception 'v50: % answer rows are already on the keeper, expected the 61 measured', c; end if;

    -- a merged sense may not be the only holder of anything: no child hangs on it, no etymology
    -- leaves with it, and no definition in any language leaves that the keeper does not state too
    select count(*) into c from public.sense s join v50_merge m on m.merged = s.id
      where s.hyperonym_id is not null or s.origin is not null;
    if c <> 0 then raise exception 'v50: % merged senses carry a hyperonym or an etymology, which was not measured', c; end if;
    select count(*) into c from public.sense s join v50_merge m on m.merged = s.id
      where exists (select 1 from public.sense k where k.hyperonym_id = s.id);
    if c <> 0 then raise exception 'v50: % senses hang their hyperonym on a sense being merged', c; end if;
    select count(*) into c from public.localized_text lt join v50_merge m on m.merged = lt.owner_id
      where lt.owner_table = 'sense' and not exists (select 1 from public.localized_text k
               where k.owner_table = 'sense' and k.owner_id = m.keeper
                 and k.field = lt.field and k.language = lt.language and k.content = lt.content);
    if c <> 0 then raise exception 'v50: % text rows of a merged sense the keeper does not already state', c; end if;

    -- the attestation that must travel, and the pairs that must not become duplicates on one sense
    select coalesce(sum((select count(*) from public.example x where x.sense_id = m.merged))
                  + sum((select count(*) from public.idiom x where x.sense_id = m.merged))
                  + sum((select count(*) from public.proverb x where x.sense_id = m.merged))
                  + sum((select count(*) from public."quote" x where x.sense_id = m.merged)), 0) into c
      from v50_merge m;
    if c <> 18 then raise exception 'v50: % relations on the merged senses, expected the 18 measured', c; end if;
    select count(*) into c from public.example x join v50_merge m on m.merged = x.sense_id
      where exists (select 1 from public.example y where y.sense_id = m.keeper and y.example = x.example);
    if c <> 0 then raise exception 'v50: % example sentences are already on the keeper', c; end if;
    select count(*) into c from public.synonym s join v50_merge m on m.merged = s.sense_id
      where exists (select 1 from public.synonym k where k.sense_id = m.keeper
                      and k.synonym_id = s.synonym_id)
         or s.synonym_id = m.keeper
         or exists (select 1 from v50_merge n where n.merged = s.synonym_id and n.keeper = m.keeper);
    if c <> 0 then raise exception 'v50: % synonym edges would become a self-link or a repeat on the keeper', c; end if;
    select count(*) into c from public.antonym a join v50_merge m on m.merged = a.sense_id
      where exists (select 1 from public.antonym k where k.sense_id = m.keeper
                      and k.antonym_id = a.antonym_id)
         or a.antonym_id = m.keeper;
    if c <> 0 then raise exception 'v50: % antonym edges would become a self-link or a repeat on the keeper', c; end if;

    -- every claim a merged sense is under is a claim its entry also makes on the keeper, so the
    -- merged article keeps its reader-visible meaning and no entry loses its last one
    select count(*) into c from public.meaning m2 join v50_merge g on g.merged = m2.sense_id;
    if c <> 45 then raise exception 'v50: % meaning rows point at a merged sense, expected the 45 measured', c; end if;
    select count(*) into c from public.meaning m2 join v50_merge g on g.merged = m2.sense_id
      where exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 45 then raise exception 'v50: % merged claims are not also claims on the keeper', c; end if;
    select count(*) into c from (
        select m2.entry_id from public.meaning m2 join v50_merge g on g.merged = m2.sense_id
         group by 1 having not exists (select 1 from public.meaning k
                                        where k.entry_id = m2.entry_id
                                          and k.sense_id not in (select merged from v50_merge))) z;
    if c <> 0 then raise exception 'v50: % entries would be left without a meaning', c; end if;

    raise notice 'v50: % pairs verified against live data as the ruling read them', (select count(*) from v50_merge);
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block: the counts, and everything this file must not touch
-- ---------------------------------------------------------------------------
create temp table v50_state as
select (select count(*) from public.kashubian_entry)   as entries,
       (select count(*) from public.sense)             as senses,
       (select count(*) from public.meaning)           as meanings,
       (select count(*) from public.translation)       as rows_all,
       (select count(*) from public.localized_text)    as texts,
       (select count(*) from public.example)           as examples,
       (select count(*) from public.idiom)             as idioms,
       (select count(*) from public.proverb)           as proverbs,
       (select count(*) from public."quote")           as quotes,
       (select count(*) from public.synonym)           as synonyms,
       (select count(*) from public.antonym)           as antonyms,
       (select count(*) from public.word_form)         as forms,
       -- measured, not assumed: one entry (strzôłka, 19148) numbered its single meaning 2 before
       -- this file ran. It is not one of the entries this merge touches, and the loudness block
       -- requires that this file neither fixes nor repeats that drift.
       (select count(*) from (select entry_id from public.meaning
                               group by 1 having max("position") <> count(*)) d) as non_dense;

-- the answer rows of the merged senses, with the work each one is due: `drop` when the keeper
-- already answers the same key, `move` otherwise
create temp table v50_row as
select t.id, t.sense_id, m.keeper, t.language, t.text, t.normalized_text,
       exists (select 1 from public.translation k where k.sense_id = m.keeper
                 and k.language = t.language and k.normalized_text = t.normalized_text) as do_drop
  from public.translation t join v50_merge m on m.merged = t.sense_id;

create temp table v50_row_unaffected as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v50_merge m where m.merged = t.sense_id);

create temp table v50_relation (tbl text, id bigint, sense_id bigint, keeper bigint, content text);
insert into v50_relation
select 'example', x.id, x.sense_id, m.keeper, x.example
  from public.example x join v50_merge m on m.merged = x.sense_id
union all
select 'idiom', x.id, x.sense_id, m.keeper, x.idiom
  from public.idiom x join v50_merge m on m.merged = x.sense_id
union all
select 'proverb', x.id, x.sense_id, m.keeper, x.proverb
  from public.proverb x join v50_merge m on m.merged = x.sense_id
union all
select 'quote', x.id, x.sense_id, m.keeper, x."quote"
  from public."quote" x join v50_merge m on m.merged = x.sense_id;

create temp table v50_meaning_unaffected as
select m2.id, m2.entry_id, m2.sense_id, m2."position"
  from public.meaning m2
 where not exists (select 1 from v50_merge g where g.merged = m2.sense_id);

-- the articles whose meaning rows change: their positions are re-densified afterwards
create temp table v50_affected as
select distinct m2.entry_id from public.meaning m2 join v50_merge g on g.merged = m2.sense_id;

do $do$
begin
    if (select listed_here from p50_here) = 0 then return; end if;
    raise notice 'v50: % rows to move, % already on the keeper, % relations to carry, % duplicate claims',
        (select count(*) from v50_row where not do_drop), (select count(*) from v50_row where do_drop),
        (select count(*) from v50_relation), (select count(*) from public.meaning
                                               join v50_merge g on g.merged = sense_id);
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the answers: the keeper takes every answer it does not already state; a copy of an answer it
--    does state, byte for byte or under the same search key, is what one sense states once
-- ---------------------------------------------------------------------------
delete from public.translation t
 using v50_merge m
 where t.sense_id = m.merged
   and exists (select 1 from public.translation k where k.sense_id = m.keeper
                 and k.language = t.language and k.normalized_text = t.normalized_text);

update public.translation t
   set sense_id = m.keeper
  from v50_merge m
 where t.sense_id = m.merged;

-- ---------------------------------------------------------------------------
-- 3. the attestation and the edges travel to the keeper: a merge may not lose an example sentence,
--    an idiom or a quotation. Nothing here duplicates: measured 0 collisions, asserted afterwards.
-- ---------------------------------------------------------------------------
update public.example x set sense_id = m.keeper from v50_merge m where x.sense_id = m.merged;
update public.idiom   x set sense_id = m.keeper from v50_merge m where x.sense_id = m.merged;
update public.proverb x set sense_id = m.keeper from v50_merge m where x.sense_id = m.merged;
update public."quote" x set sense_id = m.keeper from v50_merge m where x.sense_id = m.merged;

update public.synonym s set sense_id = m.keeper from v50_merge m where s.sense_id = m.merged;
update public.synonym s set synonym_id = m.keeper from v50_merge m where s.synonym_id = m.merged;
update public.antonym a set sense_id = m.keeper from v50_merge m where a.sense_id = m.merged;
update public.antonym a set antonym_id = m.keeper from v50_merge m where a.antonym_id = m.merged;

-- an edge that one sense now makes a self-link, or the same pair twice, is one edge. Scoped to the
-- senses this merge touched: nothing elsewhere in the corpus is re-written by it.
delete from synonym a using synonym b
 where a.sense_id = b.sense_id and a.synonym_id = b.synonym_id and a.id > b.id
   and (a.sense_id in (select keeper from v50_merge) or a.synonym_id in (select keeper from v50_merge));
delete from synonym a where a.sense_id = a.synonym_id
   and (a.sense_id in (select keeper from v50_merge) or a.synonym_id in (select keeper from v50_merge));
delete from antonym a using antonym b
 where a.sense_id = b.sense_id and a.antonym_id = b.antonym_id and a.id > b.id
   and (a.sense_id in (select keeper from v50_merge) or a.antonym_id in (select keeper from v50_merge));
delete from antonym a where a.sense_id = a.antonym_id
   and (a.sense_id in (select keeper from v50_merge) or a.antonym_id in (select keeper from v50_merge));
delete from example a using example b
 where a.sense_id = b.sense_id and a.example = b.example and a.id > b.id
   and a.sense_id in (select keeper from v50_merge);
delete from idiom a using idiom b
 where a.sense_id = b.sense_id and a.idiom = b.idiom and a.id > b.id
   and a.sense_id in (select keeper from v50_merge);
delete from proverb a using proverb b
 where a.sense_id = b.sense_id and a.proverb = b.proverb and a.id > b.id
   and a.sense_id in (select keeper from v50_merge);
delete from "quote" a using "quote" b
 where a.sense_id = b.sense_id and a."quote" = b."quote" and a.id > b.id
   and a.sense_id in (select keeper from v50_merge);

-- ---------------------------------------------------------------------------
-- 4. the claims: every entry that pointed at the merged copy already points at the keeper, so the
--    duplicate claim goes and the article keeps its meaning; positions are re-densified as V1_0_33
--    and V1_0_34 do, so the reader sees one meaning after another with no gap
-- ---------------------------------------------------------------------------
-- the claims that are due to leave, recorded before they leave so the loudness block can count
-- them instead of restating a number
create temp table v50_meaning_gone as
select m2.id, m2.entry_id, m2.sense_id, g.keeper
  from public.meaning m2 join v50_merge g on g.merged = m2.sense_id;

delete from public.meaning m
 using v50_meaning_gone gone
 where m.id = gone.id
   and exists (select 1 from public.meaning earlier
                where earlier.entry_id = gone.entry_id and earlier.sense_id = gone.keeper);

-- what actually left, recorded afterwards so the loudness block counts a fact rather than restating
-- a number
create temp table v50_meaning_removed as
select g.id from v50_meaning_gone g
 where not exists (select 1 from public.meaning m where m.id = g.id);

with ranked as (
    select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
      from public.meaning m join v50_affected a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 5. the merged senses go. Their definition text leaves with them by V1_0_18's trigger — asserted
--    to be text the keeper states identically — and nothing else refers to them.
-- ---------------------------------------------------------------------------
delete from public.sense s using v50_merge m where s.id = m.merged;

-- ---------------------------------------------------------------------------
-- 6. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if (select listed_here from p50_here) = 0 then return; end if;

    -- the counts a merge of 37 senses into 37 keepers predicts, table by table
    select count(*) into c from public.sense;
    if c <> (select senses from v50_state) - 37 then
        raise exception 'v50: % senses, expected % minus 37', c, (select senses from v50_state);
    end if;
    select count(*) into c from v50_meaning_removed;
    if c <> 45 then raise exception 'v50: % duplicate claims removed, expected the 45 measured', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v50_state) - (select count(*) from v50_meaning_removed) then
        raise exception 'v50: % meaning rows, expected % minus the % duplicate claims',
                c, (select meanings from v50_state), (select count(*) from v50_meaning_removed);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v50_state) - (select count(*) from v50_row where do_drop) then
        raise exception 'v50: % answer rows, expected % minus the % copies the keeper already stated',
                c, (select rows_all from v50_state), (select count(*) from v50_row where do_drop);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v50_state) - 37 then
        raise exception 'v50: % text rows, expected % minus the 37 definitions that left with their sense',
                c, (select texts from v50_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v50_state) then
        raise exception 'v50: % example rows, expected % unchanged — attestation may not be lost',
                c, (select examples from v50_state);
    end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v50_state) then raise exception 'v50: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v50_state) then raise exception 'v50: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v50_state) then raise exception 'v50: % quote rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v50_state) then
        raise exception 'v50: % synonym rows, expected % unchanged — no edge was made a duplicate',
                c, (select synonyms from v50_state);
    end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v50_state) then raise exception 'v50: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v50_state) then
        raise exception 'v50: % entries, expected % unchanged — a merge of senses deletes no headword',
                c, (select entries from v50_state);
    end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v50_state) then raise exception 'v50: % word-form rows, expected unchanged', c; end if;

    -- every answer row that was moved is now the keeper's, byte for byte, with its key
    select count(*) into c from v50_row r
      where not r.do_drop
        and not exists (select 1 from public.translation t where t.id = r.id
                         and t.sense_id = r.keeper and t.language = r.language
                         and t.text = r.text and t.normalized_text = r.normalized_text);
    if c <> 0 then raise exception 'v50: % of the % answers due to move did not arrive on the keeper',
            c, (select count(*) from v50_row where not do_drop); end if;
    -- and nothing else states a merged sense any more
    select count(*) into c from public.translation t join v50_merge m on m.merged = t.sense_id;
    if c <> 0 then raise exception 'v50: % answer rows still belong to a merged sense', c; end if;

    -- the attestation is where the sense is
    select count(*) into c from v50_relation r
      where (r.tbl = 'example' and not exists (select 1 from public.example t
                 where t.id = r.id and t.sense_id = r.keeper and t.example = r.content))
         or (r.tbl = 'idiom' and not exists (select 1 from public.idiom t
                 where t.id = r.id and t.sense_id = r.keeper and t.idiom = r.content))
         or (r.tbl = 'proverb' and not exists (select 1 from public.proverb t
                 where t.id = r.id and t.sense_id = r.keeper and t.proverb = r.content))
         or (r.tbl = 'quote' and not exists (select 1 from public."quote" t
                 where t.id = r.id and t.sense_id = r.keeper and t."quote" = r.content));
    if c <> 0 then raise exception 'v50: % relations did not travel to their keeper', c; end if;

    -- the three pairs the owner read by name are one sense with both wordings and the attestation
    select count(*) into c from public.translation where sense_id = 32177
      and (language, text) in (('pl','oznajmujący (orzekający) tryb'),('pl','tryb orzekający (oznajmujący)'),
                               ('de','Indikativ (Grammatik)'),('en','indicative mood (grammar)'),
                               ('uk','дійсний спосіб (грам.)'));
    if c <> 5 then raise exception 'v50: the indicative sense holds % of its five answers, expected 5', c; end if;
    select count(*) into c from public.example where sense_id = 32177;
    if c <> 2 then raise exception 'v50: the indicative sense holds % example sentences, expected both 2', c; end if;
    select count(*) into c from public.translation where sense_id = 32178
      and (language, text) in (('pl','rozkazujący tryb'),('pl','tryb rozkazujący'),
                               ('de','Imperativ; Befehlsform (Grammatik)'),('en','imperative mood (grammar)'),
                               ('uk','наказовий спосіб (грам.)'));
    if c <> 5 then raise exception 'v50: the imperative sense holds % of its five answers, expected 5', c; end if;
    select count(*) into c from public.translation where sense_id = 33699
      and (language, text) in (('pl','knieć błotna'),('pl','kaczeniec błotny'),
                               ('de','Sumpfdotterblume (Caltha palustris)'),('en','marsh marigold (Caltha palustris)'),
                               ('uk','калюжниця болотяна (Caltha palustris)'));
    if c <> 5 then raise exception 'v50: the Caltha sense holds % of its five answers, expected 5', c; end if;
    if not exists (select 1 from public.idiom where sense_id = 11125 and idiom = 'diabłowé pazurë [kura, Sychta]') then
        raise exception 'v50: the pazura idiom did not travel to the sense it illustrates';
    end if;

    -- the merged senses are gone and no reference is left dangling
    select count(*) into c from v50_merge m where exists (select 1 from public.sense s where s.id = m.merged);
    if c <> 0 then raise exception 'v50: % merged senses survived the merge', c; end if;
    select count(*) into c from public.meaning m2 where not exists (select 1 from public.sense s where s.id = m2.sense_id);
    if c <> 0 then raise exception 'v50: % meaning rows point at a sense that is gone', c; end if;
    select count(*) into c from public.localized_text lt where lt.owner_table = 'sense'
      and not exists (select 1 from public.sense s where s.id = lt.owner_id);
    if c <> 0 then raise exception 'v50: % definition rows outlive their sense', c; end if;

    -- every keeper still states its own definition, and every entry still states its meanings in
    -- one dense sequence with no repeated position
    select count(*) into c from v50_merge m
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = m.keeper
           and lt.field = 'definition' and lt.language = 'pl';
    if c <> 37 then raise exception 'v50: % keepers no longer state their definition, expected 37', c; end if;
    -- no entry this file touched numbers its meanings with a gap or a repeat
    select count(*) into c from (
        select m.entry_id, "position", count(*) n from public.meaning m
          join v50_affected a on a.entry_id = m.entry_id
         group by 1,2 having count(*) > 1) d;
    if c <> 0 then raise exception 'v50: % (entry, position) pairs are claimed twice', c; end if;
    select count(*) into c from (
        select m.entry_id, max(m."position") mx, count(*) n from public.meaning m
          join v50_affected a on a.entry_id = m.entry_id
         group by 1 having max(m."position") <> count(*)) g;
    if c <> 0 then raise exception 'v50: % touched entries do not number their meanings densely', c; end if;
    -- and the one entry that was not numbered densely before (measured in v50_state) is the only
    -- one that is not numbered densely now: this file neither fixed nor broke what it did not touch
    select count(*) into c from (select entry_id from public.meaning
                                  group by 1 having max("position") <> count(*)) d;
    if c <> (select non_dense from v50_state) then
        raise exception 'v50: % entries number their meanings with a gap, expected the % measured before',
                c, (select non_dense from v50_state);
    end if;
    select count(*) into c from (select a.entry_id from v50_affected a
      where not exists (select 1 from public.meaning m2 where m2.entry_id = a.entry_id)) z;
    if c <> 0 then raise exception 'v50: % touched entries were left without a meaning', c; end if;

    -- every search key still matches its text (the invariant V1_0_47 guards)
    select count(*) into c from public.translation where normalized_text is distinct from public.normalize_text(text);
    if c <> 0 then raise exception 'v50: % answer rows carry a key that does not match their text', c; end if;

    -- nothing outside the merged senses changed, byte for byte (the v42/v48/v49 proof)
    select count(*) into c from v50_row_unaffected u join public.translation t using (id)
      where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
         or t.sense_id is distinct from u.sense_id or t.language is distinct from u.language;
    if c <> 0 then raise exception 'v50: % answer rows outside the merges changed', c; end if;
    select count(*) into c from v50_row_unaffected u
      where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v50: % answer rows outside the merges disappeared', c; end if;
    select count(*) into c from v50_meaning_unaffected u join public.meaning m2 using (id)
      where m2.entry_id is distinct from u.entry_id or m2.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v50: % meaning rows outside the merges changed', c; end if;
    select count(*) into c from v50_meaning_unaffected u
      where not exists (select 1 from public.meaning m2 where m2.id = u.id);
    if c <> 0 then raise exception 'v50: % meaning rows outside the merges disappeared', c; end if;
    -- a position may change; an entry's claim on a sense it keeps may not
    select count(*) into c from v50_meaning_unaffected u
      where not exists (select 1 from public.meaning m2 where m2.id = u.id
                         and m2.entry_id = u.entry_id and m2.sense_id = u.sense_id);
    if c <> 0 then raise exception 'v50: % untouched meaning claims were re-pointed', c; end if;

    raise notice 'v50: % senses merged into % keepers, % answers kept as extra wordings, % relations carried, % duplicate claims removed; senses % meanings % answers %',
            37, 37, (select count(*) from v50_row where not do_drop),
            (select count(*) from v50_relation),
            (select count(*) from v50_meaning_removed),
            (select count(*) from public.sense),
            (select count(*) from public.meaning),
            (select count(*) from public.translation);
end
$do$;
