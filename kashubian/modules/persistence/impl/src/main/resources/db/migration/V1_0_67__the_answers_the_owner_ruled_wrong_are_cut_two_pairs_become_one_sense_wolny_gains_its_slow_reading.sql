-- The structural residue the owner ruled on 2027-01-01 (Q4, Q5, Q9, Q12 of the session's question
-- batch), all of it measured against live 1.0.66 first:
--
--   * Q4 — answer rows that belong to no sense, left on the D46 keepers: eight rows go (D37: cut the
--     gloss, do not invent a meaning). Sense 7199 `nieszëkòwno` loses its four-row disorder block
--     (pl 18798, en 134811, uk 156158, de 177630) and keeps its own clumsily set; sense 7201
--     `nieszëkòwny`/`nieùmiejãtny` loses the nieudały rows (pl 40751, en 134806); sense 3512
--     `meszati` loses pl:maszysty (41178); sense 8704 `wpalëc` loses the bare word form rózeg
--     (15933) — a genitive plural ofważka, not a meaning. The fifth item the question named, sense
--     3692 `miąszo`, is NOT touched here: the same owner ruled its o-tyle rows to be the meaning
--     that sense keeps (G4 of D46); the two claims contradicted and the row was held.
--   * Q9 — two pairs of senses stating one identical definition over one referent become one sense
--     (the V1_0_50/V1_0_58 near-pair mechanic, keeper = earliest id): `abecadło`/`alfabet`
--     18028 → 4 and `pënka` 44904 → 13342. The abecadło pair differs from the D46 class in one
--     measured way: seven example rows stand on 18028 (ids 13589, 13590, 22025, 22026, 28188,
--     28189, 35568 — one of them the empty row 28189 of the class this file's Q7 ruling left as a
--     slot); they travel to the keeper with their ids. The `pënka` pair was left to my call between
--     a register note and a merge: its two answer sets differ only by the synonym-phallus wording
--     over the same referent, which is exactly the shape V1_0_50 merged, so it merges. Sense 40316
--     `tatk`/`papaszk` goes: it states its sibling 10487 word for word and its only answer is
--     pl:papa (row 1127) — a word the corpus holds no entry for and D37 already refused to invent.
--   * Q5 — `wòlny` = powolny is real: sense 31660's own rows answer de:„frei (Freizeit); langsam“,
--     en:„free (…); slow (wolny bieg)“, uk:„вільний; повільний“. The slow reading gets its own
--     sense (D23, the V1_0_33 chain): the fragments are cut from the three rows (they stay, with
--     their ids, stating only the free reading), and the new sense states its reading with pl:powolny,
--     de:langsam, en:slow (wolny bieg), uk:повільний — the exact wordings the trims remove.
--   * Q12 — entry 19148 `strzôłka`, the one non-dense numbering since 1.0.49, gets its single
--     meaning renumbered 2 → 1. After this file every article's positions are dense from 1,
--     with no exception.
--
-- The same-definition class is measured, not computed, before and after: 592 groups / 615 pairs
-- before; five groups go (tatk in two articles, abecadło in two, pënka in one), each leaving no
-- >=2-sense group; the new wòlny definition is stated nowhere else, so nothing joins.

-- ---------------------------------------------------------------------------
-- 0. the ruled material
-- ---------------------------------------------------------------------------
create temp table v67_cut (id bigint primary key, sense_id bigint not null, language char(2) not null,
                           text text not null);
insert into v67_cut (id, sense_id, language, text) values
    ( 18798, 7199, 'pl', $t67$nieuporządkowanie$t67$),
    (134811, 7199, 'en', $t67$disorder; disorganization; messiness$t67$),
    (156158, 7199, 'uk', $t67$невпорядкованість$t67$),
    (177630, 7199, 'de', $t67$Ungeordnetheit; Unordnung$t67$),
    ( 40751, 7201, 'pl', $t67$nieudały$t67$),
    (134806, 7201, 'en', $t67$unsuccessful; failed; botched (dated variant of nieudany)$t67$),
    ( 41178, 3512, 'pl', $t67$maszysty$t67$),
    ( 15933, 8704, 'pl', $t67$rózeg$t67$);

create temp table v67_trim (id bigint primary key, sense_id bigint not null, language char(2) not null,
                            old_text text not null, new_text text not null);
