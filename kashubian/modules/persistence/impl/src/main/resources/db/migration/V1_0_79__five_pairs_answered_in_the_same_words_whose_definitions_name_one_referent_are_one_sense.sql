-- The answer-identical queue (batch 08a, dictionary/db/audit/answer-identical-batch-08a-decisions.csv):
-- pairs that answer in byte-identical words while their definitions differ in wording. The owner's “go”
-- (D57, 2027-01-02) ruled this class of action: judge each pair from its own definitions — if the two
-- definitions name one referent the pair is one sense and merges into the earlier sense by the
-- V1_0_50/V1_0_58 mechanic; if they name different referents both stay.
--
-- Measured on 1.0.78 and ruled: 25 units. FIVE are one referent stated twice and merge:
--   arcybiskùpstwò  46407 → 1103  (entry 978)  — the archbishop's office and dignity; the newer text is a
--       deliberate enrichment (adds władza, excludes the territorial reading), so the keeper keeps its id but
--       ADOPTS the newer, fuller text (asserted below as an exact replacement, not a silent overwrite);
--   klëczka         1227 → 1221   (entry 1081) — one door handle described twice (token overlap 1.00);
--       same: the keeper adopts the fuller text;
--   kòmùdny       44976 → 44975  (entry 1350) — the same nachmurzony sense; the keeper's wording is the
--       more precise, the newer generalization adds no new referent and leaves with the sense;
--   kòzlëna/witczëna 40647 → 1743 (entries 1509+36421) — „materiał do wyrobów koszykarskich“ is already
--       the keeper's own second clause (the cut shoots used for those products);
--   lózno         40004 → 40002  (entry 2354) — swobodny i beztroski = swobodny i pozbawiony
--       ograniczenia lub kontroli: one behavioral sense stated twice.
-- TWENTY stay: their definitions name different referents — a musical instrument vs surgical instruments;
-- differing vs changed; a lake vs a village of one name; the teaching vs the book (both of katéchizm — the
-- queue's own counter-examples); monarch vs ball; brittle vs tender meat; cards vs chess; the two
-- OPPOSITE-function definitions of the preposition òkróm (a data question for the owner, the òdwabic
-- shape); eating vs wanting vs consuming (żarłoczny); an insect trap vs a bird-lime trap; four genuinely
-- distinct senses of lózno; trait vs people vs act (łajdactwò); the anatomical vein vs the marked
-- colloquial broadening (żëła); two Przymorze dialect homographs (ława); the arm's elbow vs the
-- surveyor's. Their identical answers are an answer-quality note, recorded in the decisions sheet.
--
-- What the five merges carry, measured on live 1.0.78 and asserted below: 20 answer rows on the merged
-- senses, ALL byte-identical to rows the keeper already states — every one drops, no keeper gains a
-- duplicate; 3 example sentences travel (12845 via 1227→1221, 33037 via 40647→1743, 38609 via
-- 44976→44975), 0 collide with a sentence the keeper has; 0 quotations, idioms, proverbs, synonym or
-- antonym edges, no hyperonym in or out; 6 meaning rows go and every affected article already claims the
-- keeper (entries 978, 1081, 1350, 1509, 36421, 2354 — positions re-densified as V1_0_33/V1_0_50 do);
-- each merged sense carries exactly one localized_text row, its own definition — 5 definition rows leave
-- (two superseded by the adopted fuller text, three subsumed by the keeper's). Senses 44054 → 44049,
-- meanings 46281 → 46275, answers 184552 → 184532, texts 121234 → 121229, examples unchanged 36821.
-- The same-definition class is UNCHANGED at 202 groups / 208 pairs: none of the five merged senses shared
-- its definition text with any other sense (measured), and the two adopted texts were unique too.

create function v79_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 0. the ruled merges and the measured texts; is this the corpus the ruling read?
-- ---------------------------------------------------------------------------
create temp table v79_merge (merged bigint primary key, keeper bigint not null);
insert into v79_merge (merged, keeper) values
    (1227, 1221),
    (40004, 40002),
    (40647, 1743),
    (44976, 44975),
    (46407, 1103);

-- every definition row this file touches, merged and keeper, exactly as measured
create temp table v79_def (owner_id bigint primary key, content text not null);
insert into v79_def (owner_id, content) values
    (1103, $d79$Urząd i godność arcybiskupa.$d79$),
    (1221, $d79$Ruchoma rączka przy zamku u drzwi.$d79$),
    (1227, $d79$Ruchoma, dziś zwykle metalowa lub plastikowa rączka przy zamku u drzwi (także okna), służąca do ich otwierania i zamykania.$d79$),
    (1743, $d79$Nazwa dla niektórych gatunków wierzby, których pędy są wykorzystywane do produkcji wyrobów koszykarskich; także: ścięte pędy tych drzew, służące do produkcji tych wyrobów.$d79$),
    (40002, $d79$W sposób swobodny i beztroski.$d79$),
    (40004, $d79$W sposób swobodny i pozbawiony ograniczenia lub kontroli.$d79$),
    (40647, $d79$Materiał do wyrobów koszykarskich.$d79$),
    (44975, $d79$Wyrazem twarzy okazujący zły nastrój, który jest rezultatem niezadowolenia z czegoś lub urazy.$d79$),
    (44976, $d79$Wyrażający czyjś zły nastrój, który jest rezultatem niezadowolenia z czegoś lub urazy.$d79$),
    (46407, $d79$Urząd, godność i władza arcybiskupa; arcybiskupstwo jako urząd, a nie jako terytorium diecezji.$d79$);

create temp table p79_here as
select count(*) as listed_here from v79_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p79_here) = 0 then
        raise notice 'v79: none of the merged senses is here — unseeded schema, nothing to merge';
        return;
    end if;
    select count(*) into c from v79_merge;
    if c <> 5 then raise exception 'v79: % ruled pairs, expected 5', c; end if;
    select count(*) into c from v79_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v79: % pairs name a sense that no longer exists', c; end if;
    select count(*) into c from v79_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v79: % pairs do not keep the earliest sense id', c; end if;
    select count(*) into c from v79_merge m where exists (select 1 from v79_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v79: % keepers are themselves being merged away', c; end if;

    -- the ten definition rows, each exactly the measured text, exactly one per sense involved
    select count(*) into c from v79_def d join public.localized_text lt
      on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = d.owner_id
     where lt.content = d.content;
    if c <> 10 then raise exception 'v79: % of the ten definition rows are as measured, expected all ten', c; end if;
    select count(*) into c from v79_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged) <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v79: % merged senses carry something besides the one definition that leaves with them', c; end if;

    select count(*) into c from v79_merge m join public.sense s on s.id = m.merged where s.hyperonym_id is not null;
    if c <> 0 then raise exception 'v79: % merged senses have a hyperonym — the merge would drop it', c; end if;
    select count(*) into c from v79_merge m join public.sense s on s.hyperonym_id = m.merged;
    if c <> 0 then raise exception 'v79: % merged senses are the hyperonym of another sense', c; end if;

    -- the answers, as measured: 20 rows, every one a byte-identical copy the keeper already states
    select count(*) into c from public.translation t join v79_merge m on m.merged = t.sense_id;
    if c <> 20 then raise exception 'v79: % answer rows on the merged senses, expected the 20 measured', c; end if;
    select count(*) into c from public.translation t join v79_merge m on m.merged = t.sense_id
      where not exists (select 1 from public.translation k where k.sense_id = m.keeper
                          and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v79: % answer rows the keeper does NOT already state, expected 0 — this queue is exactly the byte-identical one', c; end if;

    -- the attestation and the edges, as measured
    select count(*) into c from public.example x join v79_merge m on m.merged = x.sense_id;
    if c <> 3 then raise exception 'v79: % example rows on the merged senses, expected the 3 measured', c; end if;
    select count(*) into c from public.example x join v79_merge m on m.merged = x.sense_id
      where exists (select 1 from public.example k where k.sense_id = m.keeper and k.example = x.example);
    if c <> 0 then raise exception 'v79: % example rows the keeper already has, expected 0', c; end if;
    select count(*) into c from public."quote" q join v79_merge m on m.merged = q.sense_id;
    if c <> 0 then raise exception 'v79: % quotations on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.idiom i join v79_merge m on m.merged = i.sense_id;
    if c <> 0 then raise exception 'v79: % idioms on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.proverb p join v79_merge m on m.merged = p.sense_id;
    if c <> 0 then raise exception 'v79: % proverbs on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.synonym y join v79_merge m on m.merged in (y.sense_id, y.synonym_id);
    if c <> 0 then raise exception 'v79: % synonym edges on the merged senses, expected 0', c; end if;
    select count(*) into c from public.antonym a join v79_merge m on m.merged in (a.sense_id, a.antonym_id);
    if c <> 0 then raise exception 'v79: % antonym rows on the merged senses, expected 0', c; end if;

    -- the claims: all 6 are made by articles that already claim the keeper
    select count(*) into c from public.meaning m2 join v79_merge g on g.merged = m2.sense_id;
    if c <> 6 then raise exception 'v79: % meaning rows on the merged senses, expected the 6 measured', c; end if;
    select count(*) into c from public.meaning m2 join v79_merge g on g.merged = m2.sense_id
      where not exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 0 then raise exception 'v79: % merged senses whose article does not also claim the keeper', c; end if;

    -- the class and the corpus counts as measured before this file was written
    select groups, pairs into g, p from v79_class();
    if g <> 202 or p <> 208 then raise exception 'v79: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select count(*) from public.translation) <> 184552 or (select count(*) from public.localized_text) <> 121234
       or (select count(*) from public.sense) <> 44054 or (select count(*) from public.meaning) <> 46281 then
        raise exception 'v79: the corpus counts are not the measured ones';
    end if;
    raise notice 'v79: 5 ruled merges verified against live rows: 20 duplicate answer rows to drop, 3 example sentences to carry, 6 duplicate claims, no hyperonym, class at 202/208';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, and the ids of everything the merge is not allowed to lose
-- ---------------------------------------------------------------------------
create temp table v79_state as
select (select count(*) from public.sense)             as senses,
       (select count(*) from public.meaning)           as meanings,
       (select count(*) from public.translation)       as answers,
       (select count(*) from public.localized_text)    as texts,
       (select count(*) from public.example)           as examples,
       (select count(*) from public."quote")           as quotes,
       (select count(*) from public.idiom)             as idioms,
       (select count(*) from public.proverb)           as proverbs,
       (select count(*) from public.synonym)           as synonyms,
       (select count(*) from public.antonym)           as antonyms,
       (select count(*) from public.kashubian_entry)   as entries,
       (select count(*) from public.word_form)         as forms;

create temp table v79_carried (tbl text not null, id bigint not null, keeper bigint not null);
insert into v79_carried
select 'example', x.id, g.keeper from public.example x join v79_merge g on g.merged = x.sense_id;
insert into v79_carried
select 'translation', t.id, g.keeper from public.translation t join v79_merge g on g.merged = t.sense_id;

-- the answer rows and the work each is due: every measured row is a copy — drop them all
create temp table v79_row as
select t.id, t.sense_id, g.keeper, t.language, t.text,
       exists (select 1 from public.translation k where k.sense_id = g.keeper
                 and k.language = t.language and k.text = t.text) as do_drop
  from public.translation t join v79_merge g on g.merged = t.sense_id;

create temp table v79_articles as
select distinct m2.entry_id from public.meaning m2 join v79_merge g on g.merged = m2.sense_id;

-- ---------------------------------------------------------------------------
-- 2. the two keepers whose text is superseded take the fuller statement the merged sense
--    held — asserted as the exact measured replacement — before the merged sense leaves
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = $d79$Urząd, godność i władza arcybiskupa; arcybiskupstwo jako urząd, a nie jako terytorium diecezji.$d79$
  where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = 1103
    and lt.content = $d79$Urząd i godność arcybiskupa.$d79$;
update public.localized_text lt
   set content = $d79$Ruchoma, dziś zwykle metalowa lub plastikowa rączka przy zamku u drzwi (także okna), służąca do ich otwierania i zamykania.$d79$
  where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = 1221
    and lt.content = $d79$Ruchoma rączka przy zamku u drzwi.$d79$;

do $do$
declare c bigint;
begin
    if (select listed_here from p79_here) = 0 then return; end if;
    select count(*) into c from v79_def d join public.localized_text lt
      on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = d.owner_id
     where d.owner_id in (1103, 1221) and lt.content is distinct from
           (select m.content from v79_def m where m.owner_id =
              (select x.merged from v79_merge x where x.keeper = d.owner_id));
    if c <> 0 then raise exception 'v79: % of the two keepers did not take the fuller text', c; end if;
end
$do$;

-- ---------------------------------------------------------------------------
-- 3. the answers: every measured row is a copy the keeper already states — they drop,
--    nothing moves (measured: 20 copies, 0 non-copies)
-- ---------------------------------------------------------------------------
delete from public.translation t using v79_row r where t.id = r.id and r.do_drop;

-- ---------------------------------------------------------------------------
-- 4. the attestation travels. Nothing here duplicates: measured 0 collisions.
-- ---------------------------------------------------------------------------
update public.example x set sense_id = g.keeper from v79_merge g where x.sense_id = g.merged;

-- ---------------------------------------------------------------------------
-- 5. the claims go; positions are re-densified as V1_0_33 and V1_0_50 do
-- ---------------------------------------------------------------------------
create temp table v79_claim_gone as
select m2.id, m2.entry_id, m2.sense_id, g.keeper
  from public.meaning m2 join v79_merge g on g.merged = m2.sense_id;

delete from public.meaning m
 using v79_claim_gone gone
 where m.id = gone.id
   and exists (select 1 from public.meaning earlier
                where earlier.entry_id = gone.entry_id and earlier.sense_id = gone.keeper);

create temp table v79_claim_removed as
select g.id from v79_claim_gone g
 where not exists (select 1 from public.meaning m where m.id = g.id);

with ranked as (
    select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
      from public.meaning m join v79_articles a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 6. the merged senses go, last: their one definition row leaves with them by V1_0_18's trigger
-- ---------------------------------------------------------------------------
delete from public.sense s using v79_merge g where s.id = g.merged;

-- ---------------------------------------------------------------------------
-- 7. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p79_here) = 0 then
        raise notice 'v79: unseeded schema — nothing was merged, guards stand down';
        return;
    end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v79_state) - 5 then
        raise exception 'v79: % senses, expected % minus the 5 merged away', c, (select senses from v79_state);
    end if;
    select count(*) into c from v79_claim_removed;
    if c <> 6 then raise exception 'v79: % duplicate claims removed, expected the 6 measured', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v79_state) - 6 then
        raise exception 'v79: % meaning rows, expected % minus the 6 duplicate claims', c, (select meanings from v79_state);
    end if;
    -- all 20 measured answer rows were copies, so exactly 20 leave and no wording is lost
    select count(*) into c from v79_row where not do_drop;
    if c <> 0 then raise exception 'v79: % answer rows were not copies; the measurement said 0', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v79_state) - 20 then
        raise exception 'v79: % answer rows, expected % minus the 20 byte-identical copies', c, (select answers from v79_state);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v79_state) - 5 then
        raise exception 'v79: % text rows, expected % minus the 5 definitions that left with their sense',
                c, (select texts from v79_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v79_state) then raise exception 'v79: % example rows, expected unchanged — a merge may not lose attestation', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v79_state) then raise exception 'v79: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v79_state) then raise exception 'v79: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v79_state) then raise exception 'v79: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v79_state) then raise exception 'v79: % synonym rows, expected unchanged', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v79_state) then raise exception 'v79: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v79_state) then raise exception 'v79: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v79_state) then raise exception 'v79: % word-form rows, expected unchanged', c; end if;

    -- the three carried sentences stand on their keepers; the words they illustrate are intact
    select count(*) into c from v79_carried w join public.example x on x.id = w.id where x.sense_id = w.keeper;
    if c <> (select count(*) from v79_carried where tbl = 'example') then raise exception 'v79: % of the carried example sentences did not travel to the keeper', c; end if;

    -- the keepers: exactly one definition each, stating exactly the text this file settled
    select count(*) into c from (
        select k.keeper, count(lt.id) as n
          from (select distinct keeper from v79_merge) k
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.keeper
               and lt.field = 'definition' and lt.language = 'pl'
         group by 1) x
      where x.n <> 1;
    if c <> 0 then raise exception 'v79: % keepers do not state exactly one definition', c; end if;
    select count(*) into c
      from (select 1103 as keeper union all select 1221 union all select 44975
            union all select 1743 union all select 40002) ks
      join v79_def d on d.owner_id = (case when ks.keeper in (1103, 1221)
                             then (select m.merged from v79_merge m where m.keeper = ks.keeper)
                             else ks.keeper end)
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition'
           and lt.language = 'pl' and lt.owner_id = ks.keeper and lt.content = d.content;
    if c <> 5 then raise exception 'v79: % keepers do not state the settled definition text', c; end if;
    select count(*) into c from (
        select t.sense_id, t.language, t.text, count(*) from public.translation t
         where t.sense_id in (select keeper from v79_merge)
         group by 1,2,3 having count(*) > 1) x;
    if c <> 0 then raise exception 'v79: % keepers state one answer twice after the merge', c; end if;

    -- the articles keep their meanings, positions dense from 1
    select count(*) into c from (
        select m.entry_id, count(*) as n, min(m."position") as lo, max(m."position") as hi,
               count(distinct m."position") as nd
          from public.meaning m join v79_articles a on a.entry_id = m.entry_id
         group by 1) x
      where x.lo <> 1 or x.hi <> x.n or x.nd <> x.n;
    if c <> 0 then raise exception 'v79: % articles do not hold their meanings densely from 1 after the merge', c; end if;
    select count(*) into c from v79_merge g
      where exists (select 1 from public.meaning m2 where m2.sense_id = g.merged)
         or exists (select 1 from public.translation t where t.sense_id = g.merged)
         or exists (select 1 from public.example x where x.sense_id = g.merged)
         or exists (select 1 from public."quote" q where q.sense_id = g.merged)
         or exists (select 1 from public.idiom i where i.sense_id = g.merged)
         or exists (select 1 from public.proverb p where p.sense_id = g.merged)
         or exists (select 1 from public.localized_text lt where lt.owner_table = 'sense' and lt.owner_id = g.merged)
         or exists (select 1 from public.sense s where s.id = g.merged);
    if c <> 0 then raise exception 'v79: % merged senses still hold a row or still exist', c; end if;

    -- the class: unchanged, as measured — none of these pairs shared a definition text
    select groups, pairs into g, p from v79_class();
    if g <> 202 or p <> 208 then
        raise exception 'v79: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v79: applied and verified: 5 senses merged into 5 keepers (2 keepers took the fuller text), 20 duplicate answer rows dropped, 3 example sentences carried, 6 duplicate claims removed, positions re-densified, class unchanged at 202 groups / 208 pairs, nothing else moved';
end
$do$;
