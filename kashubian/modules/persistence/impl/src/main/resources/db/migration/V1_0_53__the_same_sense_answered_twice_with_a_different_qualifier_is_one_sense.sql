-- Re-wording-adjacent class: the near-duplicate pairs (dictionary/db/audit/near-duplicate-pairs.csv,
-- 90 pairs measured on live 1.0.52). The owner ruled the class 2026-12-31 (D31): **merge the tier-2
-- shape only** — 19 pairs — and leave tier 3 (71 pairs whose answers overlap without being the same
-- set) to the re-wording batches, where each pair is read against its own material.
--
-- The shape, measured: two senses of one entry state one identical Polish definition, and in at least
-- one language their answer sets are the same set of words once a parenthetical qualifier is dropped.
-- V1_0_50 merged the version of this where the answer rows were byte-identical; measured again after
-- that merge, that tier is now empty (0 pairs), and what the strict test misses is exactly this: the
-- two senses differ only in what the author wrote inside brackets — `lügen` vs `lügen
-- (veraltet/gehoben)`, `to love` vs `to love (medical/formal)`, `Falle (Mausefalle)` vs `Falle`,
-- `active voice (grammar)` vs `active voice`. A qualifier is a note about register, domain or usage;
-- it is not a second meaning, so the two senses are one sense.
--
-- Nothing here deletes a wording: the keeper takes every answer it does not already state under the
-- corpus's own search key, so `łgac` ends with both `lügen` and `lügen (veraltet/gehoben)`, `łapica`
-- with `Falle (Mausefalle)` and `Falle` plus `sidła`, `jałowica` with `jałowica` and `jałówka`. What
-- leaves is the duplicate sense and its copy of the definition.
--
--   czesta      16418 into 9832   (en)  feast/banquet = banquet/feast; a quotation travels
--   czó(ł)!     45674 into 107    (de)  cicho!/still! = cyt!/still! — see the note below
--   inwerter    43915 into 43914  (en)  inverter (electrical engineering) = inverter (electrical
--                                       engineering): the same device, falownik / inwerter
--   jałowica    33391 into 296    (en,uk) heifer (young cow that has not calved) = heifer (young
--                                       cow); the keeper already stated this answer twice itself
--   kùpno       29272 into 2258   (en)  purchase; buying = purchase; buying (zakup / kupno)
--   leszczënowi 38813 into 38812  (uk)  ліщиновий = ліщиновий (laskowy / leszczynowy)
--   miãtëchno   42623 into 42622  (en)  very softly = very softly (mięciutko / mięciuchno)
--   miłowac     35405 into 4041   (uk)  кохати; любити = loves in both orders (kochać / miłować)
--   napiersnik  44638 into 44237  (de)  BH; Büstenhalter = Büstenhalter; BH (stanik / biustonosz)
--   pënka       38403 into 13342  (en)  penis (medical/formal) = penis (anatomy) (prącie / penis)
--   rajk        17142 into 3452   (uk)  сват (заст.) = сват… (dziewosłęb / swat)
--   stanik      44637 into 23085  (de)  BH; Büstenhalter = Büstenhalter; BH
--   stôrożëtny  45958 into 45957  (de,uk) antik; altertümlich = antik; altertümlich (the antique
--                                       Rome qualifier only)
--   òdsebny ùstôw 44205 into 44195 (en,uk) active voice = active voice (grammar) (czynna strona)
--   ùzdrzec     41406 into 10232  (de)  sehen; erblicken = erblicken; sehen (gehoben)
--   łapica      40276 into 2788   (de,en) Falle / snare; trap = Falle (Mausefalle) / trap: one trap
--   łgac        35488 into 2905   (de)  lügen (veraltet/gehoben) = lügen: one verb, two registers
--   zarëbic     46111 into 46110  (de,en,uk) mit Fischen besetzen (Teich/Fluss) = … (Gewässer)
--
-- One merged sense belongs to two pairs: entry 95 `czó(ł)! / czu(ł)!` has three senses meaning "be
-- quiet", and 45674 is a near-duplicate of both 107 (in de) and 45673 (in en). Its material goes to
-- the earliest sense of the article, which is where V1_0_50's rule points; the guard proves that both
-- keepers are claimed by exactly the entries that claim 45674, so no article loses a meaning by that
-- choice. The pair (107, 45673) is tier 3 — their answers overlap without being the same set — so
-- those two senses stay apart, for a drafting batch to read. That entry is the one place this file
-- leaves a still-duplicated meaning, and it is recorded, not hidden.
--
-- Measured on live 1.0.52 before writing any of this, and re-measured by the guards below: 74 answer
-- rows sit on the merged senses — 6 of them are copies of an answer the keeper already states under
-- the same key and go, 68 move; 18 senses leave and their 18 definition rows with them, every one of
-- them text the destination states identically (the 19 pairs share 18 merged senses — see above); 20 meaning rows are duplicate claims of entries that already claim
-- the keeper, and every touched article keeps at least one meaning; 7 example sentences and 1
-- quotation travel and none of them is already on the keeper; no merged sense carries a hyperonym, an
-- etymology, a synonym or an antonym edge, and none holds a child.

