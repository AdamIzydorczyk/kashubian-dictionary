-- Re-wording batch 4 (owner ruling 2026-12-31, D33/D34): 20 definitions of senses that share an
-- article with a sibling sense and are described by one sentence covering only one of them.
--
-- The unit of this class was measured again before anything was drafted, and it is the (entry, definition)
-- pair, the way the class-3 sheet states its own rows, deduplicated when one sense set is claimed by
-- several headwords. Counting by definition text instead — which an earlier measurement of mine did —
-- merges senses of different entries that merely state the same sentence (`Òdo`/`Bògdón` "Imię męskie.",
-- `Bògdana`/`Léna` "Imię żeńskie."): those are two work units. Counted correctly the open pool at 1.0.54
-- is **81 work units / 164 senses**, of which 64 are attested by an example sentence or a quotation and
-- 17 are not; the owner ruled the unattested ones skipped, definition prose alone being no basis to
-- re-word a sense (D32). The corrected count before batch 3 was 95, and 95 - 14 = 81, where 14 is exactly
-- the number of batch 3's 16 units that changed anything — both sides now reconcile. This batch is the top
-- 16 attested units by evidence, 20 of their 34 senses re-worded.
--
-- dictionary/db/audit/rewording-batch-04.csv is the sheet: per sense it records the sentence production
-- states (verified byte-for-byte, 34/34), the material the draft was made from
-- (`grounded_in_evidence`, generated from a 287-row dump of the live rows, never retyped), and what
-- drafting found in that material. Every new sentence below states what the sense's OWN answer rows and
-- example sentences state — which is what the shared sentence hides:
--   mùzykańt 4778 / 35896: the shared sentence says "bez wykształcenia muzycznego", which only one side
--              answers (amateur/Hobbymusiker, „Naju Rószk, mùzykańt, bëlno mùzykùje na diôbelsczich
--              skrzëpicach“). The other is a grajek — de:Musikant; Spielmann; Klimperer, en:fiddler;
--              street musician — and its sentence is about making a racket: „Terô mùzykańcë rżnita, że
--              taczi szëmòt pùdze“.
--   biôtkòwac sã 12296 / 43413: wrestling (mocować się, ringen, „Nëż, knôpi, biôtkùjta sã!“) versus
--              taking hold of each other around the waist — pl:bierać się wpół, pasować się,
--              de:sich um die Taille fassen, en:to take each other around the waist.
--   ôrt / zort 5694 / 10537: the shared sentence is a definition of a mathematical set, which no
--              sentence in the corpus describes; what the corpus has is quality and kinds of goods
--              („Nôlëchszégò zortu“, „W mòjim krómie je pôrã zortów sëra“, „To më, gòrszi zort…“) and a
--              classification vocabulary (Gattung, genre, grammatisches Geschlecht, рід). This is one of
--              the 71 tier-3 pairs D31 left to this process: decided as two meanings.
--   òbalëc 5982 / 7833: the shared sentence ("spowodować upadek") covers only half of the first side,
--              whose own rows go three ways (umwerfen, umdrehen, umblättern, „przewrócić kartkę“) and
--              whose quotations are people falling over on ice („cobë sã lëdze nie pùrgelë i nie
--              zwrócelë na slësczim“); the second side is obalić — de:stürzen (Regime); widerlegen
--              (Theorie), en:overthrow (a regime); refute (a theory).
--   cëskac 14771 / 31017: rzucać (werfen, „Dzecë cëskają w sebie kùglama ze sniegù“) versus ciskać with
--              force — de:schleudern, en:to hurl; to fling, uk:шпурляти. Also a tier-3 pair.
--   aja 27520 / 27521: the shared sentence calls it a word used with small children, but this is an
--              adjective in the feminine and neuter, and two different ones: ładna, piękna (hübsch,
--              schön, „Piesk ja aj(k)a, doch jo?“) versus grzeczna, uprzejma (höflich, artig, brav,
--              „Të jes aja, córeczkò“). Two sentences separate what one sentence merged.
--   procëm 12319 / 12320 / 12321 / 12322: four senses of one preposition under the grammar note
--              "Przyimek komunikujący." — a part of speech where a meaning should be. Their own rows say
--              against (przeciwko, „dzejô téż procëm krãpóm“), towards (wobec, „krwawi terrór procëm
--              nôrodóm pòdbitëch krajów“), in comparison with (im Vergleich), in relation to (im
--              Verhältnis zu). The largest group in this batch.
--   dac sã 37069 / 37070: the shared sentence ("uznać siebie za zwyciężonego") describes 37070 only;
--              37069 is ustąpić, ulec — nachgeben, Vorfahrt gewähren, give way, „Të sã tak òd niegò
--              dôsz? … Niechc sã bic“.
--   eszczisz* 44144 / 44145: apparently, seemingly versus dla oka, niby — zum Schein, for show,
--              „Eszczisz òn gò chwôli, a za òczama gani.“
--   rekrutacjô 40033 / 40034 and 40035 / 40036: four senses and two sentences, with the definitions
--              cross-wired against the answer rows. 40033 answers civil recruitment (Bewerbungsverfahren,
--              university admissions) while the sentence it shares is about the army, and its own example
--              („rekrutacjã do wòjska…“) belongs to 40034; 40035 is admissions („Do ti klasë w technikùm
--              latos nie bëło rekrutacje“), 40036 is nabór, zaciąg, intake, enrolment.
--   niebëlnota 30218 / 30229: a wicked deed (łajdactwo, Schurkerei) versus zło itself — Böses; Übel
--              (Gut und Böse), evil, „Jô wcyg ni mògã sã przënãcëc do lëdzczi niebëlnotë… ni mògã w niã
--              ùwierzëc“.
--   tacëc 32614 / 38881: hiding, concealing („Të cos przede mną tacysz, sënie“) versus chować, grzebać —
--              de:begraben, uk:ховати; хоронити.
--   piwiasti 44879 / 44880: the colour of beer (Augenfarbe, „Miała piwiasté òczë“) versus brunatny,
--              dunkelbraun, also Nazi-like („Piwiastô sëknia“).
--
-- 14 senses are asserted UNCHANGED. Twelve are the owner's keep: the shared sentence describes them
-- (czó(ł)! 107, mùzykańt 4778, biôtkòwac sã 12296, cëskac 14771, dac sã 37070, eszczisz* 44144,
-- zagrzôc sã 9471, rekrutacjô 40034 and 40035, niebëlnota 30218, tacëc 32614, piwiasti 44879) and only
-- the sense it does not describe is re-worded. Two are held, and holding them is the ruling, not a gap:
--   * czó(ł)! 45673 and zagrzôc sã 44685 differ from their sibling only by a register label on the same
--     answers (de:psst!; still! (umgangssprachlich), pl:sza!; pl:ugrzać się (potocznie), uk:зігрітися
--     (розм.)), and neither has a sentence of its own. Neither is a wording problem, so both join the
--     register-only class held aside by D29 (łgac, *mążëk, miło, abecadło, òbleczënk 43226, tatk 40316).
--     These two units change nothing here and their groups stay open on purpose.
--
-- Four of these units are among the 71 tier-3 near-duplicate pairs D31 left to this process, and they are
-- decided pair by pair here as that ruling said: ôrt/zort, òbalëc, cëskac and procëm 12320/12322 are
-- genuinely different meanings and get two sentences each; czó(ł)! is the pair that is not. The evidence
-- for all of it is the answer rows and the sentences, never the prose.
--
-- Reading the material found things this file does NOT fix, because each needs its own ruling:
--   * 915 rows in example and quote carry no text at all (776 + 139, across 902 senses) —
--     db/audit/empty-sentence-rows.csv. In 238 of them that empty row is the only sentence slot the
--     sense has, so it is not surplus. Two of them sit on senses of this batch: example 26664 on
--     cëskac 31017 and quote 2908 on czó(ł)! 107.
--   * rekrutacjô 40034 carries the Polish word pobór bleeding into its glosses: Erhebung (Steuern),
--     Verbrauch (Strom), collection (taxes), consumption (electricity). Kashubian rekrutacjô means none
--     of those — the same failure as darmò/vergeblich (D30), found the same way. Also deferred as
--     material questions: tacëc 38881 has de:aufziehen / en:to raise, which fits no sense of that word,
--     cëskac 14771 has de:aufgeben (Rauchen) — Polish "rzucać palenie" translated against the Kashubian
--     word — and example 32447 belongs on 40034 rather than 40033.
--   * 5 185 pairs of senses of one entry state a byte-identical answer set while their definitions
--     differ, so the definition-keyed detector never saw them. Most are legitimate — one target-language
--     equivalent covering two senses distinguished only in Kashubian (òkróm "except"/"besides" is Polish
--     poza for both) — so it is a sheet to read, not a defect list. rekrutacjô is one of them, and it
--     matters there only because the definitions were wrong for their senses, which this file repairs.
-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the sentence it must still find
-- ---------------------------------------------------------------------------
create temp table v55_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v55_def (sense_id, old_text, new_text) values
    (35896, 'Osoba bez wykształcenia muzycznego, przygrywająca do tańca w lokalach, na weselach, odpustach, festynach itp.', 'Ten, kto gra na instrumentach, grajek; muzykant zabawowy, także wędrowny, i taki, który gra głośno, niechlujnie.'),
    (43413, 'Walczyć z kimś w bezpośrednim kontakcie fizycznym.', 'Chwytać się z kimś wpół, pasa się — chwyt otwierający zapasy, zapięcie przeciwnika.'),
    (5694, 'Zbiór obiektów, wyodrębniany ze względu na pewne cechy wspólne, których nie mają inne zbiory obiektów.', 'Sort, gatunek — to, jaki jest jakiś przedmiot albo człowiek, także co do jakości; w handlu: rodzaje towaru.'),
    (10537, 'Zbiór obiektów, wyodrębniany ze względu na pewne cechy wspólne, których nie mają inne zbiory obiektów.', 'Rodzaj, gatunek w klasyfikacji — w biologii, w literaturze; także rodzaj gramatyczny.'),
    (5982, 'Spowodować upadek czyjś lub czegoś.', 'Przewrócić coś, wywrócić na drugą stronę; przewrócić kartkę; też przewrócić się, upaść — na lodzie, przez potknięcie.'),
    (7833, 'Spowodować upadek czyjś lub czegoś.', 'Powalić, strącić coś; spowodować czyjś upadek; przenośnie: obalić rząd, obalić czyjąś teorię.'),
    (31017, 'Wprawiać jakiś przedmiot w ruch, powodując jego chwilowy lot w powietrzu.', 'Rzucać coś z siłą, z rozmachem; ciskać, miotać.'),
    (27520, 'Słowo używane w komunikacji z małymi dziećmi wyrażające pozytywne uczucia wobec czegoś lub kogoś, pochwałę, aprobatę.', 'Ładna, piękna, miła dla oka — forma rodzaju żeńskiego i nijakiego przymiotnika używanego w mowie do małych dzieci.'),
    (27521, 'Słowo używane w komunikacji z małymi dziećmi wyrażające pozytywne uczucia wobec czegoś lub kogoś, pochwałę, aprobatę.', 'Grzeczna, uprzejma, mila w obyciu — forma rodzaju żeńskiego i nijakiego tego przymiotnika.'),
    (12319, 'Przyimek komunikujący.', 'Przeciwko czemuś albo komuś; w działaniu na szkodę czegoś.'),
    (12320, 'Przyimek komunikujący.', 'Wobec kogoś lub czegoś — o czyimś postępowaniu wobec innych; w obliczu czegoś.'),
    (12321, 'Przyimek komunikujący.', 'W porównaniu z czymś, w zestawieniu z czymś.'),
    (12322, 'Przyimek komunikujący.', 'W stosunku do kogoś lub czegoś, w odniesieniu do czegoś.'),
    (37069, 'Uznać siebie samego za zwyciężonego w walce.', 'Ustąpić komuś, nie stawić oporu; ulec czemuś; też ustąpić pierwszeństwa.'),
    (44145, 'Nadawca wskazuje, że to, o czym mowa, nie ma danej cechy / nie jest takie naprawdę, ale może nam się wydawać, że ją ma / jest właśnie takie.', 'Dla oka, na pokaz, niby — nie naprawdę, tylko po to, żeby tak wyglądało.'),
    (40033, 'Powołanie do wojska osób zobowiązanych do służby w nim na mocy określonych przepisów prawnych.', 'Rekrutacja, przyjmowanie kandydatów do pracy, do szkoły, do organizacji.'),
    (40036, 'Przyjmowanie kandydatów do określonego rodzaju szkoły bądź pracy zgodnie z ustaloną wcześniej procedurą.', 'Nabór, przyjęcie kandydatów; zaciąg do pracy albo do służby.'),
    (30229, 'Postępowanie lub czyn, które wyrządzają komuś krzywdę.', 'Zło — to, co złe w ludziach i w świecie, przeciwieństwo dobra.'),
    (38881, 'Umieszczać lub trzymać kogoś albo coś w niewidocznym lub bezpiecznym miejscu.', 'Chować coś przed kimś; chować w ziemi, zakopywać, grzebać.'),
    (44880, 'Podobny do koloru piwa.', 'Brunatny, w kolorze ciemnobrązowym; przenośnie: nazistowski, brunatny.');

