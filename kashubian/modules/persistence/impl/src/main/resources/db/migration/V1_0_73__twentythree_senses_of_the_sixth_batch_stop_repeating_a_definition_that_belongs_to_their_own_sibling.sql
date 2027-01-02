-- Twenty-three senses of the sixth batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07f-same-definition.csv, approved by the owner 2027-01-02 as
-- presented (D53) — the sixth batch of the class ruled in D43 (dictionary/db/audit/same-definition-class.csv),
-- selected from the full class snapshot (dictionary/db/audit/same-definition-class-state-1.0.72.csv, the
-- answer-disjoint shape) under the standing exclusions. Two sheet rows are held_serious_doubt and are NOT
-- applied: 2256 żabiónka and 3835 zakùrzëc — both copy sides answer only with inflected form fragments
-- (the òpaszé shape); they await the owner's fragment-answer ruling.
--
-- Seven rows are inverted — the shared text in fact states the newer sense, so the older one's text is the
-- copy: czó! 106 (its answers are hej! / hallo! / hi!), kòlfektór 5169 (host in computing/biology vs the
-- hostessa sense), kòsmiéń 1673 (its answers are kosmal / shaggy person — the shared withers text belongs
-- to kośmień 46413, matching the Q6 source research), kùpiecczi 2251 (handlarski vs the kupiecki sense),
-- kùżel 2342 (the horsefly vs the toy-top sense 46424), zãbiskò 4805 (a mock form of address to an older
-- man vs the zębisko sense), zdatnie 4898 (suitably vs the zdolnie sense).
-- Two rows clear two articles at once: marka 30622 (articles 2809 and 26380 òpiniô) and zãbiskò 4805
-- (articles 4236 and 4237).
--
-- Measured against this schema state (1.0.72) before writing and asserted by the guards below: the class is
-- 538 groups / 555 pairs; every target's text is shared with exactly one sibling inside each article that
-- claims it (the multi-article rows above: exactly one inside each of the two); no draft states any
-- definition text that exists anywhere in the corpus. After the repair the class is 513 groups / 530 pairs
-- — measured on a scratch copy before this file was written: 25 pairs and 25 groups leave (the 23 pairs,
-- and each multi-article row's second pair). No answer row, sentence, sense, meaning, entry or word form
-- is touched, and no text row but these 23 definition rows changes.
--
-- The owner's standing instruction of 2027-01-02 (D53): with the method proven across four batches, further
-- batches of this class apply automatically — wording only ever composed from the target's own answer rows,
-- serious doubt still held — without asking for each batch.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
create temp table v73_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v73_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (106, $d73$Wykrzyknik używany, by zwrócić na coś uwagę rozmówcy.$d73$, $d73$Wykrzyknik służący do powitania kogoś lub zwrócenia na siebie uwagi.$d73$, 45675),
    (46859, $d73$Przysłówek wskazujący na coś.$d73$, $d73$Dokładnie tak, właśnie; tu i teraz, dokładnie w tym miejscu lub czasie.$d73$, 110),
    (46398, $d73$Partykuła wskazująca na coś.$d73$, $d73$Partykuła wyrażająca potwierdzenie: właśnie tak, dokładnie to, jak najbardziej.$d73$, 111),
    (46402, $d73$Określenie obfitości, tęgości, płodności.$d73$, $d73$Krzepa; stan bycia krzepkim, pełnym sił; robustność, wytrzymałość.$d73$, 406),
    (46404, $d73$Ropny wykwit na skórze w postaci pęcherzyka wypełnionego płynem surowiczym lub ropnym, powstający zwykle z gruczołów łojowych; krosta.$d73$, $d73$Mały czyrak; drobna ropna zmiana skóry.$d73$, 799),
    (46409, $d73$Pogardliwie, pejoratywnie o małym dziecku.$d73$, $d73$Instrument muzyczny z grupy błonofonowych, przybity lub uderzany: bęben.$d73$, 1394),
    (5169, $d73$Pracownik lub pracownica lokalu gastronomicznego wskazujący gościom wolny lub zarezerwowany przez nich stolik.$d73$, $d73$W informatyce: dostawca usług lub zasobów komputerowych; w biologii: organizm żywiący inny organizm.$d73$, 46480),
    (46810, $d73$Współcześnie rodzaj niskiego obuwia, obudowanego wokół palców (lub nie), a odsłoniętego w okolicach pięty, wykonanego z różnych materiałów, tworzywa sztucznego, materiałów naturalnych lub z różnych materiałów.$d73$, $d73$Klapek: klapka z podeszwą trzymana przez pasek między palcami; sandał plażowy.$d73$, 38760),
    (1673, $d73$Część grzbietu konia nad przednimi łopatkam (na której spoczywa naszelnik, kasz. nôszijk, przymocowany do dyszla - Sychta); przednie łopatki konia, krowy; miejsce pod siodłem (Atlas językowy kaszubszczyzny).$d73$, $d73$Kudłata głowa; nieuczesana, kudłata osoba.$d73$, 46413),
    (46416, $d73$Część kołowrotka, ruchoma iglica w formie wysokiego stożka nakładana na kij przęślicy, nawija się na nią kądziel.$d73$, $d73$Mały pierścień; pierścieniec.$d73$, 1883),
    (2251, $d73$Taki, który łączy się z kupiectwem, kupcem.$d73$, $d73$Dotyczący handlarza lub przekupnia; związany z drobnym handlem.$d73$, 46421),
    (2342, $d73$Nazwa zabawki dziecięcej: bąk do kęcenia.$d73$, $d73$Duża, kłująca, krwiossąca muchówka: bąk.$d73$, 46424),
    (46429, $d73$Mogący postępować zgodnie z własną wolą; samodzielny, niezależny.$d73$, $d73$Mający wolny czas, do swojej dyspozycji; też: powolny, nieśpieszny.$d73$, 2706),
    (46871, $d73$Przysłówek od : lóz.$d73$, $d73$W sposób stanowiący odrębną całość, nie razem z innymi.$d73$, 2709),
    (46433, $d73$Pewna ilość złączona w całość np. zboża.$d73$, $d73$Kilka rzeczy związanych lub splecionych razem; też: snop promieni (wiązka światła).$d73$, 2724),
    (46815, $d73$Odczuwanie głodu lub chęć spożycia określonego pokarmu.$d73$, $d73$Stan potrzeby jedzenia; też: szeroki brak żywności.$d73$, 40135),
    (30622, $d73$Sposób, w jaki oceniają coś lub kogoś inni (zła albo dobra sława u ludzi, złe albo dobre imię u ogółu - Doroszewski).$d73$, $d73$Znak towarowy przedsiębiorcy lub producenta, oznaczający pochodzenie i jakość towaru.$d73$, 30626),
    (46450, $d73$Nadmierne nagromadzenie tkanki tłuszczowej w organizmie.$d73$, $d73$Udział lub ilość tłuszczu w czymś; tłustość.$d73$, 3693),
    (3698, $d73$Mały ptak z rodziny łuszczakowatych (Coccothraustes coccothraustes).$d73$, $d73$Dawniejsze, regionalne określenie ptaka: pestkojad.$d73$, 46451),
    (46462, $d73$Dotyczący wartości, norm, ocen i zasad postępowania uznanych w jakimś społeczeństwie lub środowisku za dobre i właściwe.$d73$, $d73$W sposób zgodny z uznawanymi obyczajami i przyzwoitością.$d73$, 4361),
    (4805, $d73$Zgrubienie od ząb.$d73$, $d73$Ironizująca, potoczna forma zwrotu do starszego mężczyzny.$d73$, 46891),
    (4898, $d73$W sposób światczący o czymś lub czyichś zdolnościach, dobrych właściwościach.$d73$, $d73$W sposób właściwy, odpowiedni dla czegoś; stosownie do celu.$d73$, 46474),
    (5758, $d73$Zdrobnienie od zôùsznica.$d73$, $d73$Boczną część twarzy pod okiem; też: uderzenie dłonią w twarz.$d73$, 5757);

create temp table v73_here as
select count(distinct d.sense_id) as listed_here from v73_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v73_state as
select (select count(*) from public.localized_text)   as texts,
       (select count(*) from public.sense)            as senses,
       (select count(*) from public.meaning)          as meanings,
       (select count(*) from public.translation)      as answers,
       (select count(*) from public.example)          as examples,
       (select count(*) from public.quote)            as quotes;

-- the class, counted the way the audit counts it (the v67/v68/v69/v70/v72 function)
create function v73_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v73_senses;
    if c <> 23 then raise exception 'v73: % senses listed, expected 23', c; end if;

    if (select listed_here from v73_here) = 0 then
        raise notice 'v73: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v73_here) <> 23 then
        raise exception 'v73: only % of the 23 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v73_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v73_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v73: % senses do not state the text the sheet read', c; end if;

    -- the sibling named by the sheet shares it...
    select count(*) into c from v73_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v73: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;

    -- ...and inside EVERY article that claims the target, exactly one other sense shares it —
    -- a strict pair per article; the two multi-article rows are each a strict pair in both articles
    select count(*) into c from v73_senses d
      where exists (
        select 1 from public.meaning m
         where m.sense_id = d.sense_id
           and (select count(distinct m3.sense_id)
                  from public.meaning m3
                  join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                       and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
                 where m3.entry_id = m.entry_id and m3.sense_id <> d.sense_id) <> 1);
    if c <> 0 then raise exception 'v73: % of the targets are not in the strict pairs the sheet measured', c; end if;

    -- no draft is a text that already exists anywhere
    select count(*) into c from v73_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v73: % drafts repeat a definition text that already exists', c; end if;

    -- the class and the counts as measured
    select groups, pairs into g, p from v73_class();
    if g <> 538 or p <> 555 then raise exception 'v73: class is % groups / % pairs, expected 538 / 555', g, p; end if;
    if (select texts from v73_state) <> 121233 or (select senses from v73_state) <> 44053
       or (select meanings from v73_state) <> 46280 or (select answers from v73_state) <> 184549 then
        raise exception 'v73: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v73_state), (select senses from v73_state),
            (select meanings from v73_state), (select answers from v73_state);
    end if;
    raise notice 'v73: 25 pairs measured as ruled (23 units, two claimed under two articles each); class at 538 groups / 555 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording: each text is replaced only where the ruled old text stands
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v73_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 3. after: every pair is worded apart, the siblings kept their text, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v73_here) = 0 then
        raise notice 'v73: unseeded schema — nothing was re-worded, guards stand down';
        return;
    end if;

    select count(*) into c from v73_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v73: % senses do not state their ruled text', c; end if;
    select count(*) into c from v73_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v73: % senses still state the copied text', c; end if;
    select count(*) into c from v73_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v73: % siblings lost the text they own', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v73_state) then
        raise exception 'v73: % text rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v73_state) then raise exception 'v73: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v73_state) then raise exception 'v73: % meaning rows, unchanged expected', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v73_state) then raise exception 'v73: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v73_state) then raise exception 'v73: % example rows, unchanged expected', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v73_state) then raise exception 'v73: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v73_class();
    if g <> 513 or p <> 530 then
        raise exception 'v73: class is % groups / % pairs, expected 513 / 530', g, p;
    end if;
    raise notice 'v73: applied and verified: 23 senses worded from their own answers, 25 pairs (two multi-article) and 25 groups gone, 23 siblings byte-untouched, class 513 groups / 530 pairs, all counts unchanged';
end
$do$;