-- ---------------------------------------------------------------------------
-- 0. what was ruled, and where each merged sense's material goes
-- ---------------------------------------------------------------------------
create temp table v53_merge (keeper bigint not null, merged bigint not null, which text not null);
insert into v53_merge (keeper, merged, which) values
    (9832  , 16418 , 'en'),      -- czesta (14405)
    (107   , 45674 , 'de'),      -- czó(ł)! / czu(ł)! (95)
    (45673 , 45674 , 'en'),      -- czó(ł)! / czu(ł)! (95)
    (43914 , 43915 , 'en'),      -- inwerter (34846)
    (296   , 33391 , 'en,uk'),      -- jałowica (249)
    (2258  , 29272 , 'en'),      -- kùpno (1973)
    (38812 , 38813 , 'uk'),      -- leszczënowi (32070)
    (42622 , 42623 , 'en'),      -- miãtëchno (34110)
    (4041  , 35405 , 'uk'),      -- miłowac (3544)
    (44237 , 44638 , 'de'),      -- napiersnik (34980)
    (13342 , 38403 , 'en'),      -- pënka (9847)
    (3452  , 17142 , 'uk'),      -- rajk (3027)
    (23085 , 44637 , 'de'),      -- stanik (11311)
    (45957 , 45958 , 'de,uk'),      -- stôrożëtny (35993)
    (46110 , 46111 , 'de,en,uk'),      -- zarëbic (36071)
    (44195 , 44205 , 'en,uk'),      -- òdsebny ùstôw (34962)
    (10232 , 41406 , 'de'),      -- ùzdrzec (8993)
    (2788  , 40276 , 'de,en'),      -- łapica (2420)
    (2905  , 35488 , 'de');     -- łgac (2527);

-- the destination of a merged sense: the earliest keeper it was ruled into
create temp table v53_dest as
select merged, min(keeper) as keeper from v53_merge group by merged;

-- whether this database is the corpus the ruling read. An unseeded schema (CI, a spec's
-- Testcontainers database) holds none of these senses, and then nothing here was measured and
-- nothing is ruled: every statement below follows this list.
create temp table p53_here as
select count(*) as listed_here from v53_merge m join public.sense s on s.id = m.merged;

-- the answer rows of the merged senses, with the work each one is due: `drop` when the destination
-- already answers the same key, `move` otherwise
create temp table v53_row as
select t.id, t.sense_id, d.keeper, t.language, t.text, t.normalized_text,
       exists (select 1 from public.translation k where k.sense_id = d.keeper
                 and k.language = t.language and k.normalized_text = t.normalized_text) as do_drop
  from public.translation t join v53_dest d on d.merged = t.sense_id;

-- what the two sides of a pair answer in each language, with the bracketed qualifiers removed: the
-- evidence for the merge, recomputed rather than copied from the sheet
create temp table v53_tok as
select t.sense_id, t.language,
       public.normalize_text(btrim(regexp_replace(p.part, '\s*\([^)]*\)', '', 'g'))) as tok
  from public.translation t, lateral unnest(string_to_array(t.text, ';')) as p(part)
 where btrim(regexp_replace(p.part, '\s*\([^)]*\)', '', 'g')) <> '';

