-- the second meaning a two-way answer already states: the C-review split (owner approval
-- 2026-12-31: the 11 rows of tools/mt/sense-split-review-c11.md, approved as a class). These are
-- senses whose EXISTING answer rows already state two clearly different meanings (e.g. wpùst:
-- wejście „entry/admission" vs wstęp „preface"; òskrobina: obierka „peel" vs łuska „fish scale /
-- cartridge case"). Measured by tools/mt/audit-sense-split-c-class.mjs: every moved row exists on
-- the sense, and carries content words the other half never states (≥40% unseen vs the old half).
-- The other 1 081 class-C rows were measured not-applicable or restating, and the owner ruled them
-- left — nothing of theirs is in this file.
--
-- Mechanics are V1_0_33's with one honest difference: class A INSERTed answers that were never in
-- the DB; here the answers ARE existing rows, so they MOVE. What stays identical: the new sense
-- carries the old sense's origin and the author's definition prose verbatim (shared, not
-- rewritten); the article gains a link right after the original with positions re-densified; a
-- language the proposal does not split is stated identically on both halves (3 copied
-- rows — nothing is invented); examples/quotes/idioms/edges stay on the old sense.
-- Asserts: the approved count, every row moved/shared where expected, every new half complete, and
-- the corpus-wide coverage and position invariants after the change.

create temp table p35_split (old_sense bigint primary key, new_sense bigint);
insert into p35_split (old_sense) values
    (3356),
    (4467),
    (5772),
    (6199),
    (6862),
    (8728),
    (10038),
    (11271),
    (13090),
    (15132),
    (30246);

-- the approved list itself is checked always: a file whose list was edited by accident is refused
-- whether or not this database holds the corpus
do $do$
begin
    if (select count(*) from p35_split) <> 11 then
        raise exception 'p35: approved list is % senses, expected 11', (select count(*) from p35_split);
    end if;
end $do$;

-- the list is the owner's review of rows in a corpus: where a schema holds none of those senses
-- (CI, a spec's Testcontainers database) the list follows the corpus, and the work below — all of
-- it driven through this list — is a no-op there
delete from p35_split where not exists (select 1 from public.sense s where s.id = p35_split.old_sense);

update p35_split set new_sense = nextval('sense_id_sequence');
insert into public.sense (id, origin, hyperonym_id)
select p.new_sense, s.origin, s.hyperonym_id
from p35_split p join public.sense s on s.id = p.old_sense;

-- pl gloss names MOVE to the new sense (they name the second meaning only)
create temp table p35_move_pl (old_sense bigint, text text);
insert into p35_move_pl (old_sense, text) values
    (3356, 'zarzucić'),
    (3356, 'zatrzasnąć'),
    (4467, 'tęgi'),
    (4467, 'wyborny'),
    (5772, 'potrząsać'),
    (5772, 'wstrząsać'),
    (5772, 'wzruszać'),
    (6199, 'wduszać'),
    (6199, 'wpychać'),
    (6199, 'wtłaczać'),
    (6862, 'niegodziwość'),
    (6862, 'nieprawość'),
    (6862, 'nikczemność'),
    (8728, 'wejście'),
    (8728, 'wstęp'),
    (10038, 'łuska'),
    (10038, 'obierka'),
    (11271, 'świetnie'),
    (11271, 'wspaniale'),
    (13090, 'spodem'),
    (13090, 'u spodu'),
    (15132, 'płakać'),
    (15132, 'szlochać'),
    (15132, 'utyskiwać'),
    (30246, 'fiksum'),
    (30246, 'fiksum-dyrdum');

-- en/uk/de answer rows MOVE too — unlike V1_0_33 they already exist on the sense
create temp table p35_move_ans (old_sense bigint, language char(2), text text);
insert into p35_move_ans (old_sense, language, text) values
    (3356, 'en', 'to slam shut (a door); to lock oneself out (zatrzasnąć się, perfective)'),
    (3356, 'uk', 'захряснути; зачинити з грюкотом'),
    (3356, 'de', 'zuschlagen (Tür); ins Schloss fallen (reflexiv)'),
    (4467, 'en', 'exquisite; superb; choice (wyborne wino)'),
    (4467, 'uk', 'добірний; вишуканий; чудовий'),
    (4467, 'de', 'vorzüglich; erlesen; köstlich'),
    (5772, 'uk', 'зворушувати; знизувати (плечима)'),
    (5772, 'de', 'rühren; bewegen (emotional); zucken (Achseln)'),
    (6199, 'uk', 'нагнітати; втискати'),
    (6199, 'de', 'einpressen; hineinpressen; einpumpen'),
    (6862, 'uk', 'ницість; підлість'),
    (6862, 'de', 'Niedertracht; Gemeinheit; Verworfenheit'),
    (8728, 'en', 'entry / admission (wstęp wolny, free admission); introduction / preface (book)'),
    (8728, 'uk', 'вхід; вступ (у книзі)'),
    (8728, 'de', 'Eintritt (Eintritt frei); Einleitung / Vorwort (Buch)'),
    (10038, 'en', 'peel; peeling; skin (of fruit/vegetable)'),
    (10038, 'uk', 'лушпиння; шкірка'),
    (10038, 'de', 'Schale (Obst/Gemüse)'),
    (11271, 'en', 'wonderfully; magnificently; brilliantly'),
    (11271, 'uk', 'чудово; пречудово'),
    (11271, 'de', 'wunderbar; großartig; herrlich'),
    (13090, 'en', 'underneath; along the bottom (adv.)'),
    (13090, 'uk', 'знизу; внизу'),
    (13090, 'de', 'unten; untenherum'),
    (15132, 'en', 'to grumble; to complain; to moan (utyskiwać na)'),
    (15132, 'uk', 'нарікати; ремствувати'),
    (15132, 'de', 'jammern; klagen; nörgeln'),
    (30246, 'en', 'craze; obsession; screw loose (colloquial)'),
    (30246, 'uk', 'пунктик; манія; дивацтво (розм.)'),
    (30246, 'de', 'Fimmel; Macke; fixe Idee');

-- languages the proposal never splits: both halves state exactly what the sense states today
create temp table p35_shared (old_sense bigint, language char(2), text text);
insert into p35_shared (old_sense, language, text) values
    (5772, 'en', 'to move / touch emotionally; to shrug (wzruszać ramionami, imperfective)'),
    (6199, 'en', 'to pump in; to cram in; to force into (imperfective)'),
    (6862, 'en', 'wickedness; baseness; vileness');

-- the author's definition prose is shared with the new half, verbatim
insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'sense', p.new_sense, 'definition', 'pl', lt.content
from p35_split p
     join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = p.old_sense
        and lt.field = 'definition' and lt.language = 'pl';

-- the article keeps its link to the old sense and gains the new sibling, placed right after the
-- original; three collision-free steps because (entry_id, position) is a non-deferrable unique
-- index on a smallint (V1_0_33's exact mechanism)
insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), m.entry_id, p.new_sense, m."position" + 1000
from p35_split p join public.meaning m on m.sense_id = p.old_sense;

create temp table p35_rank (id bigint primary key, np int);
insert into p35_rank (id, np)
select m.id, row_number() over (partition by m.entry_id
    order by (case when m."position" >= 1000 then m."position" - 1000 else m."position" end),
             m."position" >= 1000, m.id)
from public.meaning m
where m.entry_id in (select distinct entry_id from public.meaning
    where sense_id in (select old_sense from p35_split) or sense_id in (select new_sense from p35_split));

update public.meaning m set "position" = -r.np from p35_rank r where m.id = r.id;
update public.meaning m set "position" = -m."position" from p35_rank r where m.id = r.id;

update public.translation t set sense_id = p.new_sense
from p35_split p
where t.sense_id = p.old_sense and exists (select 1 from p35_move_pl mv
    where mv.old_sense = p.old_sense and mv.text = t.text);

update public.translation t set sense_id = p.new_sense
from p35_split p
where t.sense_id = p.old_sense and exists (select 1 from p35_move_ans mv
    where mv.old_sense = p.old_sense and mv.language = t.language and mv.text = t.text);

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.new_sense, s.language, s.text, normalize_text(s.text)
from p35_shared s join p35_split p on p.old_sense = s.old_sense;

do $do$
declare c bigint;
begin
  -- the counts below are the counts of the work this file does to that corpus; where the list
  -- found no row here, it did no work and they are not askable
  if (select count(*) from p35_split) = 0 then return; end if;

  select count(*) into c from p35_split;
  if c <> 11 then raise exception 'p35: approved list is % senses, expected 11', c; end if;

  select count(*) into c from public.translation t join p35_split p on t.sense_id = p.new_sense
    where exists (select 1 from p35_move_pl m where m.old_sense = p.old_sense and m.text = t.text);
  if c <> 26 then raise exception 'p35: % pl rows moved, expected 26', c; end if;

  select count(*) into c from public.translation t join p35_split p on t.sense_id = p.new_sense
    where exists (select 1 from p35_move_ans m where m.old_sense = p.old_sense and m.language = t.language and m.text = t.text);
  if c <> 30 then raise exception 'p35: % answer rows moved, expected 30', c; end if;

  -- nothing moved stayed: the old halves state no moved text anymore
  select count(*) into c from public.translation t join p35_split p on t.sense_id = p.old_sense
    where exists (select 1 from p35_move_pl m where m.old_sense = p.old_sense and m.text = t.text)
       or exists (select 1 from p35_move_ans m where m.old_sense = p.old_sense and m.language = t.language and m.text = t.text);
  if c <> 0 then raise exception 'p35: % moved rows are still on the old half', c; end if;

  select count(*) into c from public.translation t join p35_split p on t.sense_id = p.new_sense
    where exists (select 1 from p35_shared s where s.old_sense = p.old_sense and s.language = t.language and s.text = t.text);
  if c <> 3 then raise exception 'p35: % shared copies on new halves, expected 3', c; end if;

  if exists (select 1 from p35_split p where not exists (select 1 from public.localized_text lt
      where lt.owner_table='sense' and lt.owner_id=p.new_sense and lt.field='definition' and lt.language='pl')) then
    raise exception 'p35: a new half has no definition'; end if;
  if exists (select 1 from p35_split p where not exists (select 1 from public.meaning m where m.sense_id=p.new_sense)) then
    raise exception 'p35: a new half has no article link'; end if;
  if exists (select 1 from p35_split p where (select count(distinct t.language) from public.translation t
      where t.sense_id = p.new_sense and t.language in ('en','uk','de')) <> 3) then
    raise exception 'p35: a new half does not state en, uk and de'; end if;
  -- neither half is left without gloss names
  if exists (select 1 from p35_split p where (select count(*) from public.translation t
      where t.sense_id = p.old_sense and t.language = 'pl') = 0
      or (select count(*) from public.translation t
      where t.sense_id = p.new_sense and t.language = 'pl') = 0) then
    raise exception 'p35: a half has no gloss name'; end if;

  -- positions dense and unique per article
  if exists (select 1 from (select entry_id, count(*) n, max("position") mx, min("position") mn,
      count(distinct "position") dp from public.meaning group by entry_id
      having max("position")<>count(*) or count(distinct "position")<>count(*) or min("position")<>1) x) then
    raise exception 'p35: article positions are not dense'; end if;

  -- the corpus-wide invariant from V1_0_31, re-asserted after the split
  select count(*) into c from public.sense s where
    not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='en')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='uk')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='de');
  if c <> 0 then raise exception 'p35: % senses do not state all three languages', c; end if;

  raise notice 'p35: % senses split, % gloss rows moved, % answer rows moved, % shared-language copies, coverage 100 %% intact',
    11, 26, 30, 3;
end
$do$;
