-- Twenty-five senses of the third batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07c-same-definition.csv, approved by the owner 2026-12-31 as drafted
-- (D45), the third batch of the class ruled in D43 (dictionary/db/audit/same-definition-class.csv).
--
-- The class: pairs of senses that state a byte-identical definition text under ONE article. In most of them the two
-- senses answer with completely different words, so the shared text cannot describe both — for one of the two it is a
-- copy that hides what its own translation rows state. Batches 7a (V1_0_63) and 7b (V1_0_64) took the first 50 pairs;
-- this file takes the next 25 under the same selection: zero token overlap between the two answer sets, one pair per
-- article, none already in the re-wording pool, ruled by D36, placeholder-shaped, or recorded as not wordable.
--
--   * three from this batch show the shape: `zómczëti` 46484 states „Związany z zamkiem“ as its sibling 5703 means it (zamczysty = burgenreich, full of castles) while it itself answers
--     zamkowy / Schloss-, Burg- / castle hill, lock (adj.); `òbòra` 46534 states the cowshed of 8141 (Kuhstall, obora)
--     while it answers podwórze / Hof, Bauernhof / courtyard, farmyard; `pestri` 46958 states nakrapiany / speckled
--     (11251) while it answers pstry, srokaty / gescheckt, piebald, pinto of a horse or cow.
--   * two rows are inverted: the shared text describes the NEWER sense, so it is the older one whose text is the copy —
--     `òbiérzka` 7894 answers obrzynka / Abschnitt, Beschneiden / trimming, offcut while the text names the piętka
--     sense 46930, and `ùceszny` 9313 answers pocieszający / tröstlich, ermutigend / comforting while the text states
--     the ucieszny sense 46556. Two more rows state where the shared text is only half true of each side (`òpaczny`
--     46559 vs 9601 „na opak, błędnie“; `pielgrzimka` 46597 = the pilgrimage itself vs 11568 = the woman walking it).
--
-- Measured against production 1.0.64 before writing, and re-measured by the guards below:
--   * the class is 641 groups / 664 pairs; each of these 25 senses shares its definition text with exactly the
--     sibling named in the sheet, and after the repair the class is 616 groups / 639 pairs — exactly 25 groups and 25
--     pairs leave it, and no sense of this batch is claimed by two articles.
--   * no draft states a definition text that exists anywhere in the corpus today, and none would put two senses of
--     one article in the same words.
--   * nothing else moves: no answer row, sentence, sense, meaning, entry or word form is touched, and every text row
--     except the 25 definition rows is hashed unchanged.
--
-- The pairs of this class that cannot be worded at all are recorded in
-- dictionary/db/audit/same-definition-not-draftable.csv (29 rows).

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v65_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v65_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (46484, $d65$Związany z zamkiem.$d65$, $d65$Zamkowy — o tym, co należy do zamka (budowli) albo służy do zamka (w drzwiach).$d65$, 5703),
    (46486, $d65$Przedmiot z brązu w kształcie odwróconego kielicha, z metalowym drążkiem w środku, który uderzając o jego ściany, wydaje głośny dźwięk; też: ten dźwięk.$d65$, $d65$Obwód koła, obręcz, na której trzyma się opona.$d65$, 5962),
    (46487, $d65$Gorączka lub uczucie zimna połączone z drżeniem mięśni pojawiające się w chorobie.$d65$, $d65$Gorączka, febra; choroba, w której na przemian trzęsie i pali.$d65$, 5986),
    (46702, $d65$Osoba, która chodzi jakimiś drogami w celu turystycznym.$d65$, $d65$Wędrowiec; ten, co idzie pieszo drogą, a nie ten, co zwiedza dla zabawy.$d65$, 21992),
    (46491, $d65$Ogół cech stanowiących o tym, że ktoś lub coś sprawia miłe wrażenie, uczucie zadowolenia.$d65$, $d65$Wdzięk, powab; to, co w kimś albo w czymś podoba się, bo jest piękne.$d65$, 6225),
    (46505, $d65$Pochodzący z tego samego kraju, z tej samej okolicy lub miejscowości$d65$, $d65$Swojski, miejscowy, domowy; taki, jaki jest u nas w doma.$d65$, 6552),
    (46512, $d65$O czynności udawanej, pozorowanej.$d65$, $d65$Niby, jakoby; tak, że tylko się podaje, iż jest, a nie jest naprawdę.$d65$, 6817),
    (46920, $d65$Na sposób niezgodny z wartościami, normami postępowania uznanymi w danej społeczności za dobre i właściwe.$d65$, $d65$Nieobyczajnie, sprośnie; w sposób, którego nie wypadło mówić ani robić przy ludziach.$d65$, 7329),
    (46520, $d65$Taki, który jest niezręczny niezdarny.$d65$, $d65$Partacki, zrobiony bez rzemiosła; o robocie zrobionej byle jak.$d65$, 7338),
    (46526, $d65$W sposób nowy, od nowa.$d65$, $d65$Świeżo; dopiero co zrobione, przed chwilą z pieca albo z ręki.$d65$, 7596),
    (46527, $d65$Dopiero co wytworzone, całkiem nowe.$d65$, $d65$Nowomodny, na nową modę; taki, co idzie za nowym zwyczajem.$d65$, 7604),
    (47006, $d65$Osoby, które zgromadziły się / zebrały się w określonym miejscu, mieszkają na jakimś obszarze.$d65$, $d65$Tłum ludzi, ludność; razem zebrani ludzie, bez liku.$d65$, 35189),
    (46528, $d65$Pełen wrzasku, narzucanie się komuś, uporczywe domaganie się/.$d65$, $d65$Wrzaskliwość; taki krzyk i zgiełk, że aże w uszach dzwoni.$d65$, 7740),
    (46817, $d65$Źródło oświetlenia: np. świeca, lampa, reflektor w pojeździe.$d65$, $d65$Światło; to, co idzie od świecy, lampy albo reflektorów i daje widzieć.$d65$, 40251),
    (7894, $d65$Kromka chleba odcięta z brzegu bochenka.$d65$, $d65$Obcinanie, obrzynka; to, co się odcina od brzegu, i samo odcięcie.$d65$, 46930),
    (46534, $d65$Budynek przeznaczony dla bydła, głównie dla krów.$d65$, $d65$Podwórze, dziedziniec przy chałupie albo w zagrodzie.$d65$, 8141),
    (46548, $d65$Godny pozytywnej oceny, dobry pod jakimś względem.$d65$, $d65$Wartościowy, cenny; taki, co ma w sobie wartość dla kogoś.$d65$, 8698),
    (9313, $d65$Wywołujący śmiech, wesołość.$d65$, $d65$Pocieszający, dodający otuchy; taki, co podnosi na duchu.$d65$, 46556),
    (46559, $d65$Robiony, rozumiany itp. na opak, błędnie, niewłaściwie; też: robiący coś inaczej niż trzeba.$d65$, $d65$Opaczny, zrobiony albo zrozumiany nie tak jak trzeba; błędny.$d65$, 9601),
    (46576, $d65$Ten, kto ma nad kimś jakąś władzę.$d65$, $d65$Władca; ten, co trzyma władzę nad ludem.$d65$, 10700),
    (46581, $d65$Czyjaś obecność przy kimś; grono osób zaprzyjaźnionych lub grupa osób (też: jedna osoba) stanowiąca czyjeś najbliższe otoczenie.$d65$, $d65$Zebranie ludzi; ludzie zebrani razem w jednym miejscu.$d65$, 10910),
    (46585, $d65$Jeden z elementów, na które dzieli się jakaś całość, pewna ilość z całości.$d65$, $d65$Dział, rozdział, część całości wyodrębniona porządkiem — księgi, pisma, urzędu.$d65$, 10980),
    (46958, $d65$Odznaczający się rozmaitością barw.$d65$, $d65$Pstry, srokaty; w łatych różnych barw, takich jak ma koń albo krowa.$d65$, 11251),
    (46594, $d65$Będący w ciągłym ruchu, aktywny.$d65$, $d65$Swawolny, figlarny; taki, co się wygłupia i nie zna hamu w zabawie.$d65$, 11368),
    (46597, $d65$O kobiecie uczestniczącej w wędrówce do miejsc świętych.$d65$, $d65$Pielgrzymka; wędrowanie do miejsc świętych, sama droga i to, co się idzie.$d65$, 11568);

