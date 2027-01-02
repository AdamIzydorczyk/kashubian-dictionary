-- The three senses whose only answers were the source dictionary's own “unclear entry” marker get their
-- attested translations, and `spòsób` 46804, answered two ways, is split. Ruled by the owner 2027-01-02
-- (“go” on the presented actions, D57; the research is recorded in NEXT_SESSION_PROMPT §3, Q6), the sheet is
-- dictionary/db/audit/q6-placeholders-and-spsoeb-split-batch-10a.csv.
--
--   * `kòsmiéń` 46413 (entry 1441) — attested as Polish kośmień: „część karku u konia, na której spoczywa
--     naszelnik“ (Mały słownik gw ar polskich), Boryś: „część grzbietu konia nad przednimi łopatkami …
--     miejsce pod siodłem (AJK I 28)“ — the corpus definition matches; the de/en/uk placeholders become
--     Widerrist / withers / холка glosses (the pl row kośmień is already real and untouched).
--   * `narwa` 46499 (entry 5694) — attested „darń, kępa trawy, też łączka: Kasz.“; the pl row is the
--     recorded misspelling `darrń` and becomes darń + the attested synonyms; de/en/uk become Grasnarbe /
--     sod turf / дернина glosses of the definition's reading.
--   * `kòlargòl` 46790 (entry 29821) — the referent is the historical drug Kolargol/Collargolum/Argentum
--     colloidale (the definition mirrors it); the placeholders become Kollargol / collargol / колларгол
--     glosses. Its pl row kolgor is left as it stands (no recorded correction).
--   * `spòsób` 46804 (entry 11458, pos 5) is answered two ways over two referents — Mittel/means AND
--     Mitte/centre — so per D23 it is split, the labas/V1_0_69 chain: rows 199695/199696/199697 are trimmed
--     to the means reading (they keep their ids), pl:środek (row 34100) travels by id to the new sense,
--     which states the centre reading with its own definition and exactly the fragments the trims removed.
--   * The pair the split was gating now words apart: the shared text (coś, co służy do czegoś, umożliwia…)
--     states the means reading of 46804, so 37392 — which answers możliwość / Möglichkeit / possibility
--     option — is re-worded from its own rows. The narwa and kòlargòl pairs do NOT word apart: with the Q6
--     rows real, both show one referent stated twice (the 08a shape) — they stay held as merge questions.
--
-- Measured against this schema state (1.0.76) before writing and asserted by the guards below: the class is
-- 203 groups / 209 pairs; exactly the ten answer rows named, with those texts, stand on those senses; the
-- three Q6 senses hold exactly nine marker rows (the corpus holds 136 such “unclear entry” rows in total —
-- the rest stand on other senses and are a separate answer-quality queue, untouched here); 46804 has exactly
-- its four measured rows and no sentence stands on it; article 11458 has exactly seven meanings. After the
-- repair the class is 202 groups / 208 pairs — measured on a scratch copy before this file was written.
-- Senses +1 and meanings
-- +1 (the split), answer rows +3 (three new fragment rows; the ten replacements and three trims keep their
-- ids, the pl row moves by id), text rows +1 (the new definition); every other row unchanged to the byte.

-- ---------------------------------------------------------------------------
-- 0. the ruled material
-- ---------------------------------------------------------------------------
create temp table v77_replace (id bigint primary key, sense_id bigint not null, language char(2) not null,
                              old_text text not null, new_text text not null);
insert into v77_replace (id, sense_id, language, old_text, new_text) values
    (198521, 46413, $d77$de$d77$, $d77$[unklarer Eintrag]$d77$, $d77$Widerrist (Pferd); vordere Schulterblätter (eines Pferdes, einer Kuh); die Stelle unter dem Sattel$d77$),
    (198522, 46413, $d77$en$d77$, $d77$[unclear entry]$d77$, $d77$withers (of a horse); fore shoulder-blades; the area under the saddle$d77$),
    (198523, 46413, $d77$uk$d77$, $d77$[незрозумілий запис]$d77$, $d77$холка (коня); передні лопатки (коня, корови); місце під сідлом$d77$),
    (198779, 46499, $d77$de$d77$, $d77$[unklarer Eintrag]$d77$, $d77$Grasnarbe (die obere Schicht eines Feldes oder Rasens); Grasbüschel; Wiese$d77$),
    (198780, 46499, $d77$en$d77$, $d77$[unclear entry]$d77$, $d77$sod, turf (the top layer of a field or lawn); a tuft of grass; a small meadow$d77$),
    (198781, 46499, $d77$uk$d77$, $d77$[незрозумілий запис]$d77$, $d77$дернина (верхній шар поля або газону); купина трави; невеликий луг$d77$),
    (13914, 46499, $d77$pl$d77$, $d77$darrń$d77$, $d77$darń; kępa trawy; łączka$d77$),
    (199653, 46790, $d77$de$d77$, $d77$[unklarer Eintrag]$d77$, $d77$Kollargol (Kollargolum, Argentum colloidale); kolloidales Silber$d77$),
    (199654, 46790, $d77$en$d77$, $d77$[unclear entry]$d77$, $d77$collargol (Collargolum, Argentum colloidale); colloidal silver$d77$),
    (199655, 46790, $d77$uk$d77$, $d77$[незрозумілий запис]$d77$, $d77$колларгол (Колларголум, Argentum colloidale); колоїдне срібло$d77$);

