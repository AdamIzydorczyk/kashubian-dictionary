-- Twenty-three senses of the fifth batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07e-same-definition.csv, approved by the owner 2027-01-02 as
-- presented (D52), the fifth batch of the class ruled in D43 (dictionary/db/audit/same-definition-class.csv),
-- selected by the same shape-A rule as batches 7a-7d: zero token overlap between the two answer sets, one
-- pair per article, none already ruled or recorded as not wordable. Two sheet rows are held_serious_doubt
-- and are NOT applied here: 46804 spòsób (its answers state two referents at once — a split question, not a
-- wording one) and 46664 charłãżëc (its rows are genitive form fragments — the òpaszé shape).
--
-- The class: pairs of senses that state a byte-identical definition text under ONE article. For one of the
-- two the shared text is a copy that hides what its own translation rows state; it is re-worded from those
-- rows, the sibling keeps the text it truly means. Nine rows are inverted — the shared text describes the
-- newer sense, so the older one's text is the copy: strzód 12511 (its answers are na środku / in der Mitte
-- / in the middle, while the text says pośród / wśród), blesny 12521 (otumaniony / dazed vs the szalony
-- reading), pòbòczny 12611 (secondary vs the adjacent sense 46626), strzédny 12661 (niewielki / small vs
-- the średni sense 46967), spòro 13115 (sporo / plenty vs the szybko sense 46641), prawie 13315 (at a
-- given moment vs the właśnie sense 46643), rzma 13581 (steep rise vs the skarpa sense 46655), słësznie
-- 13689 (duly vs the słusznie sense 46657), chitri 15101 (cautious vs the przezorny sense 46666); all
-- marked INVERTED in the sheet. 46972 pòdczas is claimed by two articles (11421 pòdczas, 11422
-- pòdczasczi) — one re-wording clears the group under both.
--
-- Measured against this schema state (1.0.71) before writing and asserted by the guards below: the class is
-- 562 groups / 579 pairs; none of the 23 senses shares its text with anything but the one sibling the sheet
-- names; no draft states any definition text that exists anywhere in the corpus today. After the repair the
-- class is 538 groups / 555 pairs — measured on a scratch copy before this file was written: 24 pairs and
-- 24 groups leave (the 23 pairs; the pòdczas pair leaves it under both claiming articles while the group
-- count moves once per sense). No answer row, sentence, sense, meaning, entry or word form is touched, and
-- no text row but these 23 definition rows changes.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v72_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v72_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (12511, $d72$Być otoczonym kimś lub czymś; między kimś lub czymś; wśród kogoś lub czegoś.$d72$, $d72$Znajdować się na środku, w pośrodku czegoś; w środkowej części czegoś.$d72$, 46965),
    (12521, $d72$Taki, który zachowuje się nieobliczalnie i sprawia wrażenie niezrównoważonego.$d72$, $d72$Otumaniony, otępiały, zmroczony; będący w stanie otępienia.$d72$, 46623),
    (46624, $d72$Chorobliwy stan pobudzenia prowadzący do utraty kontaktu z rzeczywistością.$d72$, $d72$Zatumanienie, otępienie; splątanie i oszołomienie, przymglenie świadomości.$d72$, 12522),
    (46966, $d72$Taki, którego organizm lub jego część nie jest zdolny do wykonywania pewnych czynności lub ruchów z powodu wieku bądź choroby.$d72$, $d72$Nieśmiały, bojaźliwy, lękliwy; niezgrabny w kontaktach z innymi.$d72$, 12524),
    (12611, $d72$Znajdujący się z boku czegoś.$d72$, $d72$Drugorzędny, niegłówny; dodatkowy, uboczny (wątek, sprawa, dział).$d72$, 46626),
    (12661, $d72$Znajdujący się pomiędzy najmniejszą a największą wartością jakiejś wielkości; zwykły, przeciętny.$d72$, $d72$Niewielki, nieznaczny; mały, skromny.$d72$, 46967),
    (46969, $d72$Sytuacja, w której ktoś lub coś się znajduje.$d72$, $d72$Zajęcie, działalność; też: cykl zajęć lub lekcji.$d72$, 12760),
    (46972, $d72$W obecnej chwili, w tej chwili, teraz.$d72$, $d72$W tamtych lub w tych czasach; w pewnym okresie, niegdyś.$d72$, 13060),
    (13115, $d72$W dobrym tempie.$d72$, $d72$Dużo, niemało; w ilościach sporych, obfitych.$d72$, 46641),
    (46642, $d72$W miarę możliwości, tak jak tylko się da, jak to tylko możliwe.$d72$, $d72$Jak się mówi, z czyjejś relacji; rzekomo, ponoć.$d72$, 13285),
    (13315, $d72$Przysłówek komunikujący, że dane zdarzenie odbywa się w chwili mówienia, odbywało się bezpośrednio przed nią lub w czasie innego zdarzenia.$d72$, $d72$W danej, określonej chwili; w momencie, o którym mowa.$d72$, 46643),
    (46649, $d72$O kimś niedorosłym.$d72$, $d72$Niedorosły psotnik, nieznośny dzieciak; smarkacz.$d72$, 13470),
    (46652, $d72$Cechujący się za dużą warstwą tłuszczu pod skórą lub zbyt dużą wagą ciała w porównaniu z przyjętymi standardami, co jest uznawane za niezdrowe.$d72$, $d72$Tłusty, natłuszczony; o dużej zawartości tłuszczu (tłusty czwartek, tłusta potrawa).$d72$, 13538),
    (46717, $d72$Bez obuwia; z nagimi stopami.$d72$, $d72$Z nagimi nogami; bez osłony lub okrycia nóg.$d72$, 23473),
    (13581, $d72$Spadzista ściana urwiska, brzegu rzeki, wykopu itp.$d72$, $d72$Strome wzniesienie terena; ostry podbieg, strome wzgórze.$d72$, 46655),
    (13689, $d72$Zgodnie z prawdą, sensem; trafnie.$d72$, $d72$Należycie, jak należy; stosownie, porządnie.$d72$, 46657),
    (46658, $d72$W dużej odległości lub odstępach od siebie.$d72$, $d72$Sporadycznie, od czasu do czasu; pojedynczo, tu i ówdzie.$d72$, 13748),
    (46974, $d72$W sposób świadczący o małej ilości pieniędzy lub innych środków do życia.$d72$, $d72$Skromnie, prosto, bez przesady; też: skąpo, niewiele.$d72$, 13818),
    (46663, $d72$Kłótnia, sprzeczka czy zwada wywołujące oburzenie, zgorszenie [definicja ze słownika Sychty].$d72$, $d72$Głośna kłótnia, bójka, awantura.$d72$, 14784),
    (15101, $d72$Rozważny w postępowaniu, przewidujący następstwa, myślący o przyszłości.$d72$, $d72$Ostrożny, oględny; postępujący z rozwagą i namysłem.$d72$, 46666),
    (46667, $d72$Partykuła komunikująca o minimalnym ograniczeniu zakresu czegoś.$d72$, $d72$Tylko, zaledwie; nie więcej niż.$d72$, 15176),
    (46668, $d72$Pełen energii, szybki i zdecydowany w działaniu; żywy, ruchliwy.$d72$, $d72$Silny, krzepki, mocny; o dużej sile działania.$d72$, 15306),
    (46669, $d72$Prosta konstrukcja zbudowana z nietrwałych materiałów, wykorzystywana jako prowizorycznie schronienie dla ludzi, pomieszczenie dla zwierząt gospodarskich, sprzętów lub do wystawienia towaru na sprzedaż.$d72$, $d72$Chata, chatka; prosty budynek mieszkalny.$d72$, 15445);

