-- Twenty-five more senses stop stating a definition that belongs to their own sibling. Sheet:
-- dictionary/db/audit/rewording-batch-07b-same-definition.csv, approved by the owner 2026-12-31 as drafted (D44),
-- the second batch of the class ruled in D43 (dictionary/db/audit/same-definition-class.csv).
--
-- The class: 715 pairs of senses state a byte-identical definition text under ONE article. In most of them the two
-- senses answer with completely different words, so the shared text cannot describe both — for one of the two it is a
-- copy that hides what its own translation rows state. D43 ruled shapes A and B as re-wording work; batch 7a
-- (V1_0_63) took the first 25, this file takes the next 25 under the same selection: zero token overlap between the
-- two answer sets, one pair per article, none already in the re-wording pool, ruled by D36, or placeholder-shaped.
--
--   * `miłoscëwi` 46884 states its sibling's „Pełen dobroci, mający litość“ (4035 = łagodny, gutartig o chorobie)
--     while it answers miłościwy, uprzejmy / höflich, freundlich, zuvorkommend / polite, courteous, kind.
--   * `mimò` 46886 states the preposition of 4045 („trzeba to ominąć“, trotz) while it answers około / ungefähr,
--     etwa / around, about, approximately.
--   * `mùżowati` 46890 states the whiny sense of 4785 (mazgajowaty, weinerlich) while it answers rozlazły,
--     ślamazarny / schwerfällig, träge / sluggish, dawdling.
--
-- Four rows are inverted: the shared text describes the NEWER sense, so it is the older sense that is re-worded —
--     3567 (kept text: 46446), 6845 (kept text: 46513), 6864 (kept text: 46909), 7363 (kept text: 46926)
--   `nicht` 6845 answers nic / nichts / nothing while the text describes nicht = nobody (niemand, keiner), and its
--   own sentences agree („Nicht mie terô nie znô“).
--
-- Measured against production 1.0.63 before writing, and re-measured by the guards below:
--   * the class is 666 groups / 689 pairs; each of these 25 senses shares its definition text with exactly the
--     sibling named in the sheet, and after the repair the class is 641 groups / 664 pairs — exactly 25 groups and
--     25 pairs leave it, and no sense of this batch is claimed by two articles (unlike 47013 in V1_0_63).
--   * no draft states a definition text that exists anywhere in the corpus today, and none would put two senses of
--     one article in the same words.
--   * nothing else moves: no answer row, sentence, sense, meaning, entry or word form is touched, and every text row
--     except the 25 definition rows is hashed unchanged.
--
-- Pairs the drafting put aside instead are recorded in dictionary/db/audit/same-definition-not-draftable.csv.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v64_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v64_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (46435, $d64$Levisticum officinale - gatunek byliny z rodziny selerowatych, jedyny gatunek z rodzaju lubczyk (Levisticum), już w starożytności był używany w kuchni, roślina lecznicza: ma działanie moczopędne, wiatropędne i wykrztuśne; w medycynie ludowej stosowany m.in. jako lek pobudzający krwawienie miesiączkowe, a także zwiększający pobudliwość seksualną; też liście i korzeń używane jako przyprawa.$d64$, $d64$Przymiotnik od: ogród; ogrodowy — tak nazywa się to, co służy do ogrodu.$d64$, 2736),
    (46872, $d64$Góra piaszczysta, nieporośnięta, np. wzniesienie w okolicy Gostomia, Sopotu czy Staniszewa.$d64$, $d64$Łyska; ptak wodny, też nazwisko.$d64$, 2916),
    (46445, $d64$Brak wyraźnego smaku.$d64$, $d64$Niesmaczność; taki smak, który nie smakuje, i taki, który obrzydza.$d64$, 3524),
    (46447, $d64$Taki, który nie ma wystarczającego zdrowia, sił.$d64$, $d64$Słaby; nie mocny, nie zdrowy, nie ostry — o tym, co ma mało siły.$d64$, 3668),
    (46884, $d64$Pełen dobroci, mający litość.$d64$, $d64$Uprzejmy i pełen dobroci dla ludzi; grzeczny, usposobienia łaskawego.$d64$, 4035),
    (46885, $d64$W sposób pełen dobroci, łagodności.$d64$, $d64$Uprzejmie, z dobrotliwością; w sposób grzeczny i łaskawy.$d64$, 4036),
    (46454, $d64$Uczucie łaskawości , dobroci.$d64$, $d64$Uprzejmość, grzeczność, chęć usługienia drugiemu.$d64$, 4037),
    (46886, $d64$Przysłówek oznaczający jak się dzieje, że trzeba to ominąć.$d64$, $d64$Około, mniej więcej; o liczbie, ilości albo miejscu nie oznaczonym dokładnie.$d64$, 4045),
    (46837, $d64$W sposób łagodny, wywołujący miłe wrażenie słuchowe.$d64$, $d64$Słodko; tak, że miło to słyszeć albo na to patrzeć.$d64$, 43145),
    (46460, $d64$Cecha właściwa dla terenów namokniętych wodą.$d64$, $d64$Wilgotność; tyle wody w powietrzu albo w gruncie, ile jej w nim jest.$d64$, 4349),
    (46463, $d64$Łatwość wysławiania się, dar wymowy, elokwencja.$d64$, $d64$Wielomówność; gadatliwość, która ma w sobie za wiele słów.$d64$, 4463),
    (46470, $d64$Człowiek powolny, ślamazarnego usposobienia, skłonny do płaczu; beksa; ślamazara.$d64$, $d64$Ślamazara, człowiek powolny w robotzie i niezdecydowany.$d64$, 4781),
    (46890, $d64$Właściwy dla mazgaja, ślamazary, człowieka niezdecydowanego, powolnego.$d64$, $d64$Ślamazarny, powolny w ruchu i w robocie, niezgrabny z ociągania.$d64$, 4785),
    (46472, $d64$Na sposób właściwy mazgajowi, ślamazarze.$d64$, $d64$Ślamazarnie, powoli, z ociąganiem w każdym ruchu.$d64$, 4786),
    (46473, $d64$Powolność. Cecha mazgaja, beksy.$d64$, $d64$Ślamazarność, powolność w braniu się do roboty.$d64$, 4787),
    (46482, $d64$Żarłoczny, nienasycony.$d64$, $d64$Obdarzony dobrym apetytem; taki, komu apetyt dopisuje.$d64$, 5309),
    (6864, $d64$Postępujący nieszlachetnie, nieuczciwie; też: świadczący o czyjejś niegodziwości.$d64$, $d64$Niegodny; nie taki, co jest czegoś wart, niezasługujący.$d64$, 46909),
    (46910, $d64$Nieprzyjazne uczucia względem kogoś.$d64$, $d64$Uprzedzenie do kogoś z góry i nieżyczliwość z tego, co tak myśli.$d64$, 6937),
    (46813, $d64$Wyraz używany lokalnie, na Gochach: (pejoratywnie) pozbawiony zdolności do uczenia się i rozumienia.$d64$, $d64$Tępy, głupi, mało pojmujący — na Gochach o człowieku, co nic nie rozumie.$d64$, 39894),
    (46519, $d64$Związany z brakiem pewności, bezpieczeństwa, wahaniem.$d64$, $d64$Niepewny; taki, co nie jest pewnego skutku, ani pewny, że się uda.$d64$, 7207),
    (46925, $d64$Uczucie silnej niechęci do osoby, której się czegoś zazdrości.$d64$, $d64$Zawiść, nieżyczliwość; zazdrość o to, co ma drugi.$d64$, 7362),
    (7363, $d64$Taki, który nie żywi dobrych intencji do innej osoby, źle życzy.$d64$, $d64$Nieużyty, nieprzystępny, skąpy w względzie — taki, co źle drugiemu czyni.$d64$, 46926),
    (3567, $d64$Uprawy roślinne bardzo słabej jakości.$d64$, $d64$Licha, mizerna trawa; ziele byle jakie, takie co się nie udałe.$d64$, 46446),
    (6845, $d64$Zaimek przeczący, wraz ze słowem nie sygnalizujący nieistnienie osoby o właściwościach określonych w danym zdaniu.$d64$, $d64$Nic; nie żadna rzecz — zaimek przeczący w zaprzeczeniu.$d64$, 46513),
    (46912, $d64$Związany z: nielusnoscą.$d64$, $d64$Zapuszczony, zaniedbany; nieporządny z tego, że nikt o to nie dba.$d64$, 7065);

