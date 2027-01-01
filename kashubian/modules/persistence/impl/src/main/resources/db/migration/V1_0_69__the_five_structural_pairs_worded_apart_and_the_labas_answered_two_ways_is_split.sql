-- The five G4 pairs of the structural round (D46 kept them apart) stop stating one definition — and
-- `labas` 46436, answered two ways, is split (D23). Ruled by the owner 2027-01-01 per pair (D49) from
-- dictionary/db/audit/g4-pairs-wording-drafts.csv, under Q3 of the question batch (D47).
--
-- In each pair the shared text describes the sibling, so the side whose own answers say otherwise is
-- re-worded from those answers (D43's rule, applied per pair this time):
--   * `zbiég` 46892 answers reszta, pozostałość / Rest, Wechselgeld / the rest, change — it states the
--     nadmiar text of 4833, which owns the article's only sentence;
--   * `mech` 30484 answers meszek / Flaum, feines Moos / soft down and owns „Tegò mechù nie òpłacy sã
--     gòlëc.“ — it states the sparse-beard text of 46776;
--   * `sztańda` 46600 answers zamożność / Wohlstand / affluence — it states the condition text of 11617,
--     which owns „Nie béł w sztańdze.“;
--   * `miąszo` 3692 answers o tyle / insofern / by so much and owns „Të wezdrzisz tak miąszo.“ — it
--     states the fat-tissue text of 46449. This is the row whose Q4 cut contradicted the G4 ruling and
--     D47 held: ruled now to keep — the Q4 cut of its four rows (179577/136738/24685/158102) is
--     withdrawn, the headword's own adverbial use is exactly what G4 kept the sense for;
--   * `labas` 46436 is answered two ways over two referents — chudy nastolatek / Halbwüchsiger /
--     stripling AND wyrostek robaczkowy / Blinddarm / appendix — so per D23 it is split, the V1_0_67
--     chain: the mixed rows 198590/198591/198592 are trimmed to the teenager reading (they keep their
--     ids), pl:wyrostek (row 24667) travels by id to the new sense, which states the anatomy reading
--     with its own definition and the fragments the trims removed — de „Blinddarm (Wurmfortsatz,
--     Anatomie)“, en „appendix (anatomy)“, uk „апендикс (анат.)“. The teenager reading is worded apart
--     from 2744, which owns the shared text and all four Sychta sentences; 45961 (near-worded, the
--     class-3 pool) is untouched. 0 example, quote, idiom or proverb rows stand on 46436.
--
-- Measured against production 1.0.68 before writing, and re-measured by the guards below:
--   * the class is 567 groups / 584 pairs; each pair states one byte-identical text under one article;
--     after the repair it is 562 groups / 579 pairs — measured on a scratch copy before this file was
--     written; the new definition is stated nowhere, so nothing joins.
--   * no draft states a definition text that exists anywhere in the corpus today, and none would put two
--     senses of one article in the same words.
--   * counts: senses +1 and meanings +1 (the split), answer rows +3 (three new fragment rows; the three
--     trimmed rows keep their ids, the pl row moves by id), text rows +1 (the new definition; five
--     re-worded in place), every other row unchanged to the byte.

-- ---------------------------------------------------------------------------
-- 0. the ruled material
-- ---------------------------------------------------------------------------
-- columns: sense_id, old_definition_pl, new_definition_pl, sibling_id
create temp table v69_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v69_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (46892, $d69$To, co przewyższa zaplanowaną lub konieczną ilość czegoś.$d69$, $d69$To, co zostaje po czymś, pozostałość; też: reszta pieniędzy oddana przy płaceniu.$d69$, 4833),
    (46436, $d69$Niedojrzały chłopiec, nastolatek lub młody mężczyzna; zwykle z odcieniem lekceważenia lub pogardy, gówniarz.$d69$, $d69$Chłopiec w wieku dojrzewania, chudy, niewykształcony; półroślak.$d69$, 2744),
    (30484, $d69$O słabym zaroście.$d69$, $d69$Meszek, mošok; miękkie, cieniutkie włoski — zdrobnienie od mech.$d69$, 46776),
    (46600, $d69$Sytuacja, w której ktoś lub coś się znajduje.$d69$, $d69$Dobrobyt, zamożność; życie w dostatku, majątek.$d69$, 11617),
    (3692, $d69$Jak nadmiernie nagromadzona tkanka tłuszczowa w organizmie .$d69$, $d69$W takim stopniu, o tyle; aż tak, tak bardzo.$d69$, 46449);

create temp table v69_trim (id bigint primary key, language char(2) not null,
                            old_text text not null, new_text text not null);
insert into v69_trim (id, language, old_text, new_text) values
    (198590, $d69$de$d69$, $d69$Halbwüchsiger; Blinddarm / Wurmfortsatz (Anatomie)$d69$, $d69$Halbwüchsiger$d69$),
    (198591, $d69$en$d69$, $d69$stripling / lanky teenager (colloquial); appendix (anatomy: wyrostek robaczkowy)$d69$, $d69$stripling / lanky teenager (colloquial)$d69$),
    (198592, $d69$uk$d69$, $d69$підліток; апендикс (анат.)$d69$, $d69$підліток$d69$);

create temp table v69_move (id bigint primary key, language char(2) not null, text text not null);
insert into v69_move (id, language, text) values (24667, 'pl', $d69$wyrostek$d69$);

create temp table v69_newdef (content text not null);
insert into v69_newdef (content) values ($d69$Wyrostek robaczkowy, cienki wyrostek jelita; potocznie tak o chudym, niewykształconym nastolatku.$d69$);

create temp table v69_newans (language char(2) not null primary key, text text not null);
insert into v69_newans (language, text) values
    ($d69$de$d69$, $d69$Blinddarm (Wurmfortsatz, Anatomie)$d69$),
    ($d69$en$d69$, $d69$appendix (anatomy)$d69$),
    ($d69$uk$d69$, $d69$апендикс (анат.)$d69$);

create temp table v69_here as
select count(distinct d.sense_id) as listed_here from v69_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create function v69_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: the defects are really there, and the drafts and fragments are really new
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v69_here) = 0 then
        raise notice 'v69: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v69_here) <> 5 then
        raise exception 'v69: only % of the 5 senses are here — the corpus is not the one the owner ruled on',
            (select listed_here from v69_here);
    end if;

    select count(*) into c from v69_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v69: % senses do not state the text the sheet read', c; end if;
    select count(*) into c from v69_senses d
      where not exists (select 1 from public.localized_text lt
                         where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                           and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v69: % sibling senses do not share the text — this is not the pair that was ruled', c; end if;
    select count(*) into c from v69_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v69: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v69_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v69: % drafts would leave two senses of one article worded alike', c; end if;

    -- the split stands on measured ground: exactly the four rows this file splits, by id
    select count(*) into c from public.translation t where t.sense_id = 46436;
    if c <> 4 then raise exception 'v69: % answer rows on sense 46436, expected the 4 measured', c; end if;
    select count(*) into c from v69_trim w join public.translation t on t.id = w.id
      where t.sense_id <> 46436 or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v69: % of the three rows due a trim are not the measured rows', c; end if;
    select count(*) into c from v69_trim w join public.translation t on t.id = w.id
      where exists (select 1 from public.translation k where k.sense_id = 46436 and k.language = t.language
                      and k.text = w.new_text);
    if c <> 0 then raise exception 'v69: a trimmed text is already stated by the same sense'; end if;
    select count(*) into c from v69_move w join public.translation t on t.id = w.id
      where t.sense_id <> 46436 or t.language <> w.language or t.text <> w.text;
    if c <> 0 then raise exception 'v69: the row due a move is not the measured pl:wyrostek (% rows match)', c; end if;
    select count(*) into c from public.translation t where t.sense_id = 46436
      and (t.language, t.text) in (select language, text from v69_newans);
    if c <> 0 then raise exception 'v69: a planned new row already stands on 46436'; end if;
    select count(*) into c from public.example x where x.sense_id = 46436;
    if c <> 0 then raise exception 'v69: % example rows on 46436, expected none', c; end if;
    select count(*) into c from (select 1 from public."quote" x where x.sense_id = 46436
      union all select 1 from public.idiom i where i.sense_id = 46436
      union all select 1 from public.proverb pv where pv.sense_id = 46436) z;
    if c <> 0 then raise exception 'v69: % quotations, idioms or proverbs on 46436, expected none', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
        and lt.content = (select content from v69_newdef);
    if c <> 0 then raise exception 'v69: the planned labas-anatomy definition is already stated somewhere'; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 2384;
    if c <> 3 then raise exception 'v69: article 2384 does not hold the three measured meanings'; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 2384 and m2."position" > 3;
    if c <> 0 then raise exception 'v69: article 2384 holds positions the new claim would step into'; end if;
    select count(*) into c from public.kashubian_entry k where k.id = 2384 and k.word <> $d69$labas$d69$;
    if c <> 0 then raise exception 'v69: entry 2384 is not labas'; end if;

    select groups, pairs into g, p from v69_class();
    if g <> 567 or p <> 584 then raise exception 'v69: class is % groups / % pairs, expected 567 / 584', g, p; end if;
    raise notice 'v69: five pairs verified against live rows; labas split prepared (4 rows by id, 0 sentences); class at 567 groups / 584 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every row this file must not change
-- ---------------------------------------------------------------------------
create temp table v69_state as
select (select count(*) from public.sense)               as senses,
       (select count(*) from public.meaning)             as meanings,
       (select count(*) from public.translation)         as answers,
       (select count(*) from public.localized_text)      as texts,
       (select count(*) from public.example)             as examples,
       (select count(*) from public."quote")             as quotes,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                              || lt.language || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt
         where not (lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                    and lt.owner_id in (select sense_id from v69_senses)))                                as untouched_texts,
       (select md5(string_agg(t.id::text || '/' || t.sense_id::text || '/' || t.language || '/' || t.text,
                              ',' order by t.id))
          from public.translation t
         where t.id not in (select id from v69_trim)
           and t.id not in (select id from v69_move)
           and t.sense_id not in (select sense_id from v69_senses))                                      as untouched_answers,
       (select groups from v69_class())                                                as cls_groups,
       (select pairs from v69_class())                                                 as cls_pairs;

