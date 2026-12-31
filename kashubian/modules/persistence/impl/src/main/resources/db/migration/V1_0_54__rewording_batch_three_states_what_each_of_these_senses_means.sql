-- Re-wording batch 3 (owner ruling 2026-12-31, D31/D32): 28 definitions of senses that share an
-- article with a sibling sense and are described by one sentence covering only one of them.
--
-- The pool was measured before anything was drafted, and the unit is the SENSE SET, not the article
-- (D30): the class-3 sheet names 291 senses in its 156 `distinct-senses` rows; 18 of them have since
-- been merged away by V1_0_50/V1_0_53 and 66 were drafted in batches 1-2, which leaves **93 sense
-- sets / 194 senses** still sharing one sentence at 1.0.53. A number quoted earlier in this project —
-- 732 groups — was wrong for this purpose: it counted the `split-product` groups the class-3 ruling
-- keeps apart and counted one sense set once per headword claiming it. Of the 93 sets, 76 are
-- attested by at least one example sentence and 17 are not; the owner ruled that the 17 unattested
-- sets are skipped, definition prose alone being no basis to re-word a sense. This batch is the top
-- 16 attested units by evidence, 28 of their 34 senses re-worded.
--
-- dictionary/db/audit/rewording-batch-03.csv is the sheet: per sense it records the sentence
-- production states (verified byte-for-byte, 34/34), the material the draft was made
-- from (`grounded_in_evidence`, generated from a 286-row dump of the live rows, never retyped), and
-- what drafting found in that material. Every new sentence below states what the sense's OWN answer
-- rows and example sentences state — which is what the shared sentence hides:
--   co (13339) 31677/31678/31679/31680 + 27909/29845: six senses under two sentences ("Zaimek
--              zastępujący zaimek względny lub pytajny." and "Spójnik."). The sentences show which
--              each one is: „Ti, co szlë na wòjnã“ (który), „Ni móm nikògò, co bë mie pòmógł“ (kto),
--              „Òn je taczi sóm, co jegò białka“ (jak), „Co to kòształo?“ / „Dôł, co miôł“ (ile,
--              to co), „Dzys pierszi dzéń, co…“ (gdy), „Zastanów sã, co bës nie żałowôł“ (żeby).
--   casnomëslący + 4 headwords 24042 / 46985: one set, five headwords. The six corpus sentences all
--              speak of „dbë“ and „zdrzenié" (poglądy), so 24042 is about views; 46985 answers only
--              rückständig/zacofany about things and customs and has no sentence of its own.
--   ala! 21 / 27928: the five sentences are all Ala + a genitive (Ala Bògù!, Ala psë!); 27928 answers
--              przebóg!/du meine Güte! with no sentence, and the difference is being used alone.
--   przéczno + 2 18128 / 46684: na odwrót (five sentences and a quotation) versus przekornie.
--   miészk 33697 / 43937: a pouch carried about (four sentences, two from Sychta) versus a belt.
--   miesączka 26686: the medical sentence describes 26684, which the owner kept; this side answers
--              "die Periode haben" — the state, not the process.
--   méster 3537 / 43048: every sentence in the corpus is about a trade („Kòwalsczi méster,
--              bednarsczi, mëdlarsczi, piekarsczi“), while the shared sentence describes a champion.
--   naszëkòwac 6550 / 46302: make ready / deck out versus the quantitative na- (wiele przygotować).
--   rzma + 2 13582 / 38038: a crowd gathered in one place versus rzesza, a multitude, also a Reich.
--   sztócëk 38850: a stretch of time („Pòsedzë le jesz sztócëk“). Its sibling 38851 is HELD.
--   pszczolnik + 2 22026 / 30203: the apiary versus the barć — one shared sentence covers both.
--   pich 11536 / 38859: kurz in a room ("W jizbie je fùl pichù", „Scerac pich mùszi“) versus pył on a
--              dry road („Pich je na drodze, czej długò nie padô“) and blossom dust.
--   przëbór + statk 12904 / 44060: one implement versus the equipment of a firm („Wszëtczé przëbòrë,
--              jaczich sã ùżiwô w firmie…“).
--
-- 6 senses are asserted UNCHANGED. Three are the owner's keep: the shared sentence describes
-- them (miesączka 26684 the process, tatk 10487 daddy, òbleczënk 8261 clothes) and only the sense it
-- does not describe is re-worded. Three are held, and holding them is the ruling, not a gap:
--   * òbleczënk 43226 and tatk 40316 differ from their sibling only by a register label (pl odzienie
--     (słowo przestarzałe), de Gewand (veraltet)) or by answer rows that look like a wrong reading of
--     the same word (Dachpappe / Gesicht / roofing felt / mug for papa). Neither is a wording problem,
--     so both join the register-only class held aside by D29 (łgac, *mążëk, miło, abecadło). These
--     two units change nothing here and their group stays open on purpose.
--   * sztócëk 38851 is a merge candidate: its only sentence („Jô le tam béł sztócëk“) would sit on
--     38850 as well, and the two sides differ only in which Polish diminutive an author chose
--     (chwilka versus momencik).
--
-- Eight of these units are among the 71 tier-3 near-duplicate pairs D31 left to this process, so they
-- are decided pair by pair here, as that ruling said: seven are genuinely different meanings and get
-- two sentences (który versus kto, kurz versus pył, tłum versus rzesza, the process versus having it,
-- a trade versus a competition, przybór versus sprzęt, views versus things); one (sztócëk) is sent to
-- the merge question. The evidence for that is the answer rows and the sentences, never the prose.
--
-- Drafting also found, and this file does not fix, six senses whose own answer rows state a second
-- meaning that no definition and no sentence describes: méster 3537 carries the Champion rows that
-- belong to 43048; co 27909 holds both gdy and że; co 31680's examples show to, co while its answers
-- say ile; miesączka 26686 carries okres/era; przëbór 12904 carries the rise of water (Ansteigen,
-- прибуття води); tatk 40316 as above. That is the class-2 shape (a sense answered two different
-- ways) and it needs its own ruling, so it is recorded in the sheet as questions.
-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the sentence it must still find
-- ---------------------------------------------------------------------------
create temp table v54_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v54_def (sense_id, old_text, new_text) values
    (31677, 'Zaimek zastępujący zaimek względny lub pytajny.', 'Zaimek względny zastępujący „który”: wprowadza zdanie opisujące osobę lub rzecz, o której mowa w zdaniu nadrzędnym.'),
    (31678, 'Zaimek zastępujący zaimek względny lub pytajny.', 'Zaimek względny zastępujący „kto”: wprowadza zdanie dotyczące osoby.'),
    (31679, 'Zaimek zastępujący zaimek względny lub pytajny.', 'Zaimek względny zastępujący „jak”: w zdaniach porównujących, w znaczeniu „tak samo jak”, „w taki sposób jak”.'),
    (31680, 'Zaimek zastępujący zaimek względny lub pytajny.', 'Zaimek względny zastępujący „ile” oraz „to, co”: wskazuje na ilość, cenę lub na to, co ktoś ma albo czego chce.'),
    (27909, 'Spójnik.', 'Spójnik łączący zdanie podrzędne z nadrzędnym, odpowiadający „gdy”, „skoro”, „że”.'),
    (29845, 'Spójnik.', 'Spójnik wyrażający cel albo życzenie, odpowiadający „żeby”, „aby”.'),
    (24042, 'Zacofany, ograniczony, prowincjonalny.', 'O poglądach, sądach, spojrzeniu: wąski, ograniczony do własnej parafii i swoich spraw, z niechęcią do tego, co poza nimi.'),
    (46985, 'Zacofany, ograniczony, prowincjonalny.', 'O rzeczach, zwyczajach, sposobach robienia czegoś: nie nadążający za zmianami, dawniejszy niż powinien być.'),
    (21, 'Słowo wyrażające zdziwienie, połączone na ogół z innym słowem.', 'Wykrzyknik wyrażający zdumienie, przerażenie albo żal, w połączeniu z innym słowem w dopełniaczu: Ala Bògù!, Ala złémù!, Ala psë!.'),
    (27928, 'Słowo wyrażające zdziwienie, połączone na ogół z innym słowem.', 'Wykrzyknik wyrażający zdumienie lub protest, samodzielny, odpowiadający „przebóg!”, „rany!”, „du meine Güte!”.'),
    (18128, 'W przeciwnym kierunku lub w zupełnie inny sposób.', 'W kierunku przeciwnym, w sposób odwrotny niż zwykle albo niż się spodziewano; na odwrót.'),
    (46684, 'W przeciwnym kierunku lub w zupełnie inny sposób.', 'Z przekorą i uporem: w sposób przeciwny niż oczekiwany, z łobuzerskim przekąsem.'),
    (33697, 'Przestarzałe: woreczek na pieniądze, kiesa.', 'Przestarzałe: niewielki woreczek albo kieszeń, do których chowano pieniądze i drobiazgi.'),
    (43937, 'Przestarzałe: woreczek na pieniądze, kiesa.', 'Przestarzałe: skórzany pas z wszytym wkładem na pieniądze, noszony przez mężczyzn u pasa.'),
    (26686, 'Naturalny proces fizjologiczny, krwawienie z dróg rodnych u dojrzałych płciowo kobiet i samic małp człekokształtnych, powtarzające się w odstępach okołomiesięcznych; polega na cyklicznym złuszczaniu się endometrium, czyli błony śluzowej macicy, co objawia się krwawieniem (zwanym menstruacyjnym).', 'Okres miesiączkowania; także w połączeniu z czasownikiem: miec miesączkã — mieć miesiączkę.'),
    (3537, 'Osoba, która w wyniku jakichś zmagań lub wykonanych zadań okazała się najlepszą wśród wszystkich innych.', 'Rzemieślnik biegły w swoim fachu; także ten, kto przewodzi warsztatowi albo brygadzie przy robocie.'),
    (43048, 'Osoba, która w wyniku jakichś zmagań lub wykonanych zadań okazała się najlepszą wśród wszystkich innych.', 'Ten, kto okazał się najlepszy w konkurencji albo w zawodach; zwycięzca.'),
    (6550, 'Przygotować coś w określonym celu tak, aby było gotowe na czas.', 'Przygotować coś tak, aby było gotowe do użycia; nadać czemuś wygląd przez ozdobienie albo wykończenie.'),
    (46302, 'Przygotować coś w określonym celu tak, aby było gotowe na czas.', 'Wiele czego przygotować, naszykować zapas na później.'),
    (13582, 'Bardzo duża liczba ludzi zgromadzonych w jakimś miejscu.', 'Bardzo dużo ludzi zebranych w jednym miejscu; tłum.'),
    (38038, 'Bardzo duża liczba ludzi zgromadzonych w jakimś miejscu.', 'Rzesza: bardzo duża liczba ludzi albo rzeczy; także w nazwach dawnych państw niemieckich (Trzecja Rzesza).'),
    (38850, 'Zdrobnienie od: sztót.', 'Krótka chwila, kawałek czasu; przez chwilę, przez trochę czasu.'),
    (22026, 'Osoba zajmująca się pracą w pasiece lub barci, przy pszczołach.', 'Ten, kto opiekuje się pszczołami i pracuje w pasiece, przy ulach.'),
    (30203, 'Osoba zajmująca się pracą w pasiece lub barci, przy pszczołach.', 'Bartnik: ten, kto hoduje pszczoły w barciach, w dziuplach drzew.'),
    (11536, 'Drobniutkie ziarenka ziemi, piasku itp., unoszące się w powietrzu i osiadające na powierzchni przedmiotów.', 'Kurz: drobne ziarenka unoszące się w powietrzu w pomieszczeniach i osiadające na meblach, sprzętach, podłogach.'),
    (38859, 'Drobniutkie ziarenka ziemi, piasku itp., unoszące się w powietrzu i osiadające na powierzchni przedmiotów.', 'Pył: drobne ziarenka unoszące się w powietrzu na zewnątrz, na drodze, na polu; także pyłek kwiatowy.'),
    (12904, 'Jeden ze zbioru przedmiotów służących do wykonywania określonej czynności.', 'Przybór: przedmiot służący do wykonywania jakiejś czynności; przybory do pisania, do malowania, do roboty.'),
    (44060, 'Jeden ze zbioru przedmiotów służących do wykonywania określonej czynności.', 'Sprzęt, wyposażenie: urządzenia i przedmioty potrzebne do pracy, także sprzęt komputerowy.');

-- the senses the owner kept, and the ones held for another class: all assert the sheet's sentence
create temp table v54_hold (sense_id bigint primary key, text text not null);
insert into v54_hold (sense_id, text) values
    (26684, 'Naturalny proces fizjologiczny, krwawienie z dróg rodnych u dojrzałych płciowo kobiet i samic małp człekokształtnych, powtarzające się w odstępach okołomiesięcznych; polega na cyklicznym złuszczaniu się endometrium, czyli błony śluzowej macicy, co objawia się krwawieniem (zwanym menstruacyjnym).'),
    (10487, 'Zdrobniale o ojcu, mężczyźnie, który ma dzieci.'),
    (40316, 'Zdrobniale o ojcu, mężczyźnie, który ma dzieci.'),
    (38851, 'Zdrobnienie od: sztót.'),
    (8261, 'Rzeczy, w które się ubiera człowiek; odzież.'),
    (43226, 'Rzeczy, w które się ubiera człowiek; odzież.');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    select count(*) into c from public.sense where id in (select sense_id from v54_def);
    if c = 0 then return; end if;

    -- 28 definitions are still exactly the sentences the batch was drafted from, one row each
    select count(*) into c from v54_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;
    if c <> 28 then raise exception 'v54: % of the re-worded definitions are still the ruled-away sentences, expected all 28', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
          join v54_def d on d.sense_id = lt.owner_id
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v54: % senses hold the definition row more than once', c; end if;
    -- the kept and held senses do hold the sentence the sheet quoted
    select count(*) into c from v54_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 6 then raise exception 'v54: % kept or held definitions are not the sentences the sheet quoted, expected all', c; end if;
    -- a re-wording is only a repair if it does not repeat what a sibling sense of the same article says
    select count(*) into c from v54_def d join public.meaning m on m.sense_id = d.sense_id
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
      join public.meaning m2 on m2.sense_id = lt.owner_id and m2.entry_id = m.entry_id and m2.sense_id <> d.sense_id
      where lt.content = d.new_text;
    if c <> 0 then raise exception 'v54: % new definitions would repeat a wording a sibling sense of the same article already states', c; end if;
    -- and no two re-wordings in this batch are the same words for two senses of one article
    select count(*) into c from (
        select m.entry_id, d.new_text from v54_def d join public.meaning m on m.sense_id = d.sense_id
         group by 1, 2 having count(*) > 1) x;
    if c <> 0 then raise exception 'v54: % drafted definitions repeat each other inside one article', c; end if;
    raise notice 'v54: 28 definitions and 6 kept or held ones verified against live rows as the sheet records them';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v54_state as
select (select count(*) from public.localized_text) as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition') as defs,
       (select count(*) from public.translation)    as rows_all,
       (select count(*) from public.example)        as examples,
       (select count(*) from public."quote")        as quotes,
       (select count(*) from public.sense)          as senses,
       (select count(*) from public.meaning)        as meanings,
       (select count(*) from public.kashubian_entry) as entries,
       (select count(*) from public.word_form)      as forms;

-- everything this batch does not touch, identified without using the definition text it re-writes,
-- so the same query means the same thing before and after
create temp table v54_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not (lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
            and lt.owner_id in (31677, 31678, 31679, 31680, 27909, 29845, 24042, 46985, 21, 27928, 18128, 46684, 33697, 43937, 26686, 3537, 43048, 6550, 46302, 13582, 38038, 38850, 22026, 30203, 11536, 38859, 12904, 44060));

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact sentence it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v54_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from public.sense where id in (select sense_id from v54_def)) then return; end if;

    -- a re-wording changes no counts and adds no text row
    select count(*) into c from public.localized_text;
    if c <> (select texts from v54_state) then raise exception 'v54: % text rows, expected % unchanged', c, (select texts from v54_state); end if;
    select count(*) into c from public.localized_text where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v54_state) then
        raise exception 'v54: % definition rows, expected % unchanged — a definition is re-worded, never removed', c, (select defs from v54_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v54_state) then raise exception 'v54: % answer rows, expected unchanged — this batch does not touch answers', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v54_state) then raise exception 'v54: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v54_state) then raise exception 'v54: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v54_state) then raise exception 'v54: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v54_state) then raise exception 'v54: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v54_state) then raise exception 'v54: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v54_state) then raise exception 'v54: % word-form rows, expected unchanged', c; end if;

    -- every ruled definition now states what was ruled, and none of the ruled-away sentences is left
    select count(*) into c from v54_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.new_text;
    if c <> 28 then raise exception 'v54: % of the definitions state the ruled wording, expected all', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
        and lt.owner_id in (select sense_id from v54_def) and lt.content in (select old_text from v54_def);
    if c <> 0 then raise exception 'v54: % definitions still state the ruled-away sentence', c; end if;
    -- the kept and held senses still state exactly the sentence the sheet quoted
    select count(*) into c from v54_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 6 then raise exception 'v54: % kept or held definitions changed, expected none to', c; end if;
    -- what is still stated twice among the senses this batch read. Exactly two pairs are left on
    -- purpose, the ones the owner held for another class (tatk 10487/40316, òbleczënk 8261/43226):
    -- their ruling is that nothing here can be re-worded, so their group stays open and recorded.
    -- Any third would mean a re-wording did not land.
    select count(*) into c from (
        select lt.content from public.localized_text lt
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
           and lt.owner_id in (select sense_id from v54_def union select sense_id from v54_hold)
         group by 1 having count(distinct lt.owner_id) > 1) x;
    if c <> 2 then raise exception 'v54: % definition wordings are stated by two senses of the batch, expected exactly the 2 held pairs', c; end if;
    -- and every sense touched here still has exactly one definition
    select count(*) into c from (
        select s.id from public.sense s
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = s.id
               and lt.field = 'definition' and lt.language = 'pl'
         where s.id in (select sense_id from v54_def union select sense_id from v54_hold)
         group by 1 having count(lt.id) <> 1) x;
    if c <> 0 then raise exception 'v54: % senses do not state exactly one definition', c; end if;
    raise notice 'v54: 28 definitions re-worded as the sheet drafts them, 6 kept or held unchanged, nothing else moved';
end
$do$;