create temp table v53_lang as
select m.keeper, m.merged, l.language,
       (select count(*) from public.translation t where t.sense_id = m.merged and t.language = l.language) > 0
         and (select count(*) from public.translation t where t.sense_id = m.keeper and t.language = l.language) > 0
         and (select string_agg(md5(t.text), ',' order by t.text) from public.translation t
               where t.sense_id = m.merged and t.language = l.language)
           is not distinct from
           (select string_agg(md5(t.text), ',' order by t.text) from public.translation t
               where t.sense_id = m.keeper and t.language = l.language) as raw_identical,
       (select count(*) from v53_tok where sense_id = m.merged and language = l.language) > 0
         and (select count(*) from v53_tok where sense_id = m.keeper and language = l.language) > 0
         and (select string_agg(tok, ',' order by tok) from (select distinct tok from v53_tok
                where sense_id = m.merged and language = l.language) x)
           is not distinct from
           (select string_agg(tok, ',' order by tok) from (select distinct tok from v53_tok
                where sense_id = m.keeper and language = l.language) y) as stripped_identical
  from v53_merge m
  join (values ('de'), ('en'), ('pl'), ('uk')) l(language) on true;

do $do$
declare c bigint;
begin
    select count(*) into c from v53_merge;
    if c <> 19 then raise exception 'v53: % approved pairs, expected 19', c; end if;

    if (select listed_here from p53_here) = 0 then return; end if;

    -- both senses of every pair are here, the keeper is the earlier id, no keeper is itself merged,
    -- and a sense ruled into two keepers is claimed by exactly the entries claiming those keepers,
    -- so sending its material to the earliest of them strands nothing
    select count(*) into c from v53_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v53: % pairs name a sense that no longer exists', c; end if;
    select count(*) into c from v53_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v53: % pairs do not keep the earliest sense id', c; end if;
    select count(*) into c from v53_merge m where exists (select 1 from v53_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v53: % keepers are themselves being merged into another sense', c; end if;
    select count(*) into c from v53_merge m
      join public.meaning e on e.sense_id = m.keeper
      where (select count(*) from v53_merge k where k.merged = m.merged) > 1
        and not exists (select 1 from public.meaning k where k.entry_id = e.entry_id and k.sense_id = m.merged);
    if c <> 0 then raise exception 'v53: % keepers of a twice-merged sense are claimed by an entry that does not claim it', c; end if;

    -- the definitions are still the identical pair of rows the class was found on, one each
    select count(*) into c from v53_merge m
      join public.localized_text a on a.owner_table = 'sense' and a.owner_id = m.merged
           and a.field = 'definition' and a.language = 'pl'
      join public.localized_text b on b.owner_table = 'sense' and b.owner_id = m.keeper
           and b.field = 'definition' and b.language = 'pl'
      where a.content = b.content and btrim(a.content) <> '';
    if c <> 19 then raise exception 'v53: % pairs still state one identical definition, expected all 19', c; end if;
    select count(*) into c from v53_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v53: % pairs not carrying exactly one definition each', c; end if;

    -- the ruling's evidence: the languages named are exactly the ones where the two sides answer the
    -- same words once a bracketed qualifier is dropped — and none of them is byte-identical, which
    -- would be the tier V1_0_50 already merged
    select count(*) into c from v53_merge m where m.which <> (
        select coalesce(string_agg(l.language, ',' order by l.language), '(none)')
          from v53_lang l where l.keeper = m.keeper and l.merged = m.merged and l.stripped_identical);
    if c <> 0 then raise exception 'v53: % pairs no longer answer the same words without their qualifiers in the languages the ruling read', c; end if;
    select count(*) into c from (select keeper, merged from v53_lang group by 1,2 having bool_or(raw_identical)) z;
    if c <> 0 then raise exception 'v53: % pairs are answered byte-identically, a shape V1_0_50 merged and this one must not repeat', c; end if;

    -- what the merge will do, re-measured rather than taken from the review
    select count(*) into c from v53_row;
    if c <> 74 then raise exception 'v53: % answer rows on the merged senses, expected the 74 measured', c; end if;
    select count(*) into c from v53_row where do_drop;
    if c <> 6 then raise exception 'v53: % answers the destination already states, expected the 6 measured', c; end if;
    select count(*) into c from v53_row r where not r.do_drop
      and exists (select 1 from public.translation k where k.sense_id = r.keeper
                    and k.language = r.language and k.text = r.text);
    if c <> 0 then raise exception 'v53: % answers that would land as a text the destination states, which the unique index forbids', c; end if;
    select count(*) into c from (select r.keeper, r.language, r.text from v53_row r where not r.do_drop
                                  group by 1,2,3 having count(*) > 1) z;
    if c <> 0 then raise exception 'v53: % answers would land as the same text on one sense', c; end if;
    select count(*) into c from v53_merge m
      where not exists (select 1 from public.translation t where t.sense_id = m.merged);
    if c <> 0 then raise exception 'v53: % merged senses hold no answer rows at all — the class was found on answers', c; end if;

    -- a merged sense may not be the only holder of anything: no child hangs on it, no etymology
    -- leaves with it, and no text leaves that the keeper does not state too
    select count(*) into c from public.sense s join v53_merge m on m.merged = s.id
      where s.hyperonym_id is not null or s.origin is not null;
    if c <> 0 then raise exception 'v53: % merged senses carry a hyperonym or an etymology, which was not measured', c; end if;
    select count(*) into c from public.sense k
      where k.hyperonym_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % senses hang their hyperonym on a sense being merged', c; end if;
    select count(*) into c from public.localized_text lt join v53_dest d on d.merged = lt.owner_id
      where lt.owner_table = 'sense' and not exists (select 1 from public.localized_text k
               where k.owner_table = 'sense' and k.owner_id = d.keeper
                 and k.field = lt.field and k.language = lt.language and k.content = lt.content);
    if c <> 0 then raise exception 'v53: % text rows of a merged sense the destination does not already state', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.owner_id in (select merged from v53_merge);
    if c <> (select count(*) from v53_dest) then
        raise exception 'v53: % text rows on merged senses, expected one definition per merged sense', c;
    end if;

    -- the attestation that must travel, and the edges: measured none, so nothing may appear
    select coalesce(sum((select count(*) from public.example x where x.sense_id = d.merged))
                  + sum((select count(*) from public.idiom x where x.sense_id = d.merged))
                  + sum((select count(*) from public.proverb x where x.sense_id = d.merged))
                  + sum((select count(*) from public."quote" x where x.sense_id = d.merged)), 0) into c
      from v53_dest d;
    if c <> 8 then raise exception 'v53: % relations on the merged senses, expected the 8 measured (7 examples, 1 quotation)', c; end if;
    select count(*) into c from public.example x join v53_dest d on d.merged = x.sense_id
      where exists (select 1 from public.example y where y.sense_id = d.keeper and y.example = x.example);
    if c <> 0 then raise exception 'v53: % example sentences are already on the destination', c; end if;
    select count(*) into c from public."quote" x join v53_dest d on d.merged = x.sense_id
      where exists (select 1 from public."quote" y where y.sense_id = d.keeper and y."quote" = x."quote");
    if c <> 0 then raise exception 'v53: % quotations are already on the destination', c; end if;
    select count(*) into c from public.synonym s
      where s.sense_id in (select merged from v53_merge) or s.synonym_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % synonym edges touch a merged sense; none was measured, so an unmeasured edge may not be moved', c; end if;
    select count(*) into c from public.antonym a
      where a.sense_id in (select merged from v53_merge) or a.antonym_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % antonym edges touch a merged sense; none was measured', c; end if;

    -- every claim a merged sense is under is a claim its entry also makes on the destination, so no
    -- article loses a meaning and none loses its last one
    select count(*) into c from public.meaning m2
      where m2.sense_id in (select merged from v53_merge);
    if c <> 20 then raise exception 'v53: % meaning rows point at a merged sense, expected the 20 measured', c; end if;
    select count(*) into c from public.meaning m2 join v53_dest d on d.merged = m2.sense_id
      where not exists (select 1 from public.meaning k
                         where k.entry_id = m2.entry_id and k.sense_id = d.keeper);
    if c <> 0 then raise exception 'v53: % merged claims are not also claims on the destination', c; end if;
    select count(*) into c from (
        select m2.entry_id from public.meaning m2 where m2.sense_id in (select merged from v53_merge)
         group by 1 having not exists (select 1 from public.meaning k
                                        where k.entry_id = m2.entry_id
                                          and k.sense_id not in (select merged from v53_merge))) z;
    if c <> 0 then raise exception 'v53: % entries would be left without a meaning', c; end if;

    -- no article numbers its meanings so high that the re-numbering block below would land on it
    select count(*) into c from (
        select m.entry_id from public.meaning m
         where m.entry_id in (select entry_id from public.meaning
                               where sense_id in (select merged from v53_merge))
         group by 1 having max(m."position") >= 1000) z;
    if c <> 0 then raise exception 'v53: % articles number their meanings at or above 1000, where the re-numbering would land', c; end if;

    raise notice 'v53: % pairs verified against live data as the ruling read them: % answers move, % are copies the destination states, % definitions shared, % duplicate claims, % relations to carry',
            (select count(*) from v53_merge),
            (select count(*) from v53_row where not do_drop), (select count(*) from v53_row where do_drop),
            (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
              and lt.owner_id in (select merged from v53_merge)),
            (select count(*) from public.meaning where sense_id in (select merged from v53_merge)),
            (select count(*) from public.example x where x.sense_id in (select merged from v53_merge))
          + (select count(*) from public."quote" x where x.sense_id in (select merged from v53_merge));
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before: the counts, and everything this file must not touch
-- ---------------------------------------------------------------------------
create temp table v53_state as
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
       (select count(*) from public.word_form)         as forms;

create temp table v53_row_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v53_dest d where d.merged = t.sense_id);

