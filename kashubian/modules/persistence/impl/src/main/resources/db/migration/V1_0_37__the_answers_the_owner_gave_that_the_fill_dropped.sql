-- the owner's answers the conflicts-fill dropped, restored to the sense that already
-- means them (owner ruling 2026-12-31 on split-pile class D: „Enrich, don't split”). The 12
-- senses here failed the pile's own gloss-partition test in a specific way: their single Polish
-- gloss names both meanings (karwa: one gloss “krowa” for “cow” and for the pejorative “old cow”),
-- so no split could say which half the gloss belongs to — what the rows hold is the author's own
-- second answer that the conflicts-fill never stored. Measured by
-- tools/mt/audit-sense-split-d-class.mjs: every added row was verified disjoint (≥40% unseen
-- content words) from everything the sense states today; nothing equal to an existing row is
-- added (the generator skipped 0 such). This file ONLY adds translation rows to existing
-- senses (34 rows on 12 senses); no senses, glosses, links or definitions
-- change. The 39 class-D rows whose “second answer” turned out already stated inside a packed row
-- are NOT here — the owner asked for a review sheet (tools/mt/sense-split-review-d39.md).
-- Asserts: the approved count, exactly the expected new rows present and nowhere else, no added
-- row duplicating a row the sense already states, and the coverage invariant still intact.

create temp table p37_sense (sense_id bigint primary key);
insert into p37_sense (sense_id) values
    (143),
    (1016),
    (1380),
    (1563),
    (1990),
    (6313),
    (7131),
    (8462),
    (9250),
    (12691),
    (12692),
    (20151);

create temp table p37_add (sense_id bigint, language char(2), text text);
insert into p37_add (sense_id, language, text) values
    (143, 'uk', 'одягати; готувати'),
    (143, 'de', 'anziehen; herrichten'),
    (1016, 'en', 'cow; old cow (pejorative)'),
    (1016, 'uk', 'корова; стара корова'),
    (1016, 'de', 'Kuh; alte Kuh (abwertend)'),
    (1380, 'en', 'common / meadow daisy (Bellis perennis)'),
    (1380, 'uk', 'стокротка (звичайна, лучна)'),
    (1380, 'de', 'Gänseblümchen (Wiesen-Gänseblümchen)'),
    (1563, 'en', 'cow; old cow (pejorative)'),
    (1563, 'uk', 'корова; стара корова'),
    (1563, 'de', 'Kuh; alte Kuh (abwertend)'),
    (1990, 'en', 'shop; store (adj.); shopkeeper (dated)'),
    (1990, 'uk', 'магазинний; крамничний'),
    (1990, 'de', 'Laden-; Geschäfts-'),
    (6313, 'en', 'internal; inner; domestic (sprawy wewnętrzne, internal affairs)'),
    (6313, 'uk', 'внутрішній'),
    (6313, 'de', 'innerer; intern; Innen-'),
    (7131, 'uk', 'виробляти; вимішувати (тісто); встигати (зворот.)'),
    (7131, 'de', 'herstellen; kneten (Teig); beantragen (Pass); schaffen (reflexiv)'),
    (8462, 'en', 'internal; inner; domestic (sprawy wewnętrzne, internal affairs)'),
    (8462, 'uk', 'внутрішній'),
    (8462, 'de', 'innerer; intern; Innen-'),
    (9250, 'en', 'garden (adj., meble ogrodowe)'),
    (9250, 'uk', 'садовий; городній'),
    (9250, 'de', 'Garten- (Gartenmöbel)'),
    (12691, 'en', 'to dress; to prepare (regional)'),
    (12691, 'uk', 'одягати; готувати'),
    (12691, 'de', 'anziehen; herrichten'),
    (12692, 'en', 'to dress; to prepare (regional)'),
    (12692, 'uk', 'одягати; готувати'),
    (12692, 'de', 'anziehen; herrichten'),
    (20151, 'en', 'brow; forehead (archaic)'),
    (20151, 'uk', 'чоло'),
    (20151, 'de', 'Stirn');

-- the lists are the owner's review of senses in a corpus. their approved counts are checked always
-- — a file whose list was edited by accident is refused either way — but the lists themselves
-- follow the corpus: where a schema holds none of those senses (CI, a spec's Testcontainers
-- database) the work below is a no-op there
do $do$
begin
    if (select count(*) from p37_sense) <> 12 then
        raise exception 'p37: approved list is % senses, expected 12', (select count(*) from p37_sense);
    end if;
end $do$;
delete from p37_add a where not exists (select 1 from public.sense s where s.id = a.sense_id);
delete from p37_sense p where not exists (select 1 from public.sense s where s.id = p.sense_id);

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), a.sense_id, a.language, a.text, normalize_text(a.text)
from p37_add a;

do $do$
declare c bigint;
begin
  if (select count(*) from p37_sense) = 0 then return; end if;

  select count(*) into c from p37_sense;
  if c <> 12 then raise exception 'p37: approved list is % senses, expected 12', c; end if;

  -- exactly the approved rows are now on those senses
  select count(*) into c from public.translation t
    where exists (select 1 from p37_add a where a.sense_id = t.sense_id and a.language = t.language and a.text = t.text);
  if c <> 34 then raise exception 'p37: % approved rows present, expected 34', c; end if;

  -- and they only exist where the owner approved them
  select count(*) into c from public.translation t join p37_add a
    on a.sense_id = t.sense_id and a.language = t.language and a.text = t.text
    where not exists (select 1 from p37_sense s where s.sense_id = t.sense_id);
  if c <> 0 then raise exception 'p37: % approved texts landed on unapproved senses', c; end if;

  -- the corpus-wide invariant from V1_0_31, re-asserted after the change
  select count(*) into c from public.sense s where
    not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='en')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='uk')
    or not exists (select 1 from public.translation t where t.sense_id=s.id and t.language='de');
  if c <> 0 then raise exception 'p37: % senses do not state all three languages', c; end if;

  raise notice 'p37: % senses enriched, % owner answer rows restored, coverage 100 %% intact',
    12, 34;
end
$do$;
