-- four gloss rows that a later split cut inside a parenthesis again are joined back
-- (owner ruling 2026-12-31, found while measuring the item-5 surfaces: „Rejoin them as V1_0_42”).
--
-- V1_0_27 closed the defect class: `V1_0_20` split gloss cells on commas, and a comma *inside* a
-- parenthesis is a comma the author wrote between two words of one gloss, so 52 half-rows were
-- rejoined and the file proved no unclosed parenthesis survived it. Two of those joined rows were
-- cut again eleven migrations later: V1_0_30 (“gloss rows say one word”) split cells on `;` and `/`
-- without looking at brackets, and it cut exactly the two rows whose text V1_0_27 had just put
-- back together — the ones whose source cell held a semicolon or a slash inside the parenthesis:
--
--   sense 10442 `rodzëna`  `rodzina (w znaczeniu węższym; rodzina biologiczna, nuklearna)`
--                          → `rodzina (w znaczeniu węższym` + `rodzina biologiczna, nuklearna)`
--   sense 21837 `(h)arfa`  `sito (budowlane, rolnicze/gospodarskie)`
--                          → `sito (budowlane, rolnicze` + `gospodarskie)`
--
-- The repair is V1_0_27's rule, not an invention: put back the character the split removed, where
-- it was. The texts below are the ones V1_0_27's own review file
-- (`../db/gloss-rows-rejoined.csv`, column `joined_text`) recorded, so the row says again what the
-- printed source says. Matched by (sense, language, text), never by id. After this file the
-- corpus-wide invariant V1_0_27 established holds again: no gloss row keeps an unclosed
-- parenthesis — the loudness block proves it, and that no other row moved.

-- ---------------------------------------------------------------------------
-- 0. the two cut pairs, and the shape they must still have
-- ---------------------------------------------------------------------------
create temp table v42_pair (sense_id bigint, opening_text text, closing_text text, joined_text text);
insert into v42_pair (sense_id, opening_text, closing_text, joined_text) values
    (10442, 'rodzina (w znaczeniu węższym', 'rodzina biologiczna, nuklearna)',
          'rodzina (w znaczeniu węższym; rodzina biologiczna, nuklearna)'),
    (21837, 'sito (budowlane, rolnicze', 'gospodarskie)',
          'sito (budowlane, rolnicze/gospodarskie)');

create temp table v42_open as
select p.sense_id, p.joined_text, t.id
  from v42_pair p join translation t
    on t.sense_id = p.sense_id and t.language = 'pl' and t.text = p.opening_text;
create temp table v42_close as
select p.sense_id, t.id
  from v42_pair p join translation t
    on t.sense_id = p.sense_id and t.language = 'pl' and t.text = p.closing_text;

create temp table v42_state as
select (select count(*) from translation where language='pl')  as rows_pl,
       (select count(*) from translation)                      as rows_all,
       (select count(*) from sense)                            as senses,
       (select count(*) from translation where language='pl'
          and (length(text)-length(replace(text,'(','')))
            <> (length(text)-length(replace(text,')',''))))   as unbalanced;

create temp table v42_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from translation t
  where t.id not in (select id from v42_open union select id from v42_close);