create temp table v64_here as
select count(distinct d.sense_id) as listed_here from v64_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

-- the class, counted the way it was measured: groups of >=2 senses of one article stating one definition text
create function v64_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v64_senses;
    if c <> 25 then raise exception 'v64: % senses listed, expected 25', c; end if;

    if (select listed_here from v64_here) = 0 then
        raise notice 'v64: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v64_here) <> 25 then
        raise exception 'v64: only % of the 25 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v64_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v64_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v64: % senses do not state the text the sheet read', c; end if;

    -- and they state it jointly with the sibling the sheet names: that shared text IS the defect
    select count(*) into c from v64_senses d
      where not exists (select 1 from public.localized_text lt
                         where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                           and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v64: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;

    -- no draft is a text that already exists somewhere, and none would duplicate a sibling's wording
    select count(*) into c from v64_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v64: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v64_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v64: % drafts would leave two senses of one article worded alike', c; end if;

    -- the class as measured
    select groups, pairs into g, p from v64_class();
    if g <> 666 or p <> 689 then raise exception 'v64: class is % groups / % pairs, expected 666 / 689', g, p; end if;
    raise notice 'v64: 25 senses re-worded from their own answers; class measured at 666 groups / 689 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every text row this file must not change
-- ---------------------------------------------------------------------------
create temp table v64_state as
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
                    and lt.owner_id in (select sense_id from v64_senses)))     as untouched_texts;

