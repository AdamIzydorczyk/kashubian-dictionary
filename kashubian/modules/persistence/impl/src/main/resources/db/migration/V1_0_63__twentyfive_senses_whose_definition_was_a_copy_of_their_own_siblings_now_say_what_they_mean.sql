-- Twenty-five senses stop stating a definition that belongs to their own sibling. Sheet:
-- dictionary/db/audit/rewording-batch-07a-same-definition.csv, approved by the owner 2026-12-31 as drafted (D43).
--
-- The class: 715 pairs of senses state a byte-identical definition text under ONE article
-- (dictionary/db/audit/same-definition-class.csv). In most of them the two senses answer with completely different
-- words, so the shared text cannot describe both — for one of the two senses it is a copy that hides what its own
-- translation rows state. D43 ruled shapes A and B of that class as re-wording work: the sense whose text is a copy
-- gets a definition of its own, written from its own answer rows, nothing invented.
--
--   * `kót` 46412 states „Poobijane, wyszczerbione, porysowane naczynie, z którego się pije“ — that is its sibling
--     1604 (sfatygowany kubek, ramponierter Becher) — while 46412 itself answers szklanka / Glas, Trinkglas /
--     drinking glass, tumbler.
--   * `krzëkwa` 46418 states the drifting snow of 2075 (śnieżyca, Schneetreiben) and answers tęgi mróz / strenger
--     Frost, klirrende Kälte / bitter frost.
--   * `klapë` 46862 states the act of badmouthing of 1268 and answers the thing told: plotka, obmowa / Gerücht,
--     Klatsch / rumour, piece of gossip.
--
-- Two rows are inverted pairs: the shared text describes the newer sense, so it is the older sense that is re-worded
-- (`matczin` 3317 answers maki / Mohnblumen, poppies and a lemur; `matkòwizna` 3326 answers matecznik / Waldversteck,
-- Weiselzelle). The sheet's `finding_for_the_owner` column says so per row.
--
-- Measured against production 1.0.62 before writing, and re-measured by the guards below:
--   * the class is 692 groups / 715 pairs; each of these 25 senses shares its definition text with exactly the
--     sibling named in the sheet, and after the repair the class is 666 groups / 689 pairs — it cannot leave a pair
--     behind under another sense. The drop is 26, not 25, because one listed sense (47013) is claimed by two
--     articles (2240 and 36301) and therefore leaves a group in each of them.
--   * no draft states a definition text that exists anywhere in the corpus today, and none would put two senses of
--     one article in the same words; the generator checked that before writing, the guard checks it again here.
--   * nothing else moves: no answer row, sentence, sense, meaning, entry or word form is touched, and every text row
--     except the 25 definition rows is hashed unchanged.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v63_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v63_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (46399, $d63$Kraj/region zamieszkiwany przez Kaszubów, też ludność mieszkająca w kraju/regionie o nazwie Kaszuby.$d63$, $d63$Kaszuby jako kraina i jej obszar; kraj, w którym Kaszubi mieszkają — nie ich wspólnota.$d63$, 131),
    (46400, $d63$Partykuła osłabiająca dosłowność wyrazu, wyrażenia, do którego się odnosi; niby.$d63$, $d63$W odpowiedzi przeczącej: jakżeby, czyż mogłoby być inaczej — że coś jest całkiem niepodobne do powiedzianego.$d63$, 282),
    (46405, $d63$Długi i gruby kij, najczęściej drewniany lub gumowy, zwykle tępo zakończony.$d63$, $d63$Kostur o zgiętej górnej części, laska, na której się podpierają idąc.$d63$, 989),
    (46407, $d63$Jednostka administracyjna (terytorialna) różnych Kościołów, m.in. rzymskokatolickiego, prawosławnego czy anglikańskiego.$d63$, $d63$Urząd, godność i władza arcybiskupa; arcybiskupstwo jako urząd, a nie jako terytorium diecezji.$d63$, 1102),
    (46862, $d63$Niesprawdzona lub kłamliwa wiadomość o kimś przekazywana innym, najczęściej w celu zaszkodzenia osobie, której plotka dotyczy.$d63$, $d63$Plotka, obmowa chodząca między ludźmi o kimś; wieść, której nikt nie sprawdził.$d63$, 1268),
    (46412, $d63$Poobijane, wyszczerbione, porysowane naczynie, z którego się pije.$d63$, $d63$Naczynie ze szkła, z którego się pije; szklanka.$d63$, 1604),
    (46415, $d63$Drewniany budynek, raczej na wsi lub w górach.$d63$, $d63$Chata, domek, w którym się mieszka; także leśna chatka.$d63$, 1823),
    (46740, $d63$Długa i nudna mowa zawierająca napuszone pouczenie.$d63$, $d63$Pouczenie, upomnienie; formalne ostrzeżenie, na przykład policyjne albo prawne.$d63$, 26774),
    (46956, $d63$Ludzie mający wspólnego przodka, spokrewnieni ze sobą.$d63$, $d63$Krewniacy; krewni ze strony wujostwa i pokrewieństwo między nimi.$d63$, 10951),
    (46757, $d63$O człowieku odznaczającym się słabą budową ciała lub słabym zdrowiem; mizerny.$d63$, $d63$Słaby; nie mocny, nie dobry — o sile, jakości albo wartości, nie o budowie człowieka.$d63$, 27977),
    (46418, $d63$Wirowanie śniegu pod wpływem bardzo silnego wiatru, zarówno śniegu unoszonego z ziemi (zamieć) jak i podczas jego silnych opadów (zawieja, zadymka).$d63$, $d63$Tęgi mróz, siarczysty ziąb, który kłuje i trzeszczy.$d63$, 2075),
    (46419, $d63$Taki, który jest czemuś lub komuś coś winien, lub czemuś się sprzeciwia.$d63$, $d63$Winien, dłużny; też winny czemuś — o tym, kto coś komuś zalega.$d63$, 2092),
    (46422, $d63$Dawniej: zajmowanie się handlem, sprzedawanie.$d63$, $d63$Kupczenie, zbywanie towaru na pokaz — z odcieniem pogardy.$d63$, 2253),
    (46423, $d63$Stan pogodowy, o niebie pokrytym chmurami. Sychta: 'mgła, mżawka'.$d63$, $d63$Pochmurność; niebo zasnute chmurami i z tego ponurość, mglisto dnia.$d63$, 2297),
    (46428, $d63$Rzeczownik od przymiotnika: lëchi. Zdarzenie przynoszące stratę, ból, problemy, cierpienie itp.$d63$, $d63$Tragedia, straszne nieszczęście; o czymś, co jest niedolą w najwyższym stopniu.$d63$, 2563),
    (47013, $d63$Odznaczający się przychylnością, wyrozumiałością; odpowiedni dla ludzi, godny ludzi.$d63$, $d63$Wyrozumiały, pobłażliwy; przychylny drugiemu i gotowy mu darować.$d63$, 39839),
    (46794, $d63$Dawny nieprzemakalny płaszcz ze swojskiego płótna, nasycony pokostem, sięgający do kolan, z szerokimi rękawami, z jednym rzędem guzików, wysoko zapięty pod szyją, bez pasa.$d63$, $d63$Sztormiak; nieprzemakalna kurtka żeglarska, odzież na deszcz i wiatr od morza.$d63$, 35470),
    (46431, $d63$Ludzie zamieszkujący wspólne terytorium, mający wspólną kulturę i język, zazwyczaj niemający świadomości narodowej; szczep, grupa etniczna.$d63$, $d63$Plemię; wspólnota pochodząca od wspólnych przodków, mieszkająca na jednym terenie.$d63$, 2721),
    (46432, $d63$Pewna ilość przedmiotów związanych razem.$d63$, $d63$Pęk, wiązka; kilka rzeczy razem związanych, na przykład kluczy albo kwiatów.$d63$, 2722),
    (46434, $d63$Nieoszkolny otwór na strychu, otwór na pokładzie statku prowadzący do jego wnętrza, wejście na szopę lub do piwnicy, otwór w suficie, przez który spuszczają siano dla bydła.$d63$, $d63$Wejście, wstęp; otwór albo droga, którą się wchodzi do środka, także wejście w technice (input).$d63$, 2725),
    (46845, $d63$Zero, pstro, guzik, figa.$d63$, $d63$Nic, żadna rzecz; w zaprzeczeniu: nic nie wart, nic nie wiedzieć.$d63$, 45175),
    (46764, $d63$Przenośnie o zawartości przedmiotu do spożywania pokarmów (w postaci miseczki na trzonku) - tyle, ile się w niej zmieści.$d63$, $d63$Trochę, nieco, odrobina; tyle, ile się bierze na łyżkę.$d63$, 28750),
    (46440, $d63$Duży kawał chleba odkrajany z bochenka.$d63$, $d63$Zdrowa kromka, ogromny kawał chleba odcięty od bochenka.$d63$, 3144),
    (3317, $d63$Przynależny matce.$d63$, $d63$Maki; też lemur, małpa z Madagaskaru.$d63$, 46442),
    (3326, $d63$Majątek matki.$d63$, $d63$Matecznik; głęboka leśna głusza, a w pasiece komórka, w której żyje matka roju.$d63$, 46443);

