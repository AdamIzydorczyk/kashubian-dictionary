-- the languages the conflicts-fill left silent on a sense it half-filled
-- (owner ruling 2026-12-31 on the two review sheets tools/mt/sense-split-review-b8.md and
-- tools/mt/sense-split-review-d39.md: „Enrich the 34 with their new-language rows” + „Add the 16
-- silent-language rows”). These senses state a meaning in one language — a byte-identical row or
-- the words inside a packed row the author wrote — while other languages carry nothing of it:
-- the fill completed answers per-language and dropped some. This file adds ONLY those silent-
-- language answers, the author's own wording from the pile: 66 rows on 42
-- senses (en 4, uk 32, de 30). Nothing is reclassified here at
-- apply time: the generator re-checked every row against the live corpus (after V1_0_37) and
-- skipped 64 identical and 11 overlapping proposals; languages that already
-- speak are never touched; packed rows are never rewritten (editor territory, D2). No senses,
-- glosses, links or definitions change.
-- Asserts: the approved count, exactly the expected rows present, none of them duplicating what
-- the sense already states (case/whitespace-insensitive), and the coverage invariant intact.

create temp table p38_sense (sense_id bigint primary key);
insert into p38_sense (sense_id) values
    (490),
    (491),
    (823),
    (824),
    (3861),
    (4619),
    (6844),
    (7674),
    (7789),
    (9575),
    (10687),
    (10817),
    (11037),
    (11038),
    (12022),
    (12168),
    (12169),
    (15071),
    (18484),
    (18939),
    (18941),
    (21533),
    (24319),
    (24693),
    (24889),
    (26690),
    (26960),
    (29592),
    (29785),
    (30709),
    (37126),
    (38888),
    (40572),
    (44003),
    (2996),
    (3150),
    (10875),
    (11675),
    (14870),
    (23639),
    (36130),
    (44203);

