-- Twenty-two senses of the fourth batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07d-same-definition.csv, approved by the owner 2027-01-01 as drafted
-- (D48, under Q2 of the question batch ruled in D47), the fourth batch of the class ruled in D43
-- (dictionary/db/audit/same-definition-class.csv). Three rows of the sheet are held_serious_doubt and are NOT
-- applied here: 7087 òblëpiac (its answers mix an adjective and a verb), 8432 òpaszé (its answers are only
-- fragments — the môltëch shape), 10267 piérda (pl:wiatr may be a euphemism of the keeper's reading).
--
-- The class: pairs of senses that state a byte-identical definition text under ONE article. In most of them the two
-- senses answer with completely different words, so the shared text cannot describe both — for one of the two it is a
-- copy that hides what its own translation rows state. Batches 7a–7c (V1_0_63/64/65) took the first 75 pairs;
-- this file takes the next 22 under the same selection: zero token overlap between the two answer sets, one pair
-- per article, none already in the re-wording pool, ruled by D36, placeholder-shaped, or recorded as not wordable.
--
--   * three from this batch show the shape: `mgłosc` 41886 states „Brak wystarczających sił związanych ze
--     zdrowiem.“ as its sibling 3667 means it (osłabienie / Schwächung / weakness) while it itself answers
--     prawie omdlenie / Beinahe-Ohnmacht / near-fainting; `nuza` 46529 states the young cow of 7777 while it
--     answers cieliczka / Kalb / heifer calf and is itself a call to a calf; `ògrôżkòwi` 46944 states a bare
--     derivation note while it answers febryczny, gorączkowy / fiebrig / гарячковий.
--   * eight rows are inverted: the shared text describes the NEWER sense, so it is the older one whose text is the
--     copy — wëkłôd 6671 (its answers are objaśnienie / Erklärung / explanation, while the text describes the
--     lecture sense 32894), ùbëtk 27134 (rozchód / Ausgabe vs the loss sense 46746, pl:strata), tresc 10969
--     (osnowa / Kette / warp vs the content sense 46584), szwak 11420 (osłabiony vs the weak sense 46596,
--     pl:słaby), pisôrz 12005 (autor vs the copyist sense 46607 — „dac pisôrzowi do przepisaniô“), plëgawie
--     12129 (nieczysto, fałszywie o grze vs the disgusting sense 46611), szadi 12376 (najeżony, kłujący vs the
--     tousled-hair sense 46616), szacher-macher 12379 (intryga / Intrige vs the chicanery sense 46617,
--     pl:krętactwo); seven of them say so in the sheet's finding_for_the_owner.
--
-- Measured against production 1.0.67 before writing, and re-measured by the guards below:
--   * the class is 587 groups / 610 pairs. Each of these 22 senses shares its definition text with the sibling
--     named in the pair sheet. Three of the groups hold a third sense stating the same text — in article 3214 `mgłosc` 41886 stands in a group of 3 senses stating the same text; in article 5666 `naprzécz` 46497 stands in a group of 3 senses stating the same text; in article 10506 `pizdrowato` 47016 stands in a group of 3 senses stating the same text — so
--     those groups keep their remaining pair and wait for a later batch. One row names a sense claimed by two
--     articles: `ùj + ùja` 46982 is claimed by the articles 8303, 36852 and one re-wording clears the group in both. After the repair the class is 567 groups / 584 pairs — 20 groups and
--     26 pairs leave it, measured on a scratch copy before this file was written.
--   * no draft states a definition text that exists anywhere in the corpus today, and none would put two senses of
--     one article in the same words.
--   * nothing else moves: no answer row, sentence, sense, meaning, entry or word form is touched, and every text
--     row except the 22 definition rows is hashed unchanged.
--
-- The pairs of this class that cannot be worded at all are recorded in
-- dictionary/db/audit/same-definition-not-draftable.csv; the held rows above join that queue for a later batch.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v68_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v68_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (41886, $d68$Brak wystarczających sił związanych ze zdrowiem.$d68$, $d68$Stan bliski omdleniu; osłabienie z uczuciem, że zaraz się zemdleje.$d68$, 3667),
    (46497, $d68$Niezgodnie z czymś lub z czyjąś wolą.$d68$, $d68$Po przeciwnej stronie czegoś; naprzeciw, na wprost.$d68$, 6337),
    (46508, $d68$O człowieku co się nie zastanawia.$d68$, $d68$O kimś lekkomyślnym, niezdolnym do powagi; trzpiotowatym.$d68$, 6621),
    (6671, $d68$Dłuższa, zaplanowana wypowiedź służąca przekazaniu słuchaczom wiedzy na jakiś temat.$d68$, $d68$Objaśnienie, wyjaśnienie czegoś; komentarz objaśniający tekst.$d68$, 32894),
    (46529, $d68$Młoda krowa. Zawołanie na cielaka.$d68$, $d68$Cielę, młode, niedorosłe bydło; zawołanie na cielę.$d68$, 7777),
    (27134, $d68$Zmniejszenie korzyści ekonomicznych, o określone wartości, w formie zmniejszenia wartości aktywów lub zwiększenia zobowiązań; ujemny wynik finansowy.$d68$, $d68$Rozchód; suma wydanych pieniędzy, poniesiony koszt.$d68$, 46746),
    (46944, $d68$Przymiotnik od rzeczownika: ògrôżka.$d68$, $d68$Dotyczący gorączki; gorączkowy, febryczny.$d68$, 9257),
    (46982, $d68$Dawniej jako wyraz szacunku w zwrocie do każdego starszego mężczyzny.$d68$, $d68$Wuj, stryj; tradycyjnie brat matki.$d68$, 22218),
    (46952, $d68$Akt prawny, w którym spadkodawca rozporządza majątkiem na wypadek swej śmierci; dzieło zawierające przesłanie artysty dla potomnych.$d68$, $d68$Zapis, wpis w dokumencie lub rejestrze; punkt, klauzula.$d68$, 10641),
    (10969, $d68$To, co stanowi istotę, sens czegoś.$d68$, $d68$Osnowa tkaniny; podstawa, baza czegoś.$d68$, 46584),
    (11420, $d68$Mający niewielką siłę fizyczną, też wyglądający nędznie, przez co wydaje się słabowity, mdły, cherlawy.$d68$, $d68$Osłabiony, wyczerpany, po utracie sił.$d68$, 46596),
    (46599, $d68$Płaska metalowa listwa używana głównie do zamykania drzwi; belka wiążąca poszycia burt.$d68$, $d68$Długa, cienka tyka, żerdź; tyczka do podpierania roślin.$d68$, 11616),
    (46601, $d68$Sposób zachowania lub działania wywołujący dezaprobatę obserwatorów$d68$, $d68$Zbiegowisko, tłum gapiów; zebranie się ludzi wokół czegoś.$d68$, 11649),
    (46602, $d68$Mężczyzna pilnujący kogoś lub czegoś; urzędnik dokonujący inspekcji.$d68$, $d68$Zarządca majątku lub folwarku; ekonom.$d68$, 11658),
    (12005, $d68$Kopista, dokumentalista.$d68$, $d68$Autor utworów literackich; pisarz.$d68$, 46607),
    (47016, $d68$Przysłówek od pizdrowati / pistrowati.$d68$, $d68$W sposób ciasny, gdy brak miejsca; niewygodnie, ściśnięto.$d68$, 12019),
    (12129, $d68$W sposób wywołujący obrzydzenie swoim zachowaniem, wyglądem.$d68$, $d68$W sposób nieczysty lub nieuczciwy; o grze fałszywie, nieczysto.$d68$, 46611),
    (46962, $d68$Coś budzącego odrazę, jest nieczyste.$d68$, $d68$Ohydność, plugawość; coś wzbudzającego wstręt, moralnie naganne.$d68$, 12131),
    (12376, $d68$Mający potargane włosy.$d68$, $d68$Najeżony, kłujący; też pełen trudności.$d68$, 46616),
    (12379, $d68$Podstępne zachowanie pozwalające w sposób nieuczciwy osiągnąć jakieś korzyści; szacher-macher.$d68$, $d68$Intryga, machinacja; ukryte działanie dla własnych korzyści.$d68$, 46617),
    (46618, $d68$Przybliżone określenie wartości, wielkości lub ilości czegoś przy posiadaniu niepełnych danych, występowaniu zakłóceń lub stosowaniu uproszczonego modelu oceny.$d68$, $d68$Szacunek, poważanie; uznanie dla kogoś.$d68$, 12381),
    (46747, $d68$O człowieku: umiejący odpowiednio się zachować  w każdej sytuacji; świadczący o obyciu.$d68$, $d68$Dotyczący świata; światowy, ogólnoświatowy (druga wojna światowa).$d68$, 27379);

create temp table v68_here as
select count(distinct d.sense_id) as listed_here from v68_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

-- the class, counted the way it was measured: groups of >=2 senses of one article stating one definition text
create function v68_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v68_senses;
    if c <> 22 then raise exception 'v68: % senses listed, expected 22', c; end if;

    if (select listed_here from v68_here) = 0 then
        raise notice 'v68: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v68_here) <> 22 then
        raise exception 'v68: only % of the 22 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v68_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v68_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v68: % senses do not state the text the sheet read', c; end if;

    -- and they state it jointly with the sibling the sheet names: that shared text IS the defect,
    -- and exactly the two of them state it under that article
    select count(*) into c from v68_senses d
      where not exists (select 1 from public.localized_text lt
                         where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                           and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v68: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;
    select count(*) into c from v68_senses d
      where (select count(distinct m3.sense_id)
               from public.meaning m
               join public.meaning m3 on m3.entry_id = m.entry_id
               join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                    and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
              where m.sense_id = d.sense_id) < 2;
    if c <> 0 then raise exception 'v68: % of the pairs do not hold the two senses the sheet measured', c; end if;

    -- no draft is a text that already exists somewhere, and none would duplicate a sibling's wording
    select count(*) into c from v68_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v68: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v68_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v68: % drafts would leave two senses of one article worded alike', c; end if;

    -- the class as measured
    select groups, pairs into g, p from v68_class();
    if g <> 587 or p <> 610 then raise exception 'v68: class is % groups / % pairs, expected 587 / 610', g, p; end if;
    raise notice 'v68: 22 senses re-worded from their own answers; class measured at 587 groups / 610 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every text row this file must not change
-- ---------------------------------------------------------------------------
create temp table v68_state as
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
                    and lt.owner_id in (select sense_id from v68_senses)))     as untouched_texts;