create temp table v53_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not (lt.owner_table = 'sense' and lt.owner_id in (select merged from v53_merge));

create temp table v53_example_untouched as
select x.id, x.sense_id, x.example from public.example x
 where not exists (select 1 from v53_dest d where d.merged = x.sense_id);

create temp table v53_quote_untouched as
select q.id, q.sense_id, q."quote" from public."quote" q
 where not exists (select 1 from v53_dest d where d.merged = q.sense_id);

create temp table v53_meaning_untouched as
select m2.id, m2.entry_id, m2.sense_id, m2."position" from public.meaning m2
 where m2.sense_id not in (select merged from v53_merge);

-- the sentences that travel, recorded before they move so the loudness block can follow each one
create temp table v53_relation (tbl text, id bigint, keeper bigint, content text);
insert into v53_relation
select 'example', x.id, d.keeper, x.example from public.example x join v53_dest d on d.merged = x.sense_id
union all
select 'quote', q.id, d.keeper, q."quote" from public."quote" q join v53_dest d on d.merged = q.sense_id;

-- the articles whose meaning rows change: their positions are re-densified afterwards
create temp table v53_def as
select distinct d.merged, d.keeper, lt.content
  from v53_dest d
  join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.merged
       and lt.field = 'definition' and lt.language = 'pl';