create temp table p38_add (sense_id bigint, language char(2), text text);
insert into p38_add (sense_id, language, text) values
    (490, 'uk', 'вирубка (місце)'),
    (490, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (491, 'uk', 'вирубка (місце)'),
    (491, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (823, 'de', 'Juleks / Julkas'),
    (824, 'de', 'Juleks / Julkas'),
    (3861, 'uk', 'вирубка (місце)'),
    (3861, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (4619, 'uk', 'вирубка (місце)'),
    (4619, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (6844, 'uk', 'виймати; діставати'),
    (6844, 'de', 'herausnehmen; herausholen'),
    (7674, 'uk', 'використати; експлуатувати'),
    (7789, 'de', 'Pressemitteilung; Zeitungsbericht'),
    (9575, 'uk', 'схоплювати; формулювати; полонити'),
    (9575, 'de', 'ergreifen; festnehmen; formulieren; einnehmen'),
    (10687, 'uk', 'коржик / пампух, смажений на сковороді'),
    (10817, 'uk', 'коржик / пампух, смажений на сковороді'),
    (11037, 'uk', 'турбувати; трудитися (зворот.)'),
    (11037, 'de', 'bemühen; sich abmühen (reflexiv)'),
    (11038, 'en', 'to toil; to take the trouble; to exert oneself'),
    (11038, 'uk', 'трудитися; докладати зусиль'),
    (12022, 'uk', 'вирубка (місце)'),
    (12022, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (12168, 'uk', 'коржик / пампух, смажений на сковороді'),
    (12169, 'uk', 'коржик / пампух, смажений на сковороді'),
    (15071, 'de', 'Pressemitteilung; Zeitungsbericht'),
    (18484, 'en', 'Augustyn (surname)'),
    (18484, 'de', 'Augustyn (Familienname)'),
    (18939, 'de', 'Pressemitteilung; Zeitungsbericht'),
    (18941, 'de', 'Pressemitteilung; Zeitungsbericht'),
    (21533, 'uk', 'кандидатка / кандидат на шлюб'),
    (21533, 'de', 'Heiratskandidatin / Heiratskandidat'),
    (24319, 'de', 'Pressemitteilung; Zeitungsbericht'),
    (24693, 'uk', 'кандидатка / кандидат на шлюб'),
    (24693, 'de', 'Heiratskandidatin / Heiratskandidat'),
    (24889, 'uk', 'розбещувачка; спокусниця'),
    (24889, 'de', 'Verderberin; Sittenverderberin'),
    (26690, 'uk', 'період; місячні (розм.)'),
    (26960, 'uk', 'зірка (знаменитість); колядник із зіркою'),
    (26960, 'de', 'Star; Promi; Sternsinger'),
    (29592, 'uk', 'звістка (ім.); вести (дієсл.)'),
    (29785, 'de', 'mittlerer; verborgen'),
    (30709, 'uk', 'фригійський'),
    (30709, 'de', 'phrygisch'),
    (37126, 'uk', 'коржик / пампух, смажений на сковороді'),
    (38888, 'uk', 'вирубка (місце)'),
    (38888, 'de', 'Kahlschlag; Rodungsfläche; Ort'),
    (40572, 'uk', 'використати; експлуатувати'),
    (44003, 'uk', 'кудкудакати / хвалитися'),
    (2996, 'uk', 'мати'),
    (2996, 'de', 'Mutter'),
    (3150, 'uk', 'спати'),
    (3150, 'de', 'schlafen'),
    (10875, 'uk', 'тютюновий'),
    (10875, 'de', 'Tabak-'),
    (11675, 'uk', 'лють; сказ (гнів)'),
    (11675, 'de', 'Wut; Raserei; Zorn'),
    (14870, 'en', 'day; daytime'),
    (14870, 'uk', 'день'),
    (23639, 'uk', 'різниця'),
    (23639, 'de', 'Unterschied; Differenz'),
    (36130, 'uk', 'друкування'),
    (36130, 'de', 'Drucken'),
    (44203, 'en', 'oh!; ah! (interjection)'),
    (44203, 'de', 'oh!; ach!');

-- the lists are the owner's review of senses in a corpus. their approved counts are checked always
-- — a file whose list was edited by accident is refused either way — but the lists themselves
-- follow the corpus: where a schema holds none of those senses (CI, a spec's Testcontainers
-- database) the work below is a no-op there
do $do$
begin
    if (select count(*) from p38_sense) <> 42 then
        raise exception 'p38: approved list is % senses, expected 42', (select count(*) from p38_sense);
    end if;
end $do$;
delete from p38_add a where not exists (select 1 from public.sense s where s.id = a.sense_id);
delete from p38_sense p where not exists (select 1 from public.sense s where s.id = p.sense_id);

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), a.sense_id, a.language, a.text, normalize_text(a.text)
from p38_add a;

do $do$
declare c bigint;
begin
  if (select count(*) from p38_sense) = 0 then return; end if;

  select count(*) into c from p38_sense;
  if c <> 42 then raise exception 'p38: approved list is % senses, expected 42', c; end if;

  select count(*) into c from public.translation t
    where exists (select 1 from p38_add a where a.sense_id = t.sense_id and a.language = t.language and a.text = t.text);
  if c <> 66 then raise exception 'p38: % approved rows present, expected 66', c; end if;

  -- an added row never duplicates what the sense states in that language under any other wording
  select count(*) into c from public.translation a
    join public.translation b on b.sense_id = a.sense_id and b.language = a.language and b.id <> a.id
       and normalize_text(b.text) = normalize_text(a.text)
    where exists (select 1 from p38_add p where p.sense_id = a.sense_id and p.language = a.language and p.text = a.text);
  if c <> 0 then raise exception 'p38: % added rows normalize-duplicate an existing row', c; end if;

  select count(*) into c from public.translation t join p38_add a
    on a.sense_id = t.sense_id and a.language = t.language and a.text = t.text
    where not exists (select 1 from p38_sense s where s.sense_id = t.sense_id);
  if c <> 0 then raise exception 'p38: % approved texts landed on unapproved senses', c; end if;

  -- the corpus-wide invariant from V1_0_31, re-asserted after the change
  select count(*) into c from public.sense s where
    not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='en')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='uk')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='de');
  if c <> 0 then raise exception 'p38: % senses do not state all three languages', c; end if;

  raise notice 'p38: % senses enriched, % silent-language answer rows restored (en %, uk %, de %), coverage 100 %% intact',
    42, 66, 4, 32, 30;
end
$do$;