create temp table v69_split as
select nextval('sense_id_sequence') as new_sense, s.origin, s.hyperonym_id
  from public.sense s where s.id = 46436;

-- ---------------------------------------------------------------------------
-- 3. the five re-wordings — matched by the exact text, never by a row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v69_senses d
 where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
   and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 4. the labas split (D23, the V1_0_33/V1_0_67 chain): trims by id, the pl row moves by id,
--    the new sense states its reading with exactly the fragments the trims removed
-- ---------------------------------------------------------------------------
update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v69_trim w where t.id = w.id;

insert into public.sense (id, origin, hyperonym_id)
select p.new_sense, p.origin, p.hyperonym_id from v69_split p;

insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), 2384, p.new_sense, 4 from v69_split p;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'sense', p.new_sense, 'definition', 'pl', d.content
  from v69_split p, v69_newdef d;

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.new_sense, a.language, a.text, public.normalize_text(a.text)
  from v69_split p, v69_newans a;

update public.translation t set sense_id = p.new_sense from v69_split p where t.id in (select id from v69_move);

-- ---------------------------------------------------------------------------
-- 5. after: every claim re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; h text;
begin
    if (select listed_here from v69_here) = 0 then return; end if;

    select count(*) into c from v69_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v69: % senses do not state the approved text', c; end if;
    select count(*) into c from v69_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sibling_id
                       and lt.content = (select new_definition_pl from v69_senses x where x.sense_id = d.sense_id));
    if c <> 0 then raise exception 'v69: % pairs still state one definition text', c; end if;

    -- the split by id: trims byte-exact, the moved row on the new sense, the new sense complete
    select count(*) into c from v69_trim w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text) or t.sense_id <> 46436;
    if c <> 0 then raise exception 'v69: % trimmed rows do not state their measured new text on 46436', c; end if;
    select count(*) into c from v69_move w join public.translation t on t.id = w.id join v69_split p on t.sense_id = p.new_sense;
    if c <> 1 then raise exception 'v69: the moved pl row is not on the new sense by id'; end if;
    select count(*) into c from public.translation t join v69_split p on t.sense_id = p.new_sense;
    if c <> 4 then raise exception 'v69: the new labas sense carries % answer rows, expected 4', c; end if;
    select count(*) into c from public.translation t join v69_split p on t.sense_id = p.new_sense
      where (t.language, t.text) in (select language, text from v69_newans);
    if c <> 3 then raise exception 'v69: the new labas sense is missing its fragment rows (% of 3 present)', c; end if;
    select count(*) into c from public.localized_text lt join v69_split p on lt.owner_id = p.new_sense
      where lt.content = (select content from v69_newdef);
    if c <> 1 then raise exception 'v69: the new labas definition is not the planned text'; end if;
    select count(*) into c from public.meaning m2 join v69_split p on m2.sense_id = p.new_sense
      and m2.entry_id = 2384 and m2."position" = 4;
    if c <> 1 then raise exception 'v69: the new labas meaning row is not the measured one'; end if;
    select count(*) into c from public.translation t where t.sense_id = 46436;
    if c <> 3 then raise exception 'v69: 46436 carries % answer rows after the split, expected 3', c; end if;

    select groups, pairs into g, p from v69_class();
    if g <> (select cls_groups from v69_state) - 5 or p <> (select cls_pairs from v69_state) - 5 then
        raise exception 'v69: class is % groups / % pairs, expected % / %', g, p,
            (select cls_groups from v69_state) - 5, (select cls_pairs from v69_state) - 5;
    end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v69_state) + 1 then raise exception 'v69: % senses, expected the split', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v69_state) + 1 then raise exception 'v69: % meaning rows, expected +1 for the split', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v69_state) + 3 then raise exception 'v69: % answer rows, expected +3 new fragments', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v69_state) + 1 then raise exception 'v69: % text rows, expected +1 new definition', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v69_state) then raise exception 'v69: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v69_state) then raise exception 'v69: % quotation rows, expected unchanged', c; end if;

    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id)) into h
      from public.localized_text lt
     where not (lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id in (select sense_id from v69_senses))
       and not (lt.owner_table='sense' and lt.field='definition' and lt.owner_id in (select new_sense from v69_split));
    if h <> (select untouched_texts from v69_state) then
        raise exception 'v69: text rows outside the six touched changed — %', h;
    end if;
    select md5(string_agg(t.id::text || '/' || t.sense_id::text || '/' || t.language || '/' || t.text,
                          ',' order by t.id)) into h
      from public.translation t
     where t.id not in (select id from v69_trim) and t.id not in (select id from v69_move)
       and t.sense_id not in (select sense_id from v69_senses)
       and t.sense_id not in (select new_sense from v69_split);
    if h <> (select untouched_answers from v69_state) then
        raise exception 'v69: answer rows outside the split changed — %', h;
    end if;

    select count(*) into c from (select entry_id, count(*) n, max("position") mx, min("position") mn,
                                        count(distinct "position") as dn
                                   from public.meaning group by 1) x
      where x.mn <> 1 or x.mx <> x.n or x.dn <> x.n;
    if c <> 0 then raise exception 'v69: % articles are not numbered densely from 1', c; end if;

    raise notice 'v69: applied and verified: 5 pairs worded apart, labas split by id (trims 198590/198591/198592, moved 24667, 3 new fragments), class % groups / % pairs, every other row unchanged', g, p;
end
$do$;
