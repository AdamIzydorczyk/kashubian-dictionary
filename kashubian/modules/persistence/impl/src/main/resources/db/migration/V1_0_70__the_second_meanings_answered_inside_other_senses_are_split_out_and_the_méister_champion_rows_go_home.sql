-- Q10 of the 2027-01-01 question batch (D47: add meaning rows where grounded), executed as
-- the V1_0_67/V1_0_69 split chain after the grounding pass measured 2027-01-02 against live
-- 1.0.69 confirmed the shapes. Per shape, as measured and ruled:
--
--   * méister 3537 — the champion rows are byte-identical twins of the rows of sense 43048,
--     the champion sense the class-A chain already made at this very article (entry 3100,
--     position 5, with its own definition „Ten, kto okazał się najlepszy … zwycięzca"). The
--     meaning row exists; only the copied bleed is cut: de (193881), en (191844), pl:mistrz
--     (37028). The keeper rows 174086/131292/45890 stay untouched; 3537 keeps its craft rows
--     (Meister; Vorarbeiter / master craftsman; foreman; boss / majster / майстер).
--   * przëbór 12904 — the water-rise reading is stated by three fragment rows; the fragments
--     are cut (rows stay, with their ids, stating only the utensil reading) and the new sense
--     states it with exactly the removed wordings de:Ansteigen (Wasser), en:rise (of water),
--     uk:прибуття (води) and a new pl:przybór row (the word, as the wòlny split did); it is
--     claimed at entry 34904 przëbór only — not at entry 11283 statk, whose claim carried the
--     shared sense; both measured example rows (36266, 36269) illustrate the utensil reading
--     and stay. Definition authored from the fragments.
--   * miesączka 26686 — the general okres/era reading: pl:okres (row 12955) travels by id to
--     the new sense (the labas mechanic) and the fragments Zeitraum / period; era / період are
--     cut to it; 26686 keeps the menstruation rows byte-exact. Claimed at entry 23567.
--   * co 27909 and co 31680 — CLOSED by measurement, no rows touched: their definitions state
--     the readings already word for word (27909 „odpowiadający „gdy", „skoro", „że"", 31680
--     „zastępujący „ile" oraz „to, co""), so every answer row fits its sense; there is no
--     second meaning left to split. sztócëk 38851 and the ten tier-3 pairs stay held.
--
-- The same-definition class is measured, not computed: 562 groups / 579 pairs before; the two
-- new definitions are stated nowhere (guarded below), no definition text changes, so the class
-- stands at 562 / 579 after.

-- ---------------------------------------------------------------------------
-- 0. the ruled material
-- ---------------------------------------------------------------------------
create temp table v70_cut (id bigint primary key, language char(2) not null, text text not null);
insert into v70_cut (id, language, text) values
    (193881, $d70$de$d70$, $d70$Meister; Champion$d70$), (191844, $d70$en$d70$, $d70$master; champion$d70$), (37028, $d70$pl$d70$, $d70$mistrz$d70$);

-- the cut rows' twins: the keeper rows on sense 43048 they byte-duplicate
create temp table v70_twin (id bigint primary key, twin bigint not null);
insert into v70_twin (id, twin) values
    (193881, 174086), (191844, 131292),
    (37028, 45890);

create temp table v70_trim (id bigint primary key, sense_id bigint not null, language char(2) not null,
                            old_text text not null, new_text text not null);
insert into v70_trim (id, sense_id, language, old_text, new_text) values
    (140740, 12904, $d70$en$d70$, $d70$utensil / tool (usually plural: przybory szkolne, school supplies); rise (of water)$d70$, $d70$utensil / tool (usually plural: przybory szkolne, school supplies)$d70$), (162138, 12904, $d70$uk$d70$, $d70$приладдя (мн.); прибуття (води)$d70$, $d70$приладдя (мн.)$d70$), (183605, 12904, $d70$de$d70$, $d70$Utensil; Zubehör (Schulsachen); Ansteigen (Wasser)$d70$, $d70$Utensil; Zubehör (Schulsachen)$d70$), (193044, 26686, $d70$en$d70$, $d70$period; era; menstrual period (colloquial)$d70$, $d70$menstrual period (colloquial)$d70$), (193733, 26686, $d70$uk$d70$, $d70$період; місячні (розм.)$d70$, $d70$місячні (розм.)$d70$),
    (194668, 26686, $d70$de$d70$, $d70$Zeitraum; Periode; Menstruation$d70$, $d70$Periode; Menstruation$d70$);

create temp table v70_move (id bigint primary key, parent bigint not null, language char(2) not null,
                            text text not null);
insert into v70_move (id, parent, language, text) values
    (12955, 26686, $d70$pl$d70$, $d70$okres$d70$);

create temp table v70_claim (parent bigint primary key, entry_id bigint not null, "position" int not null);
insert into v70_claim (parent, entry_id, "position") values
    (12904, 34904, 4), (26686, 23567, 3);

create temp table v70_newdef (parent bigint primary key, content text not null);
insert into v70_newdef (parent, content) values
    (12904, $d70$Podniesienie się poziomu wody w rzece albo jeziorze; przybór wód.$d70$), (26686, $d70$Jakiś okres, przedział czasu; era.$d70$);

-- the new senses' answer rows: exactly the wordings the trims remove, plus the pl row for
-- przëbór (the word itself, as V1_0_67 authored wòlny's pl:powolny); okres travels instead
create temp table v70_newans (parent bigint not null, language char(2) not null, text text not null,
                              primary key (parent, language, text));
insert into v70_newans (parent, language, text) values
    (12904, $d70$de$d70$, $d70$Ansteigen (Wasser)$d70$), (12904, $d70$en$d70$, $d70$rise (of water)$d70$), (12904, $d70$pl$d70$, $d70$przybór$d70$),
    (12904, $d70$uk$d70$, $d70$прибуття (води)$d70$), (26686, $d70$de$d70$, $d70$Zeitraum$d70$), (26686, $d70$en$d70$, $d70$period; era$d70$),
    (26686, $d70$uk$d70$, $d70$період$d70$);

-- the class, counted exactly as the audit counts it (the v67/v69 function)
create function v70_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

create temp table p70_here as
select (select count(*) from public.sense s
          join (select 1 as id union select 3537 union select 12904 union select 26686) k
            on k.id = s.id) as listed_here;

-- ---------------------------------------------------------------------------
-- 1. before: the rulings are still the state of this database
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p70_here) < 3 then
        raise notice 'v70: the ruled shapes are not in this schema (fresh or seeded elsewhere), skipping';
        return;
    end if;

    -- the méister bleed: three rows on 3537, byte-twins of 43048's keeper rows; both senses
    -- stand with their measured row counts, and 43048 is claimed exactly where the split made it
    select count(*) into c from v70_cut w join public.translation t on t.id = w.id
      where t.sense_id <> 3537 or t.language <> w.language or t.text <> w.text;
    if c <> 0 then raise exception 'v70: % of the three champion rows are not the measured rows on 3537', c; end if;
    select count(*) into c from v70_twin w
      join public.translation x on x.id = w.id join public.translation y on y.id = w.twin
      where x.text <> y.text or x.language <> y.language or y.sense_id <> 43048;
    if c <> 0 then raise exception 'v70: % champion rows no longer byte-duplicate their keeper twins', c; end if;
    select count(*) into c from public.translation where sense_id = 3537;
    if c <> 7 then raise exception 'v70: % answer rows on 3537, expected the measured 7', c; end if;
    select count(*) into c from public.translation where sense_id = 43048;
    if c <> 4 then raise exception 'v70: % answer rows on 43048, expected the measured 4', c; end if;
    select count(*) into c from public.meaning m where m.entry_id = 3100 and m.sense_id = 43048 and m."position" = 5;
    if c <> 1 then raise exception 'v70: entry 3100 does not claim the champion sense at position 5'; end if;

    -- the trims and the moved row stand exactly as measured; no trimmed text is already stated
    select count(*) into c from v70_trim w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.text <> w.old_text or t.language <> w.language;
    if c <> 0 then raise exception 'v70: % of the fragment rows are not the measured rows', c; end if;
    select count(*) into c from v70_trim w join public.translation t on t.id = w.id
      where exists (select 1 from public.translation k
                      where k.sense_id = w.sense_id and k.language = t.language and k.text = w.new_text);
    if c <> 0 then raise exception 'v70: a trimmed text is already stated by the same sense'; end if;
    select count(*) into c from v70_move w join public.translation t on t.id = w.id
      where t.sense_id <> w.parent or t.text <> w.text or t.language <> w.language;
    if c <> 0 then raise exception 'v70: the row due to travel is not the measured pl:okres on 26686 (% rows match)', c; end if;

    -- the two parents stand as measured: row counts, claims, articles, dense positions
    select count(*) into c from public.translation where sense_id = 12904;
    if c <> 4 then raise exception 'v70: % answer rows on 12904, expected the measured 4', c; end if;
    select count(*) into c from public.translation where sense_id = 26686;
    if c <> 10 then raise exception 'v70: % answer rows on 26686, expected the measured 10', c; end if;
    select count(*) into c from (select sense_id from public.meaning where sense_id = 12904
                                  group by 1 having count(distinct entry_id) = 2
                                  and bool_or(entry_id in (11283, 34904))) x;
    if c <> 1 then raise exception 'v70: 12904 is not claimed by exactly the entries 11283 and 34904'; end if;
    select count(*) into c from public.meaning where sense_id = 26686;
    if c <> 1 then raise exception 'v70: 26686 is not claimed by exactly one article (claims: %)', c; end if;
    select count(*) into c from public.meaning m join public.kashubian_entry k on k.id = m.entry_id
      join v70_claim r on r.entry_id = m.entry_id
      where k.word <> (case when r.entry_id = 34904 then $d70$przëbór$d70$ else $d70$miesączka$d70$ end);
    if c <> 0 then raise exception 'v70: an article due a new claim is not the measured headword'; end if;
    select count(*) into c from public.kashubian_entry k where k.id = 11283 and k.word <> $d70$statk$d70$;
    if c <> 0 then raise exception 'v70: entry 11283 is not statk'; end if;
    select count(*) into c from (select m.entry_id, count(*) n, max(m."position") mx
                                   from public.meaning m
                                   where m.entry_id in (select entry_id from v70_claim)
                                   group by 1) x
      where x.n <> x.mx or (x.entry_id = 34904 and x.n <> 3) or (x.entry_id = 23567 and x.n <> 2);
    if c <> 0 then raise exception 'v70: % articles due a new claim are not densely numbered as measured', c; end if;

    -- the authored definitions are stated nowhere, and no kept answer states them as a gloss
    select count(*) into c from public.localized_text lt join v70_newdef d on lt.content = d.content
      where lt.owner_table='sense' and lt.field='definition';
    if c <> 0 then raise exception 'v70: % planned definitions are already stated', c; end if;

    select groups, pairs into g, p from v70_class();
    if g <> 562 or p <> 579 then raise exception 'v70: class is % groups / % pairs, expected 562 / 579', g, p; end if;
    raise notice 'v70: rulings verified against live rows: 3 champion twins cut from 3537, trims of 12904/26686 byte-exact, okres on 26686, claims and articles dense, class at 562 groups / 579 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before
-- ---------------------------------------------------------------------------
create temp table v70_state as
select (select count(*) from public.sense)             as senses,
       (select count(*) from public.meaning)           as meanings,
       (select count(*) from public.translation)       as answers,
       (select count(*) from public.localized_text)    as texts,
       (select count(*) from public.example)           as examples,
       (select count(*) from public.quote)             as quotes,
       (select groups from v70_class())                as cls_groups,
       (select pairs  from v70_class())                as cls_pairs;

-- ---------------------------------------------------------------------------
-- 3. the cut, the trims, the moved row
-- ---------------------------------------------------------------------------
delete from public.translation t using v70_cut w where t.id = w.id;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v70_trim w where t.id = w.id;

-- ---------------------------------------------------------------------------
-- 4. the new senses: split from their parents, claimed, defined, answered — the v67/v69 chain
-- ---------------------------------------------------------------------------
create temp table v70_split as
select r.parent, nextval('sense_id_sequence') as new_sense, s.origin, s.hyperonym_id,
       r.entry_id, r."position"
  from v70_claim r join public.sense s on s.id = r.parent;

insert into public.sense (id, origin, hyperonym_id)
select p.new_sense, p.origin, p.hyperonym_id from v70_split p;

insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), p.entry_id, p.new_sense, p."position" from v70_split p;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'sense', p.new_sense, 'definition', 'pl', d.content
  from v70_split p join v70_newdef d on d.parent = p.parent;

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.new_sense, a.language, a.text, public.normalize_text(a.text)
  from v70_split p join v70_newans a on a.parent = p.parent;

update public.translation t set sense_id = p.new_sense
  from v70_split p where t.id in (select id from v70_move where parent = p.parent);

-- ---------------------------------------------------------------------------
-- 5. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p70_here) < 3 then return; end if;

    select count(*) into c from public.translation t join v70_cut w using (id);
    if c <> 0 then raise exception 'v70: % of the champion rows are still present', c; end if;
    select count(*) into c from public.translation t join v70_twin w using (id)
      where t.sense_id <> 43048;
    if c <> 0 then raise exception 'v70: % keeper twins moved off 43048', c; end if;
    select count(*) into c from public.translation where sense_id = 43048;
    if c <> 4 then raise exception 'v70: 43048 keeps % answer rows, expected 4', c; end if;
    select count(*) into c from public.translation where sense_id = 3537;
    if c <> 4 then raise exception 'v70: 3537 keeps % answer rows, expected 4', c; end if;

    select count(*) into c from v70_trim w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v70: % trimmed rows do not state their measured new text', c; end if;
    select count(*) into c from v70_move w join public.translation t on t.id = w.id
      join v70_split p on p.parent = w.parent where t.sense_id = p.new_sense and t.text = w.text;
    if c <> 1 then raise exception 'v70: the okres row did not travel by id to the new sense (% matches)', c; end if;

    select count(*) into c from public.sense s join v70_split p on s.id = p.new_sense;
    if c <> 2 then raise exception 'v70: % of the new senses are present by id, expected 2', c; end if;
    select count(*) into c from public.meaning m join v70_split p on m.sense_id = p.new_sense
      where m.entry_id = p.entry_id and m."position" = p."position";
    if c <> 2 then raise exception 'v70: % new meaning rows are at their measured articles and positions', c; end if;
    select count(*) into c from public.translation t join v70_split p on t.sense_id = p.new_sense
      join v70_newans a on a.parent = p.parent and a.language = t.language and a.text = t.text;
    if c <> 7 then raise exception 'v70: the new senses state % of the planned answer rows by byte, expected 7', c; end if;
    select count(*) into c from public.translation t join v70_split p on t.sense_id = p.new_sense;
    if c <> 8 then raise exception 'v70: the new senses carry % answer rows in total, expected 8', c; end if;
    select count(*) into c from public.localized_text lt join v70_split p on lt.owner_id = p.new_sense
      join v70_newdef d on d.parent = p.parent where lt.content = d.content
      and lt.owner_table='sense' and lt.field='definition' and lt.language='pl';
    if c <> 2 then raise exception 'v70: % new definitions are the authored texts, expected 2', c; end if;

    select count(*) into c from (select m.entry_id, count(*) n, max(m."position") mx, min(m."position") mn
                                   from public.meaning m
                                   where m.entry_id in (select entry_id from v70_claim)
                                   group by 1) x
      where x.mn <> 1 or x.mx <> x.n;
    if c <> 0 then raise exception 'v70: % touched articles are not numbered densely from 1', c; end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v70_state) + 2 then
        raise exception 'v70: % senses, expected the measured % plus 2', c, (select senses from v70_state); end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v70_state) + 2 then
        raise exception 'v70: % meaning rows, expected the measured % plus 2', c, (select meanings from v70_state); end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v70_state) - 3 + 7 then
        raise exception 'v70: % answer rows, expected the measured % minus 3 plus 7', c, (select answers from v70_state); end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v70_state) + 2 then
        raise exception 'v70: % text rows, expected the measured % plus 2', c, (select texts from v70_state); end if;
    select count(*) into c from public.example;
    if c <> (select examples from v70_state) then
        raise exception 'v70: % example rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v70_state) then
        raise exception 'v70: % quote rows, expected the measured count unchanged', c; end if;

    select groups, pairs into g, p from v70_class();
    if g <> (select cls_groups from v70_state) or p <> (select cls_pairs from v70_state) then
        raise exception 'v70: class is % groups / % pairs, expected % / % unchanged',
            g, p, (select cls_groups from v70_state), (select cls_pairs from v70_state);
    end if;
    raise notice 'v70: applied and verified: 3 champion twins cut (43048 keeps its 4 rows by id), 6 trims byte-exact, okres travelled by id, 2 splits by id (8 answer rows, 2 claims dense, 2 authored definitions), class % groups / % pairs, every other row unchanged', g, p;
end
$do$;