create temp table v65_here as
select count(distinct d.sense_id) as listed_here from v65_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

-- the class, counted the way it was measured: groups of >=2 senses of one article stating one definition text
create function v65_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v65_senses;
    if c <> 25 then raise exception 'v65: % senses listed, expected 25', c; end if;

    if (select listed_here from v65_here) = 0 then
        raise notice 'v65: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v65_here) <> 25 then
        raise exception 'v65: only % of the 25 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v65_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v65_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v65: % senses do not state the text the sheet read', c; end if;

    -- and they state it jointly with the sibling the sheet names: that shared text IS the defect
    select count(*) into c from v65_senses d
      where not exists (select 1 from public.localized_text lt
                         where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                           and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v65: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;

    -- no draft is a text that already exists somewhere, and none would duplicate a sibling's wording
    select count(*) into c from v65_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v65: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v65_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v65: % drafts would leave two senses of one article worded alike', c; end if;

    -- the class as measured
    select groups, pairs into g, p from v65_class();
    if g <> 641 or p <> 664 then raise exception 'v65: class is % groups / % pairs, expected 641 / 664', g, p; end if;
    raise notice 'v65: 25 senses re-worded from their own answers; class measured at 641 groups / 664 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every text row this file must not change
-- ---------------------------------------------------------------------------
create temp table v65_state as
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
                    and lt.owner_id in (select sense_id from v65_senses)))     as untouched_texts;