create temp table v72_here as
select count(distinct d.sense_id) as listed_here from v72_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v72_state as
select (select count(*) from public.localized_text)   as texts,
       (select count(*) from public.sense)            as senses,
       (select count(*) from public.meaning)          as meanings,
       (select count(*) from public.translation)      as answers,
       (select count(*) from public.example)          as examples,
       (select count(*) from public.quote)            as quotes;

-- the class, counted the way the audit counts it (the v67/v68/v69/v70 function)
create function v72_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v72_senses;
    if c <> 23 then raise exception 'v72: % senses listed, expected 23', c; end if;

    if (select listed_here from v72_here) = 0 then
        raise notice 'v72: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v72_here) <> 23 then
        raise exception 'v72: only % of the 23 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v72_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v72_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v72: % senses do not state the text the sheet read', c; end if;

    -- the sibling named by the sheet shares it, and is the ONLY other sense of that article doing so —
    -- every 07e group is a strict pair, unlike three of 7d's trios
    select count(*) into c from v72_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v72: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;
    select count(*) into c from v72_senses d
      where (select count(distinct m3.sense_id)
               from public.meaning m
               join public.meaning m3 on m3.entry_id = m.entry_id
               join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                    and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
              where m.sense_id = d.sense_id and m3.sense_id <> d.sense_id) <> 1;
    if c <> 0 then raise exception 'v72: % of the pairs are not the strict pairs the sheet measured', c; end if;

    -- no draft is a text that already exists anywhere
    select count(*) into c from v72_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v72: % drafts repeat a definition text that already exists', c; end if;

    -- the class and the counts as measured
    select groups, pairs into g, p from v72_class();
    if g <> 562 or p <> 579 then raise exception 'v72: class is % groups / % pairs, expected 562 / 579', g, p; end if;
    if (select texts from v72_state) <> 121233 or (select senses from v72_state) <> 44053
       or (select meanings from v72_state) <> 46280 or (select answers from v72_state) <> 184549 then
        raise exception 'v72: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v72_state), (select senses from v72_state),
            (select meanings from v72_state), (select answers from v72_state);
    end if;
    raise notice 'v72: 23 pairs measured as ruled; class at 562 groups / 579 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording: each text is replaced only where the ruled old text stands
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v72_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 3. after: every pair is worded apart, the siblings kept their text, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v72_here) = 0 then
        raise notice 'v72: unseeded schema — nothing was re-worded, guards stand down';
        return;
    end if;

    select count(*) into c from v72_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v72: % senses do not state their ruled text', c; end if;
    select count(*) into c from v72_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v72: % senses still state the copied text', c; end if;
    select count(*) into c from v72_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v72: % siblings lost the text they own', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v72_state) then
        raise exception 'v72: % text rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v72_state) then raise exception 'v72: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v72_state) then raise exception 'v72: % meaning rows, unchanged expected', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v72_state) then raise exception 'v72: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v72_state) then raise exception 'v72: % example rows, unchanged expected', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v72_state) then raise exception 'v72: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v72_class();
    if g <> 538 or p <> 555 then
        raise exception 'v72: class is % groups / % pairs, expected 538 / 555', g, p;
    end if;
    raise notice 'v72: applied and verified: 23 senses worded from their own answers, 23 siblings byte-untouched, class 538 groups / 555 pairs, all counts unchanged';
end
$do$;