create temp table v63_here as
select count(distinct d.sense_id) as listed_here from v63_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

-- the class, counted the way it was measured: groups of >=2 senses of one article stating one definition text
create function v63_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: the defect is really there, and the drafts are really new
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    select count(*) into c from v63_senses;
    if c <> 25 then raise exception 'v63: % senses listed, expected 25', c; end if;

    if (select listed_here from v63_here) = 0 then
        raise notice 'v63: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v63_here) <> 25 then
        raise exception 'v63: only % of the 25 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v63_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v63_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v63: % senses do not state the text the sheet read', c; end if;

    -- and they state it jointly with the sibling the sheet names: that shared text IS the defect
    select count(*) into c from v63_senses d
      where not exists (select 1 from public.localized_text lt
                         where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                           and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v63: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;

    -- no draft is a text that already exists somewhere, and none would duplicate a sibling's wording
    select count(*) into c from v63_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v63: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v63_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v63: % drafts would leave two senses of one article worded alike', c; end if;

    -- the class as measured
    select groups, pairs into g, p from v63_class();
    if g <> 692 or p <> 715 then raise exception 'v63: class is % groups / % pairs, expected 692 / 715', g, p; end if;
    raise notice 'v63: 25 senses re-worded from their own answers; class measured at 692 groups / 715 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every text row this file must not change
-- ---------------------------------------------------------------------------
create temp table v63_state as
select (select count(*) from public.localized_text)      as texts,
       (select count(*) from public.localized_text
         where owner_table='sense' and field='definition') as definitions,
       (select count(*) from public.translation)         as answers,
       (select count(*) from public.example)             as examples,
       (select count(*) from public."quote")             as quotes,
       (select count(*) from public.sense)               as senses,
       (select count(*) from public.meaning)             as meanings,
       (select count(*) from public.kashubian_entry)     as entries,
       (select count(*) from public.word_form)           as forms,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                              || lt.language || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt
         where not (lt.owner_table='sense' and lt.field='definition'
                    and lt.owner_id in (select sense_id from v63_senses)))     as untouched_texts;