-- the senses the owner kept, and the ones held for another class: all assert the sheet's sentence
create temp table v55_hold (sense_id bigint primary key, text text not null);
insert into v55_hold (sense_id, text) values
    (107, 'Wykrzyknik nakazujący zachowanie ciszy.'),
    (45673, 'Wykrzyknik nakazujący zachowanie ciszy.'),
    (4778, 'Osoba bez wykształcenia muzycznego, przygrywająca do tańca w lokalach, na weselach, odpustach, festynach itp.'),
    (12296, 'Walczyć z kimś w bezpośrednim kontakcie fizycznym.'),
    (14771, 'Wprawiać jakiś przedmiot w ruch, powodując jego chwilowy lot w powietrzu.'),
    (37070, 'Uznać siebie samego za zwyciężonego w walce.'),
    (44144, 'Nadawca wskazuje, że to, o czym mowa, nie ma danej cechy / nie jest takie naprawdę, ale może nam się wydawać, że ją ma / jest właśnie takie.'),
    (9471, 'Stać się ciepłym lub gorącym; rozgrzać się.'),
    (44685, 'Stać się ciepłym lub gorącym; rozgrzać się.'),
    (40034, 'Powołanie do wojska osób zobowiązanych do służby w nim na mocy określonych przepisów prawnych.'),
    (40035, 'Przyjmowanie kandydatów do określonego rodzaju szkoły bądź pracy zgodnie z ustaloną wcześniej procedurą.'),
    (30218, 'Postępowanie lub czyn, które wyrządzają komuś krzywdę.'),
    (32614, 'Umieszczać lub trzymać kogoś albo coś w niewidocznym lub bezpiecznym miejscu.'),
    (44879, 'Podobny do koloru piwa.');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    select count(*) into c from public.sense where id in (select sense_id from v55_def);
    if c = 0 then return; end if;

    -- 20 definitions are still exactly the sentences the batch was drafted from, one row each
    select count(*) into c from v55_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;
    if c <> 20 then raise exception 'v55: % of the re-worded definitions are still the ruled-away sentences, expected all 20', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
          join v55_def d on d.sense_id = lt.owner_id
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v55: % senses hold the definition row more than once', c; end if;
    -- the kept and held senses do hold the sentence the sheet quoted
    select count(*) into c from v55_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 14 then raise exception 'v55: % kept or held definitions are not the sentences the sheet quoted, expected all', c; end if;
    -- a re-wording is only a repair if it does not repeat what a sibling sense of the same article says
    select count(*) into c from v55_def d join public.meaning m on m.sense_id = d.sense_id
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
      join public.meaning m2 on m2.sense_id = lt.owner_id and m2.entry_id = m.entry_id and m2.sense_id <> d.sense_id
      where lt.content = d.new_text;
    if c <> 0 then raise exception 'v55: % new definitions would repeat a wording a sibling sense of the same article already states', c; end if;
    -- and no two re-wordings in this batch are the same words for two senses of one article
    select count(*) into c from (
        select m.entry_id, d.new_text from v55_def d join public.meaning m on m.sense_id = d.sense_id
         group by 1, 2 having count(*) > 1) x;
    if c <> 0 then raise exception 'v55: % drafted definitions repeat each other inside one article', c; end if;
    -- the four senses of procëm are the one group here where more than two senses shared one sentence;
    -- a repair that leaves two of them on the same words would not be a repair
    select count(*) into c from (
        select d.new_text from v55_def d where d.sense_id in (12319, 12320, 12321, 12322)
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v55: % of the procëm definitions repeat each other, expected four different ones', c; end if;
    raise notice 'v55: 20 definitions and 14 kept or held ones verified against live rows as the sheet records them';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v55_state as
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
create temp table v55_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not (lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
            and lt.owner_id in (35896, 43413, 5694, 10537, 5982, 7833, 31017, 27520, 27521, 12319, 12320, 12321, 12322, 37069, 44145, 40033, 40036, 30229, 38881, 44880));

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact sentence it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v55_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from public.sense where id in (select sense_id from v55_def)) then return; end if;

    -- a re-wording changes no counts and adds no text row
    select count(*) into c from public.localized_text;
    if c <> (select texts from v55_state) then raise exception 'v55: % text rows, expected % unchanged', c, (select texts from v55_state); end if;
    select count(*) into c from public.localized_text where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v55_state) then
        raise exception 'v55: % definition rows, expected % unchanged — a definition is re-worded, never removed', c, (select defs from v55_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v55_state) then raise exception 'v55: % answer rows, expected unchanged — this batch does not touch answers', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v55_state) then raise exception 'v55: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v55_state) then raise exception 'v55: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v55_state) then raise exception 'v55: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v55_state) then raise exception 'v55: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v55_state) then raise exception 'v55: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v55_state) then raise exception 'v55: % word-form rows, expected unchanged', c; end if;

    -- every ruled definition now states what was ruled, and none of the ruled-away sentences is left
    select count(*) into c from v55_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.new_text;
    if c <> 20 then raise exception 'v55: % of the definitions state the ruled wording, expected all', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
        and lt.owner_id in (select sense_id from v55_def) and lt.content in (select old_text from v55_def);
    if c <> 0 then raise exception 'v55: % definitions still state the ruled-away sentence', c; end if;
    -- the kept and held senses still state exactly the sentence the sheet quoted
    select count(*) into c from v55_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 14 then raise exception 'v55: % kept or held definitions changed, expected none to', c; end if;
    -- what is still stated twice among the senses this batch read. Exactly two pairs are left on
    -- purpose, the ones the owner held as register-only (czó(ł)! 107/45673, zagrzôc sã 9471/44685):
    -- their ruling is that nothing here can be re-worded, so their groups stay open and recorded.
    -- Any third would mean a re-wording did not land.
    select count(*) into c from (
        select lt.content from public.localized_text lt
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
           and lt.owner_id in (select sense_id from v55_def union select sense_id from v55_hold)
         group by 1 having count(distinct lt.owner_id) > 1) x;
    if c <> 2 then raise exception 'v55: % definition wordings are stated by two senses of the batch, expected exactly the 2 held pairs', c; end if;
    -- and every sense touched here still has exactly one definition
    select count(*) into c from (
        select s.id from public.sense s
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = s.id
               and lt.field = 'definition' and lt.language = 'pl'
         where s.id in (select sense_id from v55_def union select sense_id from v55_hold)
         group by 1 having count(lt.id) <> 1) x;
    if c <> 0 then raise exception 'v55: % senses do not state exactly one definition', c; end if;
    raise notice 'v55: 20 definitions re-worded as the sheet drafts them, 14 kept or held unchanged, nothing else moved';
end
$do$;