insert into v67_trim (id, sense_id, language, old_text, new_text) values
    (189650, 31660, 'de', $t67$frei (Freizeit); langsam$t67$, $t67$frei (Freizeit)$t67$),
    (146740, 31660, 'en', $t67$free (wolny czas, free time; wolne miejsce); slow (wolny bieg)$t67$, $t67$free (wolny czas, free time; wolne miejsce)$t67$),
    (168176, 31660, 'uk', $t67$вільний; повільний$t67$, $t67$вільний$t67$);

create temp table v67_merge (merged bigint primary key, keeper bigint not null);
insert into v67_merge (merged, keeper) values (18028, 4), (44904, 13342);

create temp table v67_drop (id bigint primary key, sibling bigint not null);
insert into v67_drop (id, sibling) values (40316, 10487);

create temp table v67_newdef (content text not null);
insert into v67_newdef (content) values ($t67$Powolny, nie szybki; o biegu, tempie, ruchu.$t67$);

create temp table v67_newans (language char(2) not null primary key, text text not null);
insert into v67_newans (language, text) values
    ('pl', $t67$powolny$t67$), ('de', $t67$langsam$t67$),
    ('en', $t67$slow (wolny bieg)$t67$), ('uk', $t67$повільний$t67$);

-- the renumbered claim, found by its article and measured position
create temp table v67_renum (entry_id bigint primary key, sense_id bigint not null, from_pos int not null);
insert into v67_renum (entry_id, sense_id, from_pos) values (19148, 22173, 2);

-- the class, counted exactly as the audit counts it
create function v67_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

create temp table p67_here as
select (select count(*) from public.sense s
          join (select 1 as id union select 7199) k on k.id = s.id) as listed_here;