-- ---------------------------------------------------------------------------
-- 3. the re-wording — the sense is matched by the exact text it states, never by a row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v63_senses d
 where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
   and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 4. after: the 25 say what their own answers say, the class is 25 pairs smaller, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; h text;
begin
    if (select listed_here from v63_here) = 0 then return; end if;

    -- every listed sense now states its approved text
    select count(*) into c from v63_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v63: % senses do not state the approved text', c; end if;

    -- and no listed pair shares a definition text any more
    select count(*) into c from v63_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sibling_id
                       and lt.content = (select new_definition_pl from v63_senses x where x.sense_id = d.sense_id));
    if c <> 0 then raise exception 'v63: % pairs still state one definition text', c; end if;

    -- the class, re-measured: exactly the 25 pairs repaired, nothing else left the class. The class drops by 26
    -- groups and 26 pairs, not 25, because one listed sense (47013, „lëdzczi“ wyrozumiały) is claimed by two
    -- articles (2240 and 36301) and leaves a group in each of them; every other listed sense leaves exactly one.
    select groups, pairs into g, p from v63_class();
    if g <> 666 or p <> 689 then raise exception 'v63: class left at % groups / % pairs, expected 666 / 689', g, p; end if;

    -- no count moves: this file re-words text, it adds and removes nothing
    select count(*) into c from public.localized_text;
    if c <> (select texts from v63_state) then raise exception 'v63: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table='sense' and field='definition';
    if c <> (select definitions from v63_state) then raise exception 'v63: % definition rows, expected one per sense as before', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v63_state) then raise exception 'v63: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v63_state) then raise exception 'v63: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v63_state) then raise exception 'v63: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v63_state) then raise exception 'v63: % senses, expected unchanged — this file splits and merges nothing', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v63_state) then raise exception 'v63: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v63_state) then raise exception 'v63: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v63_state) then raise exception 'v63: % word-form rows, expected unchanged', c; end if;

    -- every text row except the 25 is byte-for-byte what it was
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id))
      into h from public.localized_text lt
     where not (lt.owner_table='sense' and lt.field='definition'
                and lt.owner_id in (select sense_id from v63_senses));
    if h is distinct from (select untouched_texts from v63_state) then
        raise exception 'v63: some text row outside the 25 changed — this file re-words 25 definitions and nothing else';
    end if;
    raise notice 'v63: 25 senses now state their own meaning; the same-definition class is 25 pairs smaller; every other text row unchanged';
end
$do$;

drop function v63_class();