create temp table v53_affected as
select distinct m2.entry_id from public.meaning m2 where m2.sense_id in (select merged from v53_merge);

-- ---------------------------------------------------------------------------
-- 2. the answers: the destination takes every answer it does not already state; a copy of an answer
--    it does state under the same search key is what one sense states once
-- ---------------------------------------------------------------------------
delete from public.translation t
 using v53_dest d
 where t.sense_id = d.merged
   and exists (select 1 from public.translation k where k.sense_id = d.keeper
                 and k.language = t.language and k.normalized_text = t.normalized_text);

update public.translation t
   set sense_id = d.keeper
  from v53_dest d
 where t.sense_id = d.merged;

-- ---------------------------------------------------------------------------
-- 3. the attestation travels. Measured 0 duplicates, asserted below: no sentence is lost and none
--    is stated twice on one sense.
-- ---------------------------------------------------------------------------
update public.example x set sense_id = d.keeper from v53_dest d where x.sense_id = d.merged;
update public."quote" q set sense_id = d.keeper from v53_dest d where q.sense_id = d.merged;

-- ---------------------------------------------------------------------------
-- 4. the claims: every entry that pointed at the merged copy already points at the destination, so
--    the duplicate claim goes and the article keeps its meaning; positions are re-densified as
--    V1_0_33 / V1_0_34 / V1_0_50 do, so the reader sees one meaning after another with no gap
-- ---------------------------------------------------------------------------
create temp table v53_meaning_gone as
select m2.id, m2.entry_id, m2.sense_id, d.keeper
  from public.meaning m2 join v53_dest d on d.merged = m2.sense_id;

delete from public.meaning m
 using v53_meaning_gone gone
 where m.id = gone.id
   and exists (select 1 from public.meaning earlier
                where earlier.entry_id = gone.entry_id and earlier.sense_id = gone.keeper);

create temp table v53_meaning_removed as
select g.id from v53_meaning_gone g
 where not exists (select 1 from public.meaning m where m.id = g.id);

-- positions are moved to a high block first and then lowered into place, because the unique index on
-- (entry_id, position) is checked row by row and a re-numbering shifts several rows at once, while
-- ck_meaning_position_positive forbids the negative trick V1_0_33 used before that check existed
with ranked as (
    select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) + 1000 as np
      from public.meaning m join v53_affected a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