-- ---------------------------------------------------------------------------
-- 1. before: the rulings are still the state of this database
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p67_here) = 0 then return; end if;

    select count(*) into c from public.sense where id = 7199;
    if c <> 1 then raise notice 'v67: the ruled residue is not in this schema (fresh or seeded elsewhere), skipping'; return; end if;

    select count(*) into c from v67_cut w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.text;
    if c <> 0 then raise exception 'v67: % of the eight rows due a cut are not the measured rows', c; end if;
    select count(*) into c from v67_trim w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.text <> w.old_text;
    if c <> 0 then raise exception 'v67: % of the three rows due a fragment cut are not the measured rows', c; end if;
    select count(*) into c from public.translation t join v67_trim w on w.id = t.id
      where exists (select 1 from public.translation k where k.sense_id = w.sense_id and k.language = t.language
                      and k.text = w.new_text);
    if c <> 0 then raise exception 'v67: a trimmed text is already stated by the same sense'; end if;

    -- the two merges: keepers are the earlier ids, the definitions are byte-identical, the
    -- answer sets carry without duplicating the keeper, and 18028 really does carry the seven
    -- example rows this file moves
    select count(*) into c from v67_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v67: % merge rows name a sense that no longer exists', c; end if;
    select count(*) into c from v67_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v67: % rows do not keep the earliest sense id', c; end if;
    select count(*) into c from v67_merge m
      join public.localized_text a on a.owner_table='sense' and a.owner_id=m.merged and a.field='definition' and a.language='pl'
      join public.localized_text b on b.owner_table='sense' and b.owner_id=m.keeper and b.field='definition' and b.language='pl'
     where a.content <> b.content;
    if c <> 0 then raise exception 'v67: % merge pairs no longer state one identical definition', c; end if;
    select count(*) into c from public.translation t where t.sense_id in (select merged from v67_merge);
    if c <> 8 then raise exception 'v67: % answer rows on the merged senses, expected the 8 measured', c; end if;
    select count(*) into c from public.translation t join v67_merge m on m.merged = t.sense_id
      where exists (select 1 from public.translation k where k.sense_id = m.keeper
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v67: % carried answer rows duplicate their keeper, expected none', c; end if;
    select count(*) into c from public.example x where x.sense_id = 18028;
    if c <> 7 then raise exception 'v67: % example rows on sense 18028, expected the 7 measured', c; end if;
    select count(*) into c from public.example x where x.sense_id in (44904, 40316);
    if c <> 0 then raise exception 'v67: example rows stand on 44904 or 40316'; end if;
    select count(*) into c from public."quote" q join (select merged as id from v67_merge union select id from v67_drop) z on q.sense_id = z.id;
    if c <> 0 then raise exception 'v67: % quotations on the ruled senses, expected none', c; end if;
    select count(*) into c from public.idiom i join (select merged as id from v67_merge union select id from v67_drop) z on i.sense_id = z.id;
    if c <> 0 then raise exception 'v67: % idioms on the ruled senses, expected none', c; end if;
    select count(*) into c from public.proverb p2 join (select merged as id from v67_merge union select id from v67_drop) z on p2.sense_id = z.id;
    if c <> 0 then raise exception 'v67: % proverbs on the ruled senses, expected none', c; end if;
    select count(*) into c from public.synonym y join (select merged as id from v67_merge union select id from v67_drop) z on z.id in (y.sense_id, y.synonym_id);
    if c <> 0 then raise exception 'v67: % synonym edges on the ruled senses, expected none', c; end if;
    select count(*) into c from public.antonym a join (select merged as id from v67_merge union select id from v67_drop) z on z.id in (a.sense_id, a.antonym_id);
    if c <> 0 then raise exception 'v67: % antonym rows on the ruled senses, expected none', c; end if;
    select count(*) into c from public.sense s join (select merged as id from v67_merge union select id from v67_drop) z on s.id = z.id
      where s.hyperonym_id is not null;
    if c <> 0 then raise exception 'v67: % ruled senses have a hyperonym', c; end if;
    select count(*) into c from public.sense s where s.hyperonym_id in (select merged from v67_merge union select id from v67_drop);
    if c <> 0 then raise exception 'v67: % ruled senses are the hyperonym of another sense', c; end if;

    -- the claims: 2 + 1 + 2, and every article losing one still claims the keeper
    select count(*) into c from public.meaning m2 where m2.sense_id in (select merged from v67_merge union select id from v67_drop);
    if c <> 5 then raise exception 'v67: % claims on the ruled senses, expected the 5 measured', c; end if;
    select count(*) into c from public.meaning m2 join v67_merge g on g.merged = m2.sense_id
      where not exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 0 then raise exception 'v67: % merged senses whose article does not also claim the keeper', c; end if;

    -- the dropped tatk sense: one row, one definition, byte-identical with its sibling
    select count(*) into c from public.translation t where t.sense_id = 40316;
    if c <> 1 then raise exception 'v67: % answer rows on sense 40316, expected the one measured', c; end if;
    select count(*) into c from public.translation t join v67_drop d on d.id = t.sense_id
      where t.id <> 1127 or t.language <> 'pl' or t.text <> $t67$papa$t67$;
    if c <> 0 then raise exception 'v67: the row on sense 40316 is not the measured pl:papa'; end if;
    select count(*) into c from public.localized_text a, public.localized_text b
      where a.owner_table='sense' and a.owner_id=40316 and a.field='definition' and a.language='pl'
        and b.owner_table='sense' and b.owner_id=10487 and b.field='definition' and b.language='pl'
        and a.content <> b.content;
    if c <> 0 then raise exception 'v67: the tatk pair no longer states one identical definition'; end if;
    select count(*) into c from public.meaning m2 join v67_drop d on d.id = m2.sense_id
      where not exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = d.sibling);
    if c <> 0 then raise exception 'v67: % articles losing sense 40316 do not claim its sibling', c; end if;

    -- the wòlny split stands on measured ground: the sense, its four rows, its article's dense numbering
    select count(*) into c from public.translation t where t.sense_id = 31660;
    if c <> 4 then raise exception 'v67: % answer rows on sense 31660, expected the 4 measured', c; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 7562;
    if c <> 2 then raise exception 'v67: article 7562 does not hold the two measured meanings'; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
        and lt.content = (select content from v67_newdef);
    if c <> 0 then raise exception 'v67: the planned wòlny definition is already stated somewhere'; end if;
    select count(*) into c from public.kashubian_entry k where k.id = 7562 and k.word <> $t67$wòlny$t67$;
    if c <> 0 then raise exception 'v67: entry 7562 is not wòlny'; end if;

    -- the renumbering is still the measured exception
    select count(*) into c from public.meaning m2 join v67_renum r on r.entry_id = m2.entry_id
      where m2.sense_id <> r.sense_id or m2."position" <> r.from_pos;
    if c <> 0 then raise exception 'v67: entry 19148 does not hold the single meaning at the measured position'; end if;
    select count(*) into c from public.meaning m2 where m2.entry_id = 19148;
    if c <> 1 then raise exception 'v67: entry 19148 holds % meanings, expected the single one', c; end if;

    -- no article reaches the range the re-densifying steps aside into
    select count(*) into c from (select entry_id, max("position") as mx from public.meaning
                                  where sense_id in (select merged from v67_merge union select id from v67_drop)
                                  group by 1) x where x.mx >= 1000;
    if c <> 0 then raise exception 'v67: % touched articles hold positions the re-densifying would step into', c; end if;

    select groups, pairs into g, p from v67_class();
    if g <> 592 or p <> 615 then raise exception 'v67: class is % groups / % pairs, expected 592 / 615', g, p; end if;
    raise notice 'v67: rulings verified against live rows: 8 cuts, 3 trims, 2 merges (8 answers, 7 example rows carried by id), 1 dropped sense (1 row), 1 split prepared, 1 renumber, class at 592 groups / 615 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before, and the ids this file is not allowed to lose