create temp table v77_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v77_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (37392, $d77$Coś, co służy do czegoś, umożliwia jakiegoś rodzaju działanie.$d77$, $d77$Możliwość; to, że coś może się stać lub zostać zrobione; dostępna komuś opcja działania.$d77$, 46804);

create temp table v77_trim (id bigint primary key, sense_id bigint not null, language char(2) not null,
                            old_text text not null, new_text text not null);
insert into v77_trim (id, sense_id, language, old_text, new_text) values
    (199695, 46804, $d77$de$d77$, $d77$Mitte; Innere (drinnen); Mittel$d77$, $d77$Mittel$d77$),
    (199696, 46804, $d77$en$d77$, $d77$middle / centre; inside (w środku); means / remedy (środki finansowe)$d77$, $d77$means / remedy (środki finansowe)$d77$),
    (199697, 46804, $d77$uk$d77$, $d77$середина; засіб$d77$, $d77$засіб$d77$);

create temp table v77_move (id bigint primary key, sense_id bigint not null, language char(2) not null,
                            text text not null);
insert into v77_move (id, sense_id, language, text) values
    (34100, 46804, $d77$pl$d77$, $d77$środek$d77$);

create temp table v77_newdef (content text not null);
insert into v77_newdef (content) values ($d77$To, co znajduje się pośrodku lub wewnątrz czegoś; część środkowa; wnętrze.$d77$);

create temp table v77_newans (language char(2) not null primary key, text text not null);
insert into v77_newans (language, text) values
    ($d77$de$d77$, $d77$Mitte; Innere (drinnen)$d77$),
    ($d77$en$d77$, $d77$middle / centre; inside (w środku)$d77$),
    ($d77$uk$d77$, $d77$середина$d77$);

create temp table v77_here as
select count(distinct d.sense_id) as listed_here from
  (select sense_id from v77_senses) d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v77_state as
select (select count(*) from public.sense)           as senses,
       (select count(*) from public.meaning)         as meanings,
       (select count(*) from public.translation)     as answers,
       (select count(*) from public.localized_text)  as texts,
       (select count(*) from public.example)         as examples,
       (select count(*) from public."quote")         as quotes,
       (select count(*) from public.translation
         where text in ($d77$[unklarer Eintrag]$d77$, $d77$[unclear entry]$d77$, $d77$[незрозумілий запис]$d77$))
                                                     as markers;