-- ---------------------------------------------------------------------------
-- 3. the re-wording — the sense is matched by the exact text it states, never by a row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v68_senses d
 where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
   and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 4. after: the 22 say what their own answers say, the class left exactly as measured, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; h text;
begin
    if (select listed_here from v68_here) = 0 then return; end if;

    -- every listed sense now states its approved text, exactly once
    select count(*) into c from v68_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v68: % senses do not state the approved text', c; end if;

    -- and no listed pair shares a definition text any more
    select count(*) into c from v68_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sibling_id
                       and lt.content = (select new_definition_pl from v68_senses x where x.sense_id = d.sense_id));
    if c <> 0 then raise exception 'v68: % pairs still state one definition text', c; end if;

    -- the class, re-measured: exactly the pairs this file repaired left it, nothing else moved
    select groups, pairs into g, p from v68_class();
    if g <> 567 or p <> 584 then raise exception 'v68: class left at % groups / % pairs, expected 567 / 584', g, p; end if;

    -- no count moves: this file re-words text, it adds and removes nothing
    select count(*) into c from public.localized_text;
    if c <> (select texts from v68_state) then raise exception 'v68: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table='sense' and field='definition';
    if c <> (select definitions from v68_state) then raise exception 'v68: % definition rows, expected one per sense as before', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v68_state) then raise exception 'v68: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v68_state) then raise exception 'v68: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v68_state) then raise exception 'v68: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v68_state) then raise exception 'v68: % senses, expected unchanged — this file splits and merges nothing', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v68_state) then raise exception 'v68: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v68_state) then raise exception 'v68: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v68_state) then raise exception 'v68: % word forms, expected unchanged', c; end if;

    -- every text row outside the 22 is byte-for-byte what it was
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id)) into h
      from public.localized_text lt
     where not (lt.owner_table='sense' and lt.field='definition'
                and lt.owner_id in (select sense_id from v68_senses));
    if h <> (select untouched_texts from v68_state) then
        raise exception 'v68: text rows outside the 22 changed — %', h;
    end if;
    raise notice 'v68: applied and verified: 22 definitions state their approved text, class now % groups / % pairs, every other row unchanged', g, p;
end
$do$;