-- ---------------------------------------------------------------------------
create temp table v67_state as
select (select count(*) from public.sense)             as senses,
       (select count(*) from public.meaning)           as meanings,
       (select count(*) from public.translation)       as answers,
       (select count(*) from public.localized_text)    as texts,
       (select count(*) from public.example)           as examples,
       (select groups from v67_class())                as cls_groups,
       (select pairs  from v67_class())                as cls_pairs;

create temp table v67_carried_answers as
select t.id, m.keeper from public.translation t join v67_merge m on m.merged = t.sense_id;

create temp table v67_carried_examples as
select x.id, 4::bigint as keeper from public.example x where x.sense_id = 18028;

create temp table v67_articles as
select distinct m2.entry_id as entry_id from public.meaning m2
  where m2.sense_id in (select merged from v67_merge union select id from v67_drop);

-- ---------------------------------------------------------------------------
-- 3. the cuts, the carried rows, the trims
-- ---------------------------------------------------------------------------
delete from public.translation t using v67_cut w where t.id = w.id;

update public.example x set sense_id = r.keeper from v67_carried_examples r where x.id = r.id;

update public.translation t set sense_id = r.keeper from v67_carried_answers r where t.id = r.id;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v67_trim w where t.id = w.id;

-- ---------------------------------------------------------------------------
-- 4. the claims go; positions re-densify as V1_0_33/50/58/66 do; 19148 joins the rule
-- ---------------------------------------------------------------------------
create temp table v67_claim_removed as
select m2.id from public.meaning m2
  where m2.sense_id in (select merged from v67_merge union select id from v67_drop);

delete from public.meaning m using v67_claim_removed gone where m.id = gone.id;

create temp table v67_renumber as
select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
  from public.meaning m join v67_articles a on a.entry_id = m.entry_id;

update public.meaning m set "position" = r.np + 1000 from v67_renumber r where m.id = r.id;
update public.meaning m set "position" = m."position" - 1000 from v67_renumber r where m.id = r.id;

update public.meaning m set "position" = 1
  from v67_renum r where m.entry_id = r.entry_id and m.sense_id = r.sense_id and m."position" = r.from_pos;

-- ---------------------------------------------------------------------------
-- 5. the merged and dropped senses go, last; their definitions leave with them (V1_0_18)
-- ---------------------------------------------------------------------------
delete from public.sense s using v67_merge m where s.id = m.merged;
delete from public.sense s using v67_drop d where s.id = d.id;

-- ---------------------------------------------------------------------------
-- 6. the wòlny split: its own sense, claim, definition, answers — the V1_0_33 chain
-- ---------------------------------------------------------------------------
create temp table v67_split as
select nextval('sense_id_sequence') as new_sense, s.origin, s.hyperonym_id
  from public.sense s where s.id = 31660;

insert into public.sense (id, origin, hyperonym_id)
select p.new_sense, p.origin, p.hyperonym_id from v67_split p;

insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), 7562, p.new_sense, 3 from v67_split p;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'sense', p.new_sense, 'definition', 'pl', d.content
  from v67_split p, v67_newdef d;

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.new_sense, a.language, a.text, public.normalize_text(a.text)
  from v67_split p, v67_newans a;