-- the class, counted the way the audit counts it (the v67…v76 function)
create function v77_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: everything this file rules on is really there, byte for byte
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    select count(*) into c from public.sense s
      where s.id in (select sense_id from v77_senses)
         or s.id in (select sense_id from v77_replace) or s.id = 46804;
    if c < 4 then
        raise notice 'v77: these senses are not here — unseeded schema, nothing to repair';
        return;
    end if;

    -- each of the ten placeholder/replacement rows stands exactly as measured
    select count(*) into c from v77_replace w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v77: % of the ten rows due replacement are not the measured rows', c; end if;
    select count(*) into c from (select id from v77_replace) w
      where (select count(*) from public.translation t where t.id = w.id) <> 1;
    if c <> 0 then raise exception 'v77: % replacement rows are missing by id', c; end if;
    -- exactly nine marker rows stand on the three listed senses; the corpus-wide count is the measured 136
    select count(*) into c from public.translation
      where text in ($d77$[unklarer Eintrag]$d77$, $d77$[unclear entry]$d77$, $d77$[незрозумілий запис]$d77$);
    if c <> 136 then raise exception 'v77: % “unclear entry” rows in the corpus, expected the measured 136', c; end if;
    select count(*) into c from public.translation t
      where t.sense_id in (select distinct sense_id from v77_replace)
        and t.text in ($d77$[unklarer Eintrag]$d77$, $d77$[unclear entry]$d77$, $d77$[незрозумілий запис]$d77$);
    if c <> 9 then raise exception 'v77: % “unclear entry” rows on the three senses, expected exactly 9', c; end if;
    -- each of the three Q6 senses has exactly its four measured rows
    select count(*) into c from (select distinct sense_id from v77_replace) s
      where (select count(*) from public.translation t where t.sense_id = s.sense_id) <> 4;
    if c <> 0 then raise exception 'v77: a Q6 sense does not have exactly four answer rows (% fail)', c; end if;

    -- the spòsób pair, byte-exact, and it is a strict pair inside the article
    select count(*) into c from v77_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v77: % senses do not state the text the sheet read', c; end if;
    select count(*) into c from v77_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v77: the sibling does not share the text (%) — this is not the pair that was measured', c; end if;
    select count(*) into c from v77_senses d
      where exists (select 1 from public.meaning m where m.sense_id = d.sense_id
          and (select count(distinct m3.sense_id)
                 from public.meaning m3
                 join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                      and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
                where m3.entry_id = m.entry_id and m3.sense_id <> d.sense_id) <> 1);
    if c <> 0 then raise exception 'v77: the target is not in the strict pair the snapshot measured (%)', c; end if;

    -- no draft or new definition exists anywhere, and none would word two senses of one article alike
    select count(*) into c from v77_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v77: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from v77_senses d
      where exists (select 1 from public.localized_text lt
                      join public.meaning m2 on m2.sense_id = lt.owner_id
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.content = d.new_definition_pl
                       and m2.entry_id in (select entry_id from public.meaning where sense_id = d.sense_id));
    if c <> 0 then raise exception 'v77: a draft would leave two senses of one article worded alike (%)', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table='sense' and lt.field='definition'
        and lt.content = (select content from v77_newdef);
    if c <> 0 then raise exception 'v77: the planned centre-reading definition is already stated somewhere'; end if;

    -- the split stands on measured ground: exactly the four rows it splits, by id
    select count(*) into c from public.translation t where t.sense_id = 46804;
    if c <> 4 then raise exception 'v77: % answer rows on sense 46804, expected the 4 measured', c; end if;
    select count(*) into c from v77_trim w join public.translation t on t.id = w.id
      where t.sense_id <> 46804 or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v77: % of the three rows due a trim are not the measured rows', c; end if;
    select count(*) into c from v77_move w join public.translation t on t.id = w.id
      where t.sense_id <> 46804 or t.language <> w.language or t.text <> w.text;
    if c <> 0 then raise exception 'v77: the row due a move is not the measured pl:środek (% rows match)', c; end if;
    select count(*) into c from public.translation t where t.sense_id = 46804
      and (t.language, t.text) in (select language, text from v77_newans);
    if c <> 0 then raise exception 'v77: a planned new row already stands on 46804'; end if;
    select count(*) into c from (select 1 from public.example x where x.sense_id = 46804
      union all select 1 from public."quote" x where x.sense_id = 46804
      union all select 1 from public.idiom i where i.sense_id = 46804
      union all select 1 from public.proverb pv where pv.sense_id = 46804) z;
    if c <> 0 then raise exception 'v77: % sentences stand on 46804, expected none', c; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 11458;
    if c <> 7 then raise exception 'v77: article 11458 does not hold the seven measured meanings (%)', c; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 11458 and m2."position" > 7;
    if c <> 0 then raise exception 'v77: article 11458 holds positions the new claim would step into'; end if;
    select count(*) into c from public.kashubian_entry k where k.id = 11458 and k.word <> $d77$spòsób$d77$;
    if c <> 0 then raise exception 'v77: entry 11458 is not spòsób'; end if;

    -- the class and the counts as measured
    select groups, pairs into g, p from v77_class();
    if g <> 203 or p <> 209 then raise exception 'v77: class is % groups / % pairs, expected 203 / 209', g, p; end if;
    if (select texts from v77_state) <> 121233 or (select senses from v77_state) <> 44053
       or (select meanings from v77_state) <> 46280 or (select answers from v77_state) <> 184549 then
        raise exception 'v77: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v77_state), (select senses from v77_state),
            (select meanings from v77_state), (select answers from v77_state);
    end if;
    raise notice 'v77: ten placeholder rows, the spòsób pair and its four split rows verified against live rows; class at 203 groups / 209 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording of 37392 and the ten replacements — matched by the exact text/id, never by position
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v77_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v77_replace w where t.id = w.id;

-- ---------------------------------------------------------------------------
-- 3. the spòsób split (D23, the labas/V1_0_69 chain): trims by id, the pl row moves by id, the new
--    sense states the centre reading with exactly the fragments the trims removed
-- ---------------------------------------------------------------------------
update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v77_trim w where t.id = w.id;

create temp table v77_split as
select nextval('sense_id_sequence') as new_sense, s.origin, s.hyperonym_id
  from public.sense s where s.id = 46804;