with ranked as (
    select m.id, m."position" - 1000 as np
      from public.meaning m join v53_affected a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 5. the merged senses go. Their definition text leaves with them by V1_0_18's trigger — asserted
--    to be text the destination states identically — and nothing else refers to them.
-- ---------------------------------------------------------------------------
delete from public.sense s using v53_merge m where s.id = m.merged;

-- ---------------------------------------------------------------------------
-- 6. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if (select listed_here from p53_here) = 0 then return; end if;

    -- the counts a merge of 18 senses into 19 keepers predicts, table by table
    select count(*) into c from public.sense;
    if c <> (select senses from v53_state) - 18 then
        raise exception 'v53: % senses, expected % minus the 18 measured merged senses', c, (select senses from v53_state);
    end if;
    select count(*) into c from v53_meaning_removed;
    if c <> 20 then raise exception 'v53: % duplicate claims removed, expected the 20 measured', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v53_state) - (select count(*) from v53_meaning_removed) then
        raise exception 'v53: % meaning rows, expected % minus the % duplicate claims',
                c, (select meanings from v53_state), (select count(*) from v53_meaning_removed);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v53_state) - (select count(*) from v53_row where do_drop) then
        raise exception 'v53: % answer rows, expected % minus the % copies the destination already stated',
                c, (select rows_all from v53_state), (select count(*) from v53_row where do_drop);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v53_state) - (select count(*) from v53_dest) then
        raise exception 'v53: % text rows, expected % minus the % definitions that left with their senses',
                c, (select texts from v53_state), (select count(*) from v53_dest);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v53_state) then
        raise exception 'v53: % example rows, expected % unchanged — attestation may not be lost',
                c, (select examples from v53_state);
    end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v53_state) then
        raise exception 'v53: % quotation rows, expected unchanged — one travels, none is lost', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v53_state) then raise exception 'v53: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v53_state) then raise exception 'v53: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v53_state) then raise exception 'v53: % synonym rows, expected unchanged — no edge was touched', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v53_state) then raise exception 'v53: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v53_state) then
        raise exception 'v53: % entries, expected % unchanged — a merge of senses deletes no headword',
                c, (select entries from v53_state);
    end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v53_state) then raise exception 'v53: % word-form rows, expected unchanged', c; end if;

    -- every answer row that was moved is now the destination's, byte for byte, with its key
    select count(*) into c from v53_row r
      where not r.do_drop
        and not exists (select 1 from public.translation t where t.id = r.id
                         and t.sense_id = r.keeper and t.language = r.language
                         and t.text = r.text and t.normalized_text = r.normalized_text);
    if c <> 0 then raise exception 'v53: % answers did not reach their destination byte for byte', c; end if;
    select count(*) into c from v53_row r
      where r.do_drop and exists (select 1 from public.translation t where t.id = r.id);
    if c <> 0 then raise exception 'v53: % duplicate answers remain', c; end if;
    -- the two wordings the merge brings together are both there: a qualifier never deletes a word
    if not exists (select 1 from public.translation where sense_id = 2905 and language = 'de'
                   and text = 'lügen (veraltet/gehoben)') then
        raise exception 'v53: the register-marked answer left the sense that was kept';
    end if;
    if not exists (select 1 from public.translation where sense_id = 2905 and language = 'de'
                   and text = 'lügen') then
        raise exception 'v53: the plain answer left the sense that was kept';
    end if;
    if not exists (select 1 from public.translation where sense_id = 2788 and language = 'pl'
                   and text = 'sidła') then
        raise exception 'v53: the snare wording left the trap sense';
    end if;

    -- the attestation is where it belongs, and every merged sense is gone from every table
    select count(*) into c from v53_relation r
      where r.tbl = 'example' and not exists (select 1 from public.example x
                where x.id = r.id and x.sense_id = r.keeper)
         or r.tbl = 'quote' and not exists (select 1 from public."quote" q
                where q.id = r.id and q.sense_id = r.keeper);
    if c <> 0 then raise exception 'v53: % sentences did not reach the sense the ruling names', c; end if;
    select count(*) into c from public.translation t where t.sense_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % answers still sit on a merged sense', c; end if;
    select count(*) into c from public.meaning m2 where m2.sense_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % meaning rows still point at a merged sense', c; end if;
    select count(*) into c from public.localized_text lt where lt.owner_table = 'sense'
      and lt.owner_id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % text rows still belong to a merged sense', c; end if;
    select count(*) into c from public.sense s where s.id in (select merged from v53_merge);
    if c <> 0 then raise exception 'v53: % merged senses remain', c; end if;
    select count(*) into c from public.sense s where s.id in (select keeper from v53_merge);
    if c <> 19 then raise exception 'v53: % keeper senses remain, expected all 19 — a merge keeps the earliest sense', c; end if;

    -- what the merge was for: the article states one meaning, and states both wordings of it
    select count(*) into c from v53_def d
      where exists (select 1 from public.localized_text b where b.owner_table = 'sense'
                      and b.owner_id = d.keeper and b.field = 'definition' and b.language = 'pl'
                      and b.content = d.content);
    if c <> (select count(*) from v53_def) then
        raise exception 'v53: % senses are no longer defined by the sentence their article states', c;
    end if;

    -- no sense is left without exactly one definition, and no answer row carries a wrong key
    select count(*) into c from public.sense s
      where (select count(*) from public.localized_text lt
              where lt.owner_table = 'sense' and lt.owner_id = s.id
                and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v53: % senses do not hold exactly one definition', c; end if;
    select count(*) into c from public.translation where normalized_text is distinct from public.normalize_text(text);
    if c <> 0 then raise exception 'v53: % answer rows carry a key that does not match their text', c; end if;

    -- the meanings of a touched article are numbered one after another with no gap
    select count(*) into c from (
        select m.entry_id from public.meaning m join v53_affected a using (entry_id)
         group by 1 having min(m."position") <> 1 or max(m."position") <> count(*)) z;
    if c <> 0 then raise exception 'v53: % touched articles do not number their meanings from 1 with no gap', c; end if;
    -- and nothing outside them was re-numbered: an article this merge does not reach keeps its
    -- numbering, and a row of a touched article keeps the claim it states, only its place changes
    select count(*) into c from v53_meaning_untouched u join public.meaning m using (id)
      where m.entry_id is distinct from u.entry_id or m.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v53: % meaning rows outside the merge state a different claim', c; end if;
    select count(*) into c from v53_meaning_untouched u join public.meaning m using (id)
      where m."position" is distinct from u."position"
        and not exists (select 1 from v53_affected a where a.entry_id = u.entry_id);
    if c <> 0 then raise exception 'v53: % meaning rows of an article the merge does not reach were re-numbered', c; end if;
    select count(*) into c from v53_meaning_untouched u
      where not exists (select 1 from public.meaning m where m.id = u.id);
    if c <> 0 then raise exception 'v53: % meaning rows outside the merge disappeared', c; end if;

    -- nothing outside the ruled rows changed, byte for byte (the v42/v48/v49/v50/v51/v52 proof)
    select count(*) into c from v53_row_untouched u join public.translation t using (id)
      where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
         or t.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v53: % answer rows outside the merge changed', c; end if;
    select count(*) into c from v53_row_untouched u
      where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v53: % answer rows outside the merge disappeared', c; end if;
    select count(*) into c from v53_text_untouched u join public.localized_text lt using (id)
      where lt.content is distinct from u.content or lt.owner_id is distinct from u.owner_id;
    if c <> 0 then raise exception 'v53: % text rows outside the merge changed', c; end if;
    select count(*) into c from v53_text_untouched u
      where not exists (select 1 from public.localized_text lt where lt.id = u.id);
    if c <> 0 then raise exception 'v53: % text rows outside the merge disappeared', c; end if;
    select count(*) into c from v53_example_untouched u join public.example x using (id)
      where x.example is distinct from u.example or x.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v53: % example rows outside the merge changed', c; end if;
    select count(*) into c from v53_quote_untouched u join public."quote" q using (id)
      where q."quote" is distinct from u."quote" or q.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v53: % quotations outside the merge changed', c; end if;

    raise notice 'v53: % pairs merged, % answers moved, % duplicate answers removed, % definitions left with their sense, % duplicate claims removed, % sentences re-attached; senses % answers % texts %',
            (select count(*) from v53_merge),
            (select count(*) from v53_row where not do_drop), (select count(*) from v53_row where do_drop),
            (select count(*) from v53_dest), (select count(*) from v53_meaning_removed),
            (select count(*) from v53_relation),
            (select count(*) from public.sense),
            (select count(*) from public.translation),
            (select count(*) from public.localized_text);
end
$do$;