do $do$
declare c bigint;
begin
  -- the halves are rows read out of the corpus; a schema that holds none of them (CI, a
  -- spec's Testcontainers database) matched nothing, and the counts below are the counts of
  -- that match
  if (select count(*) from v42_open) = 0 and (select count(*) from v42_close) = 0 then return; end if;

  select count(*) into c from v42_open;
  if c <> 2 then raise exception 'v42: % opening halves matched, expected 2', c; end if;
  select count(*) into c from v42_close;
  if c <> 2 then raise exception 'v42: % closing halves matched, expected 2', c; end if;
  -- each half is what it must be: unbalanced on its own, and the only such pair on the sense
  select count(*) into c from v42_pair p
    where (length(p.opening_text)-length(replace(p.opening_text,'(','')))
        <> (length(p.opening_text)-length(replace(p.opening_text,')','')))
       or (length(p.closing_text)-length(replace(p.closing_text,'(','')))
        <> (length(p.closing_text)-length(replace(p.closing_text,')','')));
  if c <> 2 then raise exception 'v42: % recorded pairs do not hold two cut halves, expected 2', c; end if;
  select count(*) into c from (
      select t.sense_id from translation t
      where t.language='pl'
        and (length(t.text)-length(replace(t.text,'(','')))
          <> (length(t.text)-length(replace(t.text,')','')))
        and t.sense_id in (select sense_id from v42_pair)
      group by 1 having count(*) <> 2) x;
  if c <> 0 then raise exception 'v42: % senses do not hold exactly the two cut halves', c; end if;
  -- the joined text may not already be a row of that sense under any wording
  select count(*) into c from v42_pair p join translation t
    on t.sense_id = p.sense_id and t.language='pl'
    and t.normalized_text = public.normalize_text(p.joined_text);
  if c <> 0 then raise exception 'v42: % joined glosses are already stated', c; end if;
  if (select unbalanced from v42_state) <> 4 then
    raise exception 'v42: % unclosed parenthesis rows exist, expected the 4 measured', (select unbalanced from v42_state);
  end if;
  raise notice 'v42: the 2 cut pairs verified against live rows';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. join: the opening row says the whole gloss again, the closing half goes
-- ---------------------------------------------------------------------------
update translation t
   set text = p.joined_text, normalized_text = public.normalize_text(p.joined_text)
  from v42_pair p join v42_open o on o.sense_id = p.sense_id
 where t.id = o.id;

delete from translation t using v42_close c where t.id = c.id;

-- ---------------------------------------------------------------------------
-- 2. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
  -- the same note: the arithmetic below describes the joining this file did to the corpus
  if (select count(*) from v42_open) = 0 then return; end if;

  select count(*) into c from translation where language='pl';
  if c <> (select rows_pl from v42_state) - 2 then
    raise exception 'v42: pl rows are %, expected % minus 2', c, (select rows_pl from v42_state);
  end if;
  select count(*) into c from translation;
  if c <> (select rows_all from v42_state) - 2 then raise exception 'v42: % rows in total', c; end if;
  if (select count(*) from sense) <> (select senses from v42_state) then raise exception 'v42: a sense moved'; end if;

  -- the two rows say exactly the recorded text, with the key the same rule writes
  select count(*) into c from v42_pair p join translation t
    on t.sense_id = p.sense_id and t.language='pl'
    where t.text <> p.joined_text or t.normalized_text <> public.normalize_text(p.joined_text);
  if c <> 0 then raise exception 'v42: % joined rows are not the recorded text/key', c; end if;
  select count(*) into c from v42_close x where exists (select 1 from translation t where t.id = x.id);
  if c <> 0 then raise exception 'v42: % closing halves still exist', c; end if;

  -- nothing else in the corpus changed, byte for byte
  select count(*) into c from v42_untouched u join translation t using (id)
    where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
       or t.sense_id is distinct from u.sense_id or t.language is distinct from u.language;
  if c <> 0 then raise exception 'v42: % rows outside the join changed', c; end if;
  select count(*) into c from v42_untouched u where not exists (select 1 from translation t where t.id = u.id);
  if c <> 0 then raise exception 'v42: % rows outside the join disappeared', c; end if;

  -- V1_0_27's invariant holds again: no gloss row keeps an unclosed parenthesis
  select count(*) into c from translation where language='pl'
    and (length(text)-length(replace(text,'(',''))) <> (length(text)-length(replace(text,')','')));
  if c <> 0 then raise exception 'v42: % unclosed parenthesis rows remain', c; end if;

  -- and no sense states one gloss twice under any wording because of this file
  select count(*) into c from translation t join v42_pair p on t.sense_id = p.sense_id
    and t.language='pl'
    and t.normalized_text = public.normalize_text(p.joined_text);
  if c <> 2 then raise exception 'v42: % rows state a joined gloss, expected the 2 joined rows', c; end if;

  raise notice 'v42: 2 cut gloss rows joined back, pl rows %, unclosed parentheses 0',
    (select count(*) from translation where language='pl');
end
$do$;