-- ---------------------------------------------------------------------------
-- 7. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint; s bigint;
begin
    if (select listed_here from p67_here) = 0 then return; end if;

    select count(*) into c from public.translation t join v67_cut w using (id);
    if c <> 0 then raise exception 'v67: % of the eight cut rows are still present', c; end if;
    select count(*) into c from public.translation where sense_id = 40316;
    if c <> 0 then raise exception 'v67: % answer rows survive on dropped sense 40316', c; end if;
    select count(*) into c from public.translation t join v67_carried_answers r using (id)
      where t.sense_id <> r.keeper;
    if c <> 0 then raise exception 'v67: % carried answer rows are not on their keeper by id', c; end if;
    select count(*) into c from public.example x join v67_carried_examples r using (id)
      where x.sense_id <> r.keeper;
    if c <> 0 then raise exception 'v67: % carried example rows are not on the keeper by id', c; end if;
    select count(*) into c from v67_trim w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v67: % trimmed rows do not state their measured new text', c; end if;
    select count(*) into c from public.sense where id in (18028, 44904, 40316);
    if c <> 0 then raise exception 'v67: % of the ruled senses are still present', c; end if;
    select count(*) into c from public.localized_text lt where lt.owner_table='sense'
      and lt.owner_id in (18028, 44904, 40316);
    if c <> 0 then raise exception 'v67: % text rows still point at a removed sense', c; end if;

    -- the split, by id
    select count(*) into c from public.sense s join v67_split p on s.id = p.new_sense;
    if c <> 1 then raise exception 'v67: the new wòlny sense is not present by id'; end if;
    select count(*) into c from public.meaning m2 join v67_split p on m2.sense_id = p.new_sense
        and m2.entry_id = 7562 and m2."position" = 3;
    if c <> 1 then raise exception 'v67: the new wòlny meaning row is not the measured one'; end if;
    select count(*) into c from public.translation t join v67_split p on t.sense_id = p.new_sense;
    if c <> 4 then raise exception 'v67: the new wòlny sense carries % answer rows, expected 4', c; end if;
    select count(*) into c from public.localized_text lt join v67_split p on lt.owner_id = p.new_sense
      where lt.content = (select content from v67_newdef);
    if c <> 1 then raise exception 'v67: the new wòlny definition is not the planned text'; end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v67_state) - 3 + 1 then
        raise exception 'v67: % senses, expected the measured % minus 3 plus the split', c, (select senses from v67_state);
    end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v67_state) - 5 + 1 then
        raise exception 'v67: % meaning rows, expected the measured % minus 5 plus 1', c, (select meanings from v67_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v67_state) - 9 + 4 then
        raise exception 'v67: % answer rows, expected the measured % minus 9 plus 4', c, (select answers from v67_state);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v67_state) - 3 + 1 then
        raise exception 'v67: % text rows, expected the measured % minus 3 plus 1', c, (select texts from v67_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v67_state) then
        raise exception 'v67: % example rows, expected the measured count unchanged', c;
    end if;

    -- every article's positions are dense from 1 — everywhere, with no exception now
    select count(*) into c from (select entry_id, count(*) as n, max("position") as mx, min("position") as mn,
                                        count(distinct "position") as dn
                                   from public.meaning group by 1) x
      where x.mn <> 1 or x.mx <> x.n or x.dn <> x.n;
    if c <> 0 then raise exception 'v67: % articles are not numbered densely from 1', c; end if;
    select count(*) into c from public.meaning m2 join v67_renum r on r.entry_id = m2.entry_id
      where m2."position" <> 1;
    if c <> 0 then raise exception 'v67: entry 19148 was not renumbered to 1'; end if;

    select groups, pairs into g, p from v67_class();
    if g <> (select cls_groups from v67_state) - 5 or p <> (select cls_pairs from v67_state) - 5 then
        raise exception 'v67: class is % groups / % pairs, expected % / %',
            g, p, (select cls_groups from v67_state) - 5, (select cls_pairs from v67_state) - 5;
    end if;
    raise notice 'v67: applied and verified: 8 cuts gone, 3 trims byte-exact, 2 merged keepers hold every carried row by id (8 answers, 7 examples), 40316 gone, wòlny split by id, 19148 dense, class % groups / % pairs', g, p;
end
$do$;