-- ---------------------------------------------------------------------------
-- 3. the re-wording — the sense is matched by the exact text it states, never by a row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v64_senses d
 where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
   and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 4. after: the 25 say what their own answers say, the class is 25 pairs smaller, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; h text;
begin
    if (select listed_here from v64_here) = 0 then return; end if;

    -- every listed sense now states its approved text
    select count(*) into c from v64_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v64: % senses do not state the approved text', c; end if;

    -- and no listed pair shares a definition text any more
    select count(*) into c from v64_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sibling_id
                       and lt.content = (select new_definition_pl from v64_senses x where x.sense_id = d.sense_id));
    if c <> 0 then raise exception 'v64: % pairs still state one definition text', c; end if;

    -- the class, re-measured: exactly the 25 pairs repaired, nothing else left the class
    select groups, pairs into g, p from v64_class();
    if g <> 641 or p <> 664 then raise exception 'v64: class left at % groups / % pairs, expected 641 / 664', g, p; end if;

    -- no count moves: this file re-words text, it adds and removes nothing
    select count(*) into c from public.localized_text;
    if c <> (select texts from v64_state) then raise exception 'v64: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table='sense' and field='definition';
    if c <> (select definitions from v64_state) then raise exception 'v64: % definition rows, expected one per sense as before', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v64_state) then raise exception 'v64: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v64_state) then raise exception 'v64: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v64_state) then raise exception 'v64: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v64_state) then raise exception 'v64: % senses, expected unchanged — this file splits and merges nothing', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v64_state) then raise exception 'v64: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v64_state) then raise exception 'v64: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v64_state) then raise exception 'v64: % word-form rows, expected unchanged', c; end if;

    -- every text row except the 25 is byte-for-byte what it was
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id))
      into h from public.localized_text lt
     where not (lt.owner_table='sense' and lt.field='definition'
                and lt.owner_id in (select sense_id from v64_senses));
    if h is distinct from (select untouched_texts from v64_state) then
        raise exception 'v64: some text row outside the 25 changed — this file re-words 25 definitions and nothing else';
    end if;
    raise notice 'v64: 25 senses now state their own meaning; the same-definition class is 25 pairs smaller; every other text row unchanged';
end
$do$;

drop function v64_class();