-- ---------------------------------------------------------------------------
-- 3. the re-wording — the sense is matched by the exact text it states, never by a row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v65_senses d
 where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
   and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 4. after: the 25 say what their own answers say, the class is 25 pairs smaller, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; h text;
begin
    if (select listed_here from v65_here) = 0 then return; end if;

    -- every listed sense now states its approved text
    select count(*) into c from v65_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v65: % senses do not state the approved text', c; end if;

    -- and no listed pair shares a definition text any more
    select count(*) into c from v65_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sibling_id
                       and lt.content = (select new_definition_pl from v65_senses x where x.sense_id = d.sense_id));
    if c <> 0 then raise exception 'v65: % pairs still state one definition text', c; end if;

    -- the class, re-measured: exactly the 25 pairs repaired, nothing else left the class
    select groups, pairs into g, p from v65_class();
    if g <> 616 or p <> 639 then raise exception 'v65: class left at % groups / % pairs, expected 616 / 639', g, p; end if;

    -- no count moves: this file re-words text, it adds and removes nothing
    select count(*) into c from public.localized_text;
    if c <> (select texts from v65_state) then raise exception 'v65: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table='sense' and field='definition';
    if c <> (select definitions from v65_state) then raise exception 'v65: % definition rows, expected one per sense as before', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v65_state) then raise exception 'v65: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v65_state) then raise exception 'v65: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v65_state) then raise exception 'v65: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v65_state) then raise exception 'v65: % senses, expected unchanged — this file splits and merges nothing', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v65_state) then raise exception 'v65: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v65_state) then raise exception 'v65: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v65_state) then raise exception 'v65: % word-form rows, expected unchanged', c; end if;

    -- every text row except the 25 is byte-for-byte what it was
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id))
      into h from public.localized_text lt
     where not (lt.owner_table='sense' and lt.field='definition'
                and lt.owner_id in (select sense_id from v65_senses));
    if h is distinct from (select untouched_texts from v65_state) then
        raise exception 'v65: some text row outside the 25 changed — this file re-words 25 definitions and nothing else';
    end if;
    raise notice 'v65: 25 senses now state their own meaning; the same-definition class is 25 pairs smaller; every other text row unchanged';
end
$do$;

drop function v65_class();
