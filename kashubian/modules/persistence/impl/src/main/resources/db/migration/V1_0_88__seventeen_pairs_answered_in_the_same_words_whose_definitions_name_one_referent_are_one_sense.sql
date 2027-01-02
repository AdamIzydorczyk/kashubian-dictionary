-- The answer-identical queue, batch 08b (dictionary/db/audit/answer-identical-batch-08b-decisions.csv):
-- pairs answered in byte-identical words whose definitions differ in wording. The owner-commissioned
-- analysis (batch_08b_adjudication_analysis_complete_dataset.md, packet answer_identical_high_stratum_08b_
-- …_full_data.md) adjudicated all 274 high-stratum rows (263 unique pairs, 11 claimed by two articles);
-- every ruling was verified against the definitions before applying, exactly as for 09b–09h — ALL CONFIRMED,
-- no corrections. SEVENTEEN pairs name one referent and merge into the earlier sense by the V1_0_79
-- mechanic: majãtnosc 3029+40843 (wealth, stated twice); natoczëc 6611+6613 (s1 verbatim subsumed — the
-- keeper ADOPTS s2's fuller text); pielgrzimka 11569+46597; slôd 13755+37647 (s2 verbatim inside s1);
-- donaszac 16277+27411 (ditto); wãder 21993+21994; figa 30175+38870 (s2 = s1's own „nic z tego“);
-- hartowac 31969+35887 (s2 verbatim inside s1); nôrodnosc 35190+35191 (GUS/Biblioteka Nauki and WSJP
-- pasted as two senses); górkòwati 36325+36326; kòsmetika 36675+36676; sztrichóny 37175+37177;
-- rekrutacjô 40033+40035 (ADOPT s2, non-circular); łupkòwati 40530+40531 (ADOPT s2, fuller geology);
-- wiôlgô łëżka/łëszka 40591+40592 (one big-spoon sense claimed by two articles); czwiczenié 15247+41524;
-- misticznosc 43058+43059. The other 245 pairs name distinct referents and stay (reasons in the sheet);
-- their identical answers are answer-quality notes for the owner (miecz tools, natoczëc sã, ùderzëc sã,
-- bagnô, bidlôrz, Lipsk/Leipzig, mazanié sã, mùrzink, prostô fùnkcjô, biustonosz/napierśnik). The pair
-- òprócz 9678/9679 is a DATA QUESTION for the owner (opposite-function definitions, the òkróm shape).
-- Two KEEP pairs on the 1.0.80 list (sadrić 41059/41060, the miecz tools 42509/42510) had already
-- separated their answers under batches 09d/09b and are recorded, not merged.
--
-- What the seventeen merges carry, measured on live 1.0.87 and asserted below: 70 answer rows on the merged
-- senses, ALL byte-identical to rows the keepers already state — every one drops, no keeper gains a
-- duplicate; 7 example sentences travel (17172 via 21994→21993, 33438 via 38870→30175, 29396+29395 via
-- 35191→35190, 35006 via 36326→36325, 32449 via 40035→40033, 38696 via 40531→40530), 0 collide; the
-- quotation 2775 travels (38870→30175) and the proverb 5107 (35887→31969), 0 collide; the synonym edge
-- 529 (6146↔21994) re-points to 21993, the edge 3737 (15247↔41524) drops as it would become a
-- self-loop; 0 idioms, no antonyms, no hyperonym in or out; 18 meaning rows go and every affected article
-- already claims the keeper (positions re-densified as V1_0_33/V1_0_50/V1_0_79 do); each merged sense
-- carries exactly one localized_text row, its own definition — 17 definition rows leave (three superseded
-- by adopted fuller texts, fourteen subsumed). Senses 44049 → 44032, meanings 46275 → 46257, answers
-- 184532 → 184462, texts 121229 → 121212, synonyms 2745 → 2744; examples/quotes/proverbs/idioms/antonyms/
-- entries/word-forms unchanged. The same-definition class is UNCHANGED at 202 groups / 208 pairs: no class
-- pair touches any merged or keeper sense, and the three adopted texts match no third sense on the
-- keepers' articles (measured).

create function v88_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 0. the ruled merges and the measured texts; is this the corpus the ruling read?
-- ---------------------------------------------------------------------------
create temp table v88_merge (merged bigint primary key, keeper bigint not null, text_action text not null);
insert into v88_merge (merged, keeper, text_action) values
    (40843, 3029, $d88$KEEP s1$d88$),
    (6613, 6611, $d88$ADOPT s2$d88$),
    (46597, 11569, $d88$KEEP s1$d88$),
    (37647, 13755, $d88$KEEP s1$d88$),
    (27411, 16277, $d88$KEEP s1$d88$),
    (21994, 21993, $d88$KEEP s1$d88$),
    (38870, 30175, $d88$KEEP s1$d88$),
    (35887, 31969, $d88$KEEP s1$d88$),
    (35191, 35190, $d88$KEEP s1$d88$),
    (36326, 36325, $d88$KEEP s1$d88$),
    (36676, 36675, $d88$KEEP s1$d88$),
    (37177, 37175, $d88$KEEP s1$d88$),
    (40035, 40033, $d88$ADOPT s2$d88$),
    (40531, 40530, $d88$ADOPT s2$d88$),
    (40592, 40591, $d88$KEEP s1$d88$),
    (41524, 15247, $d88$KEEP s1$d88$),
    (43059, 43058, $d88$KEEP s1$d88$);

-- every definition row this file touches, merged and keeper, exactly as measured
create temp table v88_def (owner_id bigint primary key, content text not null);
insert into v88_def (owner_id, content) values
    (3029, $d88$Posiadanie dużej ilości pieniędzy lub innych dóbr materialnych; też: stan posiadania.$d88$),
    (40843, $d88$Posiadanie bardzo dużej ilości pieniędzy i/lub innych dóbr materialnych.$d88$),
    (6611, $d88$Ulać, nalać czegoś wiele lub pewną ilość$d88$),
    (6613, $d88$Zgromadzić coś, tocząc (np. beczki czy kule), wytoczyć na tokarce albo nalać/ulać pewną ilość płynu.$d88$),
    (11569, $d88$Wyprawa, wędrówka do miejsc świętych.$d88$),
    (46597, $d88$Pielgrzymka; wędrowanie do miejsc świętych, sama droga i to, co się idzie.$d88$),
    (13755, $d88$Tylna strona czegoś. przestrzeń znajdująca się poza kimś lub czymś, kierunek przeciwny do kierunku patrzenia.$d88$),
    (37647, $d88$Przestrzeń znajdująca się poza kimś lub czymś, kierunek przeciwny do kierunku patrzenia.$d88$),
    (16277, $d88$Dostarczyć coś do określonego miejsca; dołączyć do tego, co już zaniesiono; poinformować kogoś o czymś; zadenuncjować kogoś.$d88$),
    (27411, $d88$Poinformować kogoś o czymś; zadenuncjować kogoś.$d88$),
    (21993, $d88$Wędrowanie pieszo, włóczęga; błąkanie się tu i ówdzie.$d88$),
    (21994, $d88$Wędrowanie; odbywanie wędrówek, zwłaszcza pieszych, chodzenie tu i ówdzie.$d88$),
    (30175, $d88$Owoc figowca; potocznie: figowiec pospolity; gest kciukiem między palcami dłoni oznaczający żartobliwą odmowę; nic z tego.$d88$),
    (38870, $d88$Potocznie: nic a nic.$d88$),
    (31969, $d88$Czynić odpornym na złe warunki atmosferyczne; wyrabiać u kogoś odporność fizyczną i psychiczną; nadawać materiałom twardość przez nagrzanie ich do wysokiej temperatury i nagłe ostudzenie.$d88$),
    (35887, $d88$Wyrabiać u kogoś odporność fizyczną i psychiczną.$d88$),
    (35190, $d88$Przynależność do danego narodu lub oznaczenie wspólnoty etniczno-kulturowej; też: poczucie tej przynależności (GUS). Deklaratywna, oparta na subiektywnym odczuciu, przynależność narodowa lub etniczna, stanowiąca cechę indywidualną każdego człowieka, wyraża jego związek emocjonalny (uczuciowy), kulturowy lub genealogiczny (ze względu na pochodzenie rodziców) z określonym narodem (za: Biblioteka Nauki, A. Hau, K. Wądołowska-Lesner, "Obywatelstwo i narodowość...")$d88$),
    (35191, $d88$Za WSJP: przynależność do określonego narodu; też: naród; też: charakter narodowy.$d88$),
    (36325, $d88$Podobny kształtem do kopca; pokryty kopcami, pagórkowaty.$d88$),
    (36326, $d88$Pokryty pagórkami.$d88$),
    (36675, $d88$Stosowanie preparatów kosmetycznych i zabiegów w celu upiększania i pielęgnacji ciała.$d88$),
    (36676, $d88$Sztuka upiększania i pielęgnowania ciała i włosów.$d88$),
    (37175, $d88$Pokryty kreskami.$d88$),
    (37177, $d88$Opatrzony kreskami.$d88$),
    (40033, $d88$Rekrutacja, przyjmowanie kandydatów do pracy, do szkoły, do organizacji.$d88$),
    (40035, $d88$Przyjmowanie kandydatów do określonego rodzaju szkoły bądź pracy zgodnie z ustaloną wcześniej procedurą.$d88$),
    (40530, $d88$Podobny do łupku.$d88$),
    (40531, $d88$Kruchy, łatwo się łupiący w cienkie płytki; podobny do łupku.$d88$),
    (40591, $d88$Zgrubienie od łyżka; łyga.$d88$),
    (40592, $d88$Duża łyżka.$d88$),
    (15247, $d88$Czynność wykonywana i powtarzana w celu opanowania jakiejś umiejętności.$d88$),
    (41524, $d88$Rzeczownik (odsłowny) od czasownika czwiczëc: wykonywanie i powtarzanie jakieś czynności w celu opanowania jakiejś umiejętności.$d88$),
    (43058, $d88$Cecha czegoś, co jest związane z mistyką.$d88$),
    (43059, $d88$Cecha tego, co jest związane z mistyką.$d88$);

create temp table p88_here as
select count(*) as listed_here from v88_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p88_here) = 0 then
        raise notice 'v88: none of the merged senses is here — unseeded schema, nothing to merge';
        return;
    end if;
    select count(*) into c from v88_merge;
    if c <> 17 then raise exception 'v88: % ruled pairs, expected 17', c; end if;
    select count(*) into c from v88_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v88: % pairs name a sense that no longer exists', c; end if;
    select count(*) into c from v88_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v88: % pairs do not keep the earliest sense id', c; end if;
    select count(*) into c from v88_merge m where exists (select 1 from v88_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v88: % keepers are themselves being merged away', c; end if;

    -- the 34 definition rows, each exactly the measured text, exactly one per sense involved
    select count(*) into c from v88_def d join public.localized_text lt
      on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = d.owner_id
     where lt.content = d.content;
    if c <> 34 then raise exception 'v88: % of the 34 definition rows are as measured, expected all 34', c; end if;
    select count(*) into c from v88_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged) <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v88: % merged senses carry something besides the one definition that leaves with them', c; end if;

    select count(*) into c from v88_merge m join public.sense s on s.id = m.merged where s.hyperonym_id is not null;
    if c <> 0 then raise exception 'v88: % merged senses have a hyperonym — the merge would drop it', c; end if;
    select count(*) into c from v88_merge m join public.sense s on s.hyperonym_id = m.merged;
    if c <> 0 then raise exception 'v88: % merged senses are the hyperonym of another sense', c; end if;

    -- the answers, as measured: 70 rows, every one a byte-identical copy the keeper already states
    select count(*) into c from public.translation t join v88_merge m on m.merged = t.sense_id;
    if c <> 70 then raise exception 'v88: % answer rows on the merged senses, expected the 70 measured', c; end if;
    select count(*) into c from public.translation t join v88_merge m on m.merged = t.sense_id
      where not exists (select 1 from public.translation k where k.sense_id = m.keeper
                          and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v88: % answer rows the keeper does NOT already state, expected 0 — this queue is exactly the byte-identical one', c; end if;

    -- attestation and edges, as measured: 7 examples, 1 quotation, 1 proverb travel; 2 synonym edges
    select count(*) into c from public.example x join v88_merge m on m.merged = x.sense_id;
    if c <> 7 then raise exception 'v88: % example rows on the merged senses, expected the 7 measured', c; end if;
    select count(*) into c from public.example x join v88_merge m on m.merged = x.sense_id
      where exists (select 1 from public.example k where k.sense_id = m.keeper and k.example = x.example);
    if c <> 0 then raise exception 'v88: % example rows the keeper already has, expected 0', c; end if;
    select count(*) into c from public."quote" q join v88_merge m on m.merged = q.sense_id;
    if c <> 1 then raise exception 'v88: % quotations on the merged senses, expected the 1 measured', c; end if;
    select count(*) into c from public."quote" q join v88_merge m on m.merged = q.sense_id
      where exists (select 1 from public."quote" k where k.sense_id = m.keeper and k.quote = q.quote);
    if c <> 0 then raise exception 'v88: % quotations the keeper already has, expected 0', c; end if;
    select count(*) into c from public.idiom i join v88_merge m on m.merged = i.sense_id;
    if c <> 0 then raise exception 'v88: % idioms on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.proverb p join v88_merge m on m.merged = p.sense_id;
    if c <> 1 then raise exception 'v88: % proverbs on the merged senses, expected the 1 measured', c; end if;
    select count(*) into c from public.proverb p join v88_merge m on m.merged = p.sense_id
      where exists (select 1 from public.proverb k where k.sense_id = m.keeper and k.proverb = p.proverb);
    if c <> 0 then raise exception 'v88: % proverbs the keeper already has, expected 0', c; end if;
    select count(*) into c from public.synonym y join v88_merge m on m.merged in (y.sense_id, y.synonym_id);
    if c <> 2 then raise exception 'v88: % synonym edges on the merged senses, expected the 2 measured', c; end if;
    select count(*) into c from public.antonym a join v88_merge m on m.merged in (a.sense_id, a.antonym_id);
    if c <> 0 then raise exception 'v88: % antonym rows on the merged senses, expected 0', c; end if;

    -- the claims: all 18 are made by articles that already claim the keeper
    select count(*) into c from public.meaning m2 join v88_merge g on g.merged = m2.sense_id;
    if c <> 18 then raise exception 'v88: % meaning rows on the merged senses, expected the 18 measured', c; end if;
    select count(*) into c from public.meaning m2 join v88_merge g on g.merged = m2.sense_id
      where not exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 0 then raise exception 'v88: % merged senses whose article does not also claim the keeper', c; end if;

    -- the class and the corpus counts as measured before this file was written
    select groups, pairs into g, p from v88_class();
    if g <> 202 or p <> 208 then raise exception 'v88: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select count(*) from public.translation) <> 184532 or (select count(*) from public.localized_text) <> 121229
       or (select count(*) from public.sense) <> 44049 or (select count(*) from public.meaning) <> 46275 then
        raise exception 'v88: the corpus counts are not the measured ones';
    end if;
    raise notice 'v88: 17 ruled merges verified against live rows: 70 duplicate answer rows to drop, 7 examples + 1 quotation + 1 proverb to carry, 2 synonym edges (1 re-pointed, 1 a self-loop to drop), 18 duplicate claims, no hyperonym, class at 202/208';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, and the ids of everything the merge is not allowed to lose
-- ---------------------------------------------------------------------------
create temp table v88_state as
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

create temp table v88_carried (tbl text not null, id bigint not null, keeper bigint not null);
insert into v88_carried
select 'example', x.id, g.keeper from public.example x join v88_merge g on g.merged = x.sense_id;
insert into v88_carried
select 'quote', q.id, g.keeper from public."quote" q join v88_merge g on g.merged = q.sense_id;
insert into v88_carried
select 'proverb', p.id, g.keeper from public.proverb p join v88_merge g on g.merged = p.sense_id;
insert into v88_carried
select 'translation', t.id, g.keeper from public.translation t join v88_merge g on g.merged = t.sense_id;

create temp table v88_row as
select t.id, t.sense_id, g.keeper, t.language, t.text,
       exists (select 1 from public.translation k where k.sense_id = g.keeper
                 and k.language = t.language and k.text = t.text) as do_drop
  from public.translation t join v88_merge g on g.merged = t.sense_id;

create temp table v88_articles as
select distinct m2.entry_id from public.meaning m2 join v88_merge g on g.merged = m2.sense_id;

-- ---------------------------------------------------------------------------
-- 2. the three keepers whose text is superseded take the fuller statement the merged
--    sense held — asserted as the exact measured replacement — before the merged sense leaves
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = $d88$Zgromadzić coś, tocząc (np. beczki czy kule), wytoczyć na tokarce albo nalać/ulać pewną ilość płynu.$d88$
  where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = 6611
    and lt.content = $d88$Ulać, nalać czegoś wiele lub pewną ilość$d88$;
update public.localized_text lt
   set content = $d88$Przyjmowanie kandydatów do określonego rodzaju szkoły bądź pracy zgodnie z ustaloną wcześniej procedurą.$d88$
  where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = 40033
    and lt.content = $d88$Rekrutacja, przyjmowanie kandydatów do pracy, do szkoły, do organizacji.$d88$;
update public.localized_text lt
   set content = $d88$Kruchy, łatwo się łupiący w cienkie płytki; podobny do łupku.$d88$
  where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = 40530
    and lt.content = $d88$Podobny do łupku.$d88$;

do $do$
declare c bigint;
begin
    if (select listed_here from p88_here) = 0 then return; end if;
    select count(*) into c from v88_merge m join v88_def d on d.owner_id = m.merged
      where m.text_action = 'ADOPT s2'
        and exists (select 1 from public.localized_text lt where lt.owner_table = 'sense'
                      and lt.field = 'definition' and lt.language = 'pl' and lt.owner_id = m.keeper
                      and lt.content is distinct from d.content);
    if c <> 0 then raise exception 'v88: % of the three adopters did not take the fuller text', c; end if;
end
$do$;

-- ---------------------------------------------------------------------------
-- 3. the answers: every measured row is a copy the keeper already states — they drop
--    (measured: 70 copies, 0 non-copies)
-- ---------------------------------------------------------------------------
delete from public.translation t using v88_row r where t.id = r.id and r.do_drop;

-- ---------------------------------------------------------------------------
-- 4. the attestation travels. Nothing here duplicates: measured 0 collisions.
-- ---------------------------------------------------------------------------
update public.example x set sense_id = g.keeper from v88_merge g where x.sense_id = g.merged;
update public."quote" q set sense_id = g.keeper from v88_merge g where q.sense_id = g.merged;
update public.proverb p set sense_id = g.keeper from v88_merge g where p.sense_id = g.merged;

-- ---------------------------------------------------------------------------
-- 4a. the synonym edges: 529 (6146↔21994) re-points to the keeper; 3737 (15247↔41524)
--     connects a keeper to the sense merged into it and would become a self-loop — it drops.
-- ---------------------------------------------------------------------------
delete from public.synonym y where y.id = 3737
  and exists (select 1 from v88_merge m where m.keeper = y.sense_id and m.merged = y.synonym_id);
update public.synonym y set synonym_id = m.keeper from v88_merge m
  where y.synonym_id = m.merged and m.keeper <> y.sense_id;

-- ---------------------------------------------------------------------------
-- 5. the claims go; positions are re-densified as V1_0_33, V1_0_50 and V1_0_79 do
-- ---------------------------------------------------------------------------
create temp table v88_claim_gone as
select m2.id, m2.entry_id, m2.sense_id, g.keeper
  from public.meaning m2 join v88_merge g on g.merged = m2.sense_id;

delete from public.meaning m
 using v88_claim_gone gone
 where m.id = gone.id
   and exists (select 1 from public.meaning earlier
                where earlier.entry_id = gone.entry_id and earlier.sense_id = gone.keeper);

create temp table v88_claim_removed as
select g.id from v88_claim_gone g
 where not exists (select 1 from public.meaning m where m.id = g.id);

-- two phases: the unique (entry_id, position) index must never see a collision, so first
-- lift every affected article's positions clear above any final number, then re-number densely
update public.meaning m set "position" = m."position" + 20000
  from v88_articles a where m.entry_id = a.entry_id;

with ranked as (
    select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
      from public.meaning m join v88_articles a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 6. the merged senses go, last: their one definition row leaves with them by V1_0_18's trigger
-- ---------------------------------------------------------------------------
delete from public.sense s using v88_merge g where s.id = g.merged;

-- ---------------------------------------------------------------------------
-- 7. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p88_here) = 0 then
        raise notice 'v88: unseeded schema — nothing was merged, guards stand down';
        return;
    end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v88_state) - 17 then
        raise exception 'v88: % senses, expected % minus the 17 merged away', c, (select senses from v88_state);
    end if;
    select count(*) into c from v88_claim_removed;
    if c <> 18 then raise exception 'v88: % duplicate claims removed, expected the 18 measured', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v88_state) - 18 then
        raise exception 'v88: % meaning rows, expected % minus the 18 duplicate claims', c, (select meanings from v88_state);
    end if;
    select count(*) into c from v88_row where not do_drop;
    if c <> 0 then raise exception 'v88: % answer rows were not copies; the measurement said 0', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v88_state) - 70 then
        raise exception 'v88: % answer rows, expected % minus the 70 byte-identical copies', c, (select answers from v88_state);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v88_state) - 17 then
        raise exception 'v88: % text rows, expected % minus the 17 definitions that left with their sense',
                c, (select texts from v88_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v88_state) then raise exception 'v88: % example rows, expected unchanged — a merge may not lose attestation', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v88_state) then raise exception 'v88: % quotation rows, expected unchanged — the measured one travels', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v88_state) then raise exception 'v88: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v88_state) then raise exception 'v88: % proverb rows, expected unchanged — the measured one travels', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v88_state) - 1 then
        raise exception 'v88: % synonym rows, expected % minus only the 1 self-loop measured', c, (select synonyms from v88_state);
    end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v88_state) then raise exception 'v88: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v88_state) then raise exception 'v88: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v88_state) then raise exception 'v88: % word-form rows, expected unchanged', c; end if;

    -- everything carried stands on its keeper
    select count(*) into c from v88_carried w join public.example x on x.id = w.id
      where w.tbl = 'example' and x.sense_id = w.keeper;
    if c <> (select count(*) from v88_carried where tbl = 'example') then raise exception 'v88: % of the carried example sentences did not travel to the keeper', c; end if;
    select count(*) into c from v88_carried w join public."quote" q on q.id = w.id
      where w.tbl = 'quote' and q.sense_id = w.keeper;
    if c <> (select count(*) from v88_carried where tbl = 'quote') then raise exception 'v88: % carried quotations did not travel', c; end if;
    select count(*) into c from v88_carried w join public.proverb p2 on p2.id = w.id
      where w.tbl = 'proverb' and p2.sense_id = w.keeper;
    if c <> (select count(*) from v88_carried where tbl = 'proverb') then raise exception 'v88: % carried proverbs did not travel', c; end if;
    select count(*) into c from public.synonym y join v88_merge m on m.merged in (y.sense_id, y.synonym_id);
    if c <> 0 then raise exception 'v88: % synonym edges still reference a merged sense', c; end if;

    -- the keepers: exactly one definition each, stating exactly the text this file settled
    select count(*) into c from (
        select k.keeper, count(lt.id) as n
          from (select distinct keeper from v88_merge) k
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.keeper
               and lt.field = 'definition' and lt.language = 'pl'
         group by 1) x
      where x.n <> 1;
    if c <> 0 then raise exception 'v88: % keepers do not state exactly one definition', c; end if;
    select count(*) into c
      from v88_merge m join v88_def d on d.owner_id = (case when m.text_action = 'ADOPT s2' then m.merged else m.keeper end)
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition'
           and lt.language = 'pl' and lt.owner_id = m.keeper and lt.content = d.content;
    if c <> 17 then raise exception 'v88: % keepers do not state the settled definition text', c; end if;
    select count(*) into c from (
        select t.sense_id, t.language, t.text, count(*) from public.translation t
         where t.sense_id in (select keeper from v88_merge)
         group by 1,2,3 having count(*) > 1) x;
    if c <> 0 then raise exception 'v88: % keepers state one answer twice after the merge', c; end if;

    -- the articles keep their meanings, positions dense from 1
    select count(*) into c from (
        select m.entry_id, count(*) as n, min(m."position") as lo, max(m."position") as hi,
               count(distinct m."position") as nd
          from public.meaning m join v88_articles a on a.entry_id = m.entry_id
         group by 1) x
      where x.lo <> 1 or x.hi <> x.n or x.nd <> x.n;
    if c <> 0 then raise exception 'v88: % articles do not hold their meanings densely from 1 after the merge', c; end if;
    select count(*) into c from v88_merge g
      where exists (select 1 from public.meaning m2 where m2.sense_id = g.merged)
         or exists (select 1 from public.translation t where t.sense_id = g.merged)
         or exists (select 1 from public.example x where x.sense_id = g.merged)
         or exists (select 1 from public."quote" q where q.sense_id = g.merged)
         or exists (select 1 from public.idiom i where i.sense_id = g.merged)
         or exists (select 1 from public.proverb p where p.sense_id = g.merged)
         or exists (select 1 from public.localized_text lt where lt.owner_table = 'sense' and lt.owner_id = g.merged)
         or exists (select 1 from public.sense s where s.id = g.merged);
    if c <> 0 then raise exception 'v88: % merged senses still hold a row or still exist', c; end if;

    -- the class: unchanged, as measured — no class pair touched these senses
    select groups, pairs into g, p from v88_class();
    if g <> 202 or p <> 208 then
        raise exception 'v88: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v88: applied and verified: 17 senses merged into 17 keepers (3 took fuller texts), 70 duplicate answer rows dropped, 7 examples + 1 quotation + 1 proverb carried, 1 synonym edge re-pointed and 1 self-loop dropped, 18 duplicate claims removed, positions re-densified, class unchanged at 202 groups / 208 pairs, nothing else moved';
end
$do$;