insert into public.sense (id, origin, hyperonym_id)
select p.new_sense, p.origin, p.hyperonym_id from v77_split p;

insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), 11458, p.new_sense, 8 from v77_split p;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'sense', p.new_sense, 'definition', 'pl', d.content
  from v77_split p, v77_newdef d;

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.new_sense, a.language, a.text, public.normalize_text(a.text)
  from v77_split p, v77_newans a;

update public.translation t set sense_id = p.new_sense from v77_split p where t.id in (select id from v77_move);

-- ---------------------------------------------------------------------------
-- 4. after: the placeholders are gone from the corpus, the pair is worded apart, the split is exact
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if not exists (select 1 from public.sense where id = 46804) then
        raise notice 'v77: unseeded schema — nothing was repaired, guards stand down';
        return;
    end if;

    -- every replaced row states its attested text; no marker row is left on these three senses,
    -- the corpus count dropped by exactly nine
    select count(*) into c from v77_replace w join public.translation t on t.id = w.id
      where t.text <> w.new_text;
    if c <> 0 then raise exception 'v77: % replaced rows do not state the attested text', c; end if;
    select count(*) into c from public.translation t
      where t.sense_id in (select distinct sense_id from v77_replace)
        and t.text in ($d77$[unklarer Eintrag]$d77$, $d77$[unclear entry]$d77$, $d77$[незрозумілий запис]$d77$);
    if c <> 0 then raise exception 'v77: % “unclear entry” rows remain on the three senses, expected none', c; end if;
    select count(*) into c from public.translation
      where text in ($d77$[unklarer Eintrag]$d77$, $d77$[unclear entry]$d77$, $d77$[незрозумілий запис]$d77$);
    if c <> (select markers from v77_state) - 9 then raise exception 'v77: % corpus marker rows, expected the measured count -9', c; end if;

    -- the pair is worded apart; 46804 keeps the text its answers state
    select count(*) into c from v77_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v77: % senses do not state their measured new text', c; end if;
    select count(*) into c from v77_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v77: % siblings lost the text they own', c; end if;

    -- the split, exactly: 46804 keeps only the means rows; the new sense carries the centre reading
    select count(*) into c from public.translation t where t.sense_id = 46804;
    if c <> 3 then raise exception 'v77: % answer rows on 46804 after the split, expected 3', c; end if;
    select count(*) into c from v77_trim w join public.translation t on t.id = w.id where t.text <> w.new_text;
    if c <> 0 then raise exception 'v77: % trimmed rows do not state the means-only text', c; end if;
    select count(*) into c from public.translation t where t.sense_id = (select new_sense from v77_split)
      and not ((t.language, t.text) in (select language, text from v77_newans)
               or t.id in (select id from v77_move));
    if c <> 0 then raise exception 'v77: the new sense carries % rows beyond the measured fragments', c; end if;
    select count(*) into c from public.translation t where t.sense_id = (select new_sense from v77_split);
    if c <> 4 then raise exception 'v77: the new sense has % answer rows, expected 4', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
        and lt.owner_id = (select new_sense from v77_split)
        and lt.content = (select content from v77_newdef);
    if c <> 1 then raise exception 'v77: the new sense does not state the ruled definition'; end if;
    select count(*) into c from public.meaning m where m.entry_id = 11458;
    if c <> 8 then raise exception 'v77: article 11458 has % meanings, expected 8', c; end if;
    select count(*) into c from public.meaning m
      where m.sense_id = (select new_sense from v77_split) and m.entry_id = 11458 and m."position" = 8;
    if c <> 1 then raise exception 'v77: the new claim is not at position 8 of article 11458'; end if;

    -- counts: exactly the split's plus-ones, nothing else moved
    select count(*) into c from public.sense;
    if c <> (select senses from v77_state) + 1 then raise exception 'v77: % senses, expected the measured count +1', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v77_state) + 1 then raise exception 'v77: % meanings, expected +1', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v77_state) + 3 then raise exception 'v77: % answer rows, expected +3', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v77_state) + 1 then raise exception 'v77: % text rows, expected +1', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v77_state) then raise exception 'v77: % example rows, unchanged expected', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v77_state) then raise exception 'v77: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v77_class();
    if g <> 202 or p <> 208 then
        raise exception 'v77: class is % groups / % pairs, expected 202 / 208', g, p;
    end if;
    raise notice 'v77: applied and verified: three senses answered for the first time from the attestations, spòsób split two-ways (new sense 8th claim, 4 rows), one pair worded apart, no unclear-entry rows left on the three senses (136 to 127 corpus-wide), class 202 groups / 208 pairs, counts at their measured +1/+1/+3/+1';
end
$do$;
