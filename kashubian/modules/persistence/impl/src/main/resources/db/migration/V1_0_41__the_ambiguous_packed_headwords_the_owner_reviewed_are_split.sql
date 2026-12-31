-- the ambiguous packed headwords the owner looked at twice are split now
-- (owner ruling 2026-12-31 on the item-5 surfaces, tools/mt/item5-surfaces-001.md: „Split the
-- 155 non-parentheses classes”). V1_0_28 split the packed `word` cells whose context was
-- readable and listed 198 ambiguous ones in `tools/mt/headwords-pending-001.csv` for a human
-- second look. The second look happened: every class is split except the 43
-- cells whose parts carry parentheses — there the bracket IS the variant boundary
-- (`młodzë(z)na / młodzéż(ô)`), and removing it rewrites the author's cell, which is editor
-- territory (D2). 155 entries are in scope; 146 hold a `/` cell today and
-- 142 of those have parts that are plain words, so 142 articles are
-- processed. Mechanism is V1_0_28's step by step, with the owner's three differences: the print's
-- `//` group separator counts as a separator now (the 8 cells V1_0_28 left for a human); a part
-- keeps the author's marks, since the corpus already writes 389 `*`-marked and 119
-- `!`-marked headwords and the mark is part of the dictionary's text; and the same-word test
-- runs on the bare stem, because `*` speaks about the source, not about the spelling —
-- `*jemno / *jemnie` is one word spelled twice and joins it as a variant spelling.
-- Same-word ⇒ variant.spelling form rows (three slots exist, a fourth spelling becomes an article);
-- another word ⇒ its own article stating the very senses the original defines; a part that already
-- has an article ⇒ a see-also. The senses are not touched: a split states facts, it does not
-- create meanings.

create extension if not exists fuzzystrmatch;

-- ---------------------------------------------------------------------------
-- 0. the approved scope, verified against the live rows
-- ---------------------------------------------------------------------------
create temp table v41_id (entry_id bigint primary key);
insert into v41_id (entry_id) values
    (18),
    (94),
    (459),
    (555),
    (748),
    (1160),
    (1254),
    (1316),
    (1780),
    (1888),
    (1924),
    (2166),
    (2388),
    (2437),
    (2465),
    (2526),
    (2767),
    (2779),
    (2787),
    (2788),
    (2810),
    (2863),
    (2966),
    (3048),
    (3110),
    (3123),
    (3161),
    (3330),
    (3522),
    (3586),
    (3820),
    (4121),
    (4130),
    (4135),
    (4182),
    (4183),
    (4398),
    (4488),
    (4587),
    (4606),
    (5188),
    (5530),
    (5577),
    (5962),
    (6043),
    (6636),
    (6637),
    (6645),
    (6806),
    (6840),
    (6931),
    (6941),
    (7565),
    (7579),
    (8389),
    (8597),
    (8790),
    (8858),
    (8860),
    (8866),
    (9126),
    (9214),
    (9284),
    (9301),
    (9361),
    (9692),
    (9750),
    (9807),
    (10001),
    (10008),
    (10302),
    (10314),
    (10502),
    (10505),
    (10818),
    (10820),
    (11163),
    (11164),
    (11329),
    (11332),
    (11567),
    (11841),
    (12566),
    (13133),
    (13678),
    (13996),
    (14160),
    (14559),
    (14739),
    (14760),
    (15050),
    (15409),
    (15443),
    (15444),
    (16405),
    (16605),
    (16925),
    (17257),
    (17258),
    (17742),
    (18265),
    (18310),
    (18895),
    (19251),
    (19545),
    (20064),
    (20121),
    (20727),
    (21343),
    (21379),
    (21863),
    (22098),
    (22144),
    (25648),
    (25672),
    (26331),
    (28261),
    (31293),
    (31683),
    (31684),
    (31785),
    (31821),
    (31976),
    (32110),
    (32200),
    (32711),
    (32748),
    (32816),
    (32834),
    (33040),
    (33894),
    (33989),
    (34260),
    (34315),
    (34362),
    (34366),
    (34446),
    (34523),
    (34711),
    (34859),
    (34904),
    (34905),
    (34927),
    (34940),
    (34941),
    (34979),
    (35336),
    (35337),
    (35338),
    (35431),
    (35881),
    (36171),
    (36177),
    (36178),
    (36183);

-- whether this database is the corpus the owner reviewed: the approved entries are here. the
-- counts below are the counts of work done to that corpus, and every statement of this file
-- follows this list, so an unseeded schema (CI, a spec's Testcontainers database) met a file
-- that did nothing
create temp table v41_here as
select count(*) as listed_here from v41_id i join public.kashubian_entry e on e.id = i.entry_id;

do $do$
declare c bigint;
begin
  select count(*) into c from v41_id;
  if c <> 155 then raise exception 'v41: % approved ids, expected 155', c; end if;
  if (select listed_here from v41_here) = 0 then return; end if;
  select count(*) into c from v41_id i join kashubian_entry e on e.id = i.entry_id;
  if c <> 155 then raise exception 'v41: % approved entries no longer exist', 155 - c; end if;
  select count(*) into c from v41_id i join kashubian_entry e on e.id = i.entry_id
    where e.word like '%/%' or e.word like '%,%';
  if c <> 155 then raise exception 'v41: % approved entries are no longer packed cells', 155 - c; end if;
  raise notice 'v41: % approved packed cells verified live', c;
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before
-- ---------------------------------------------------------------------------
create temp table v41_before as
select (select count(*) from public.kashubian_entry)   as articles,
       (select count(*) from public.meaning)           as links,
       (select count(*) from public.sense)             as senses,
       (select count(*) from public.word_form)         as form_rows,
       (select count(*) from public.other)             as other_rows;

-- ---------------------------------------------------------------------------
-- 2. the cells, their parts, and the classification against the first part
-- ---------------------------------------------------------------------------
create temp table cells as
select e.id as entry_id, e.word as raw,
       replace(btrim(e.word), '//', '/') as cleaned       -- the print's group separator is a separator now
  from public.kashubian_entry e
  join v41_id i on i.entry_id = e.id
 where e.word like '%/%';

create temp table parts as
select c.entry_id, p.n, btrim(p.part) as part
  from cells c
       cross join lateral unnest(regexp_split_to_array(c.cleaned, '\s*/\s*'))
         with ordinality as p(part, n)
 where btrim(p.part) <> '';

-- a part must be a word, not prose. The author's marks (`*`, `!`, a hyphen fragment) are
-- allowed; anything else (brackets, digits, quotes) keeps the cell for an editor.
create temp table parts_ok as
select * from parts
 where entry_id in (
    select g.entry_id from (
      select entry_id, bool_and(part ~ '^[A-Za-zÀ-ž*!\-– ]+$') as clean
        from parts group by entry_id) g
    where g.clean);

-- the bare stem the same-word test compares: the `*` attestation mark and a trailing `!` are
-- not part of the spelling
create temp table cmp as
select entry_id, n, part,
       regexp_replace(btrim(translate(part, '*', ' ')), '!+\s*$', '') as bare
  from parts_ok;

create temp table classified as
select c.entry_id, c.n, c.part, c.bare,
       case
           when c.n = 1 then 'head'
           when c.bare = h.bare
                and c.part = (select part from cmp x where x.entry_id = c.entry_id and x.n = 1)
                then 'dup'
           when c.bare = h.bare then 'variant'
           when least(length(c.bare), length(h.bare)) >= 3
                and (c.bare like h.bare || '%' or h.bare like c.bare || '%') then 'variant'
           when least(length(c.bare), length(h.bare)) >= 3
                and levenshtein(c.bare, h.bare) <= 2 then 'variant'
           else 'separate'
       end as klass
  from cmp c
  join lateral (select bare from cmp x where x.entry_id = c.entry_id and x.n = 1) h on true;

-- three variant slots exist (V1_0_23); a fourth spelling of one word becomes an article
create temp table final as
select entry_id, n, part, bare,
       case when klass = 'variant'
                 and row_number() over (partition by entry_id, klass order by n) > 3
            then 'separate' else klass end as klass
  from classified;

-- parts that already have their own article by that exact word: the see-also is the fact
create temp table existing_targets as
select distinct on (f.part, f.entry_id) f.entry_id, f.part, e.id as existing_id
  from final f
  join public.kashubian_entry e on e.word = f.part
 where f.klass = 'separate';

create temp table actionable as
select f.* from final f
where f.klass <> 'separate'
   or not exists (select 1 from existing_targets t
                  where t.entry_id = f.entry_id and t.part = f.part);

-- one new article per distinct new word — planned now, inserted in 3c
create temp table planned_articles as
select nextval('kashubian_entry_id_sequence') as new_id, f.entry_id as origin, f.part,
       public.normalize_text(f.part) as nform
from (select distinct on (part) entry_id, part
      from actionable where klass = 'separate' order by part, entry_id) f;

do $do$
declare c bigint;
begin
  if (select listed_here from v41_here) = 0 then return; end if;

  select count(distinct entry_id) into c from actionable;
  if c <> 142 then raise exception 'v41: % cells would be processed, expected 142', c; end if;
  select count(*) into c from final where klass = 'variant';
  if c <> 97 then raise exception 'v41: % same-word parts, expected 97', c; end if;
  select count(*) into c from final where klass = 'separate';
  if c <> 61 then raise exception 'v41: % different-word parts, expected 61', c; end if;
  select count(*) into c from existing_targets;
  if c <> 1 then raise exception 'v41: % parts already have an article, expected 1', c; end if;
  select count(*) into c from planned_articles;
  if c <> 60 then raise exception 'v41: % new articles planned, expected 60', c; end if;
  select count(*) into c from final where klass = 'dup';
  if c <> 0 then raise exception 'v41: % repeated parts, expected 0', c; end if;
  raise notice 'v41: classification matches the reviewed measurement: % cells, % variant parts, % new articles',
    142, 97, 60;
end
$do$;

-- ---------------------------------------------------------------------------
-- 3. the moves (V1_0_28's, in its order)
-- ---------------------------------------------------------------------------
-- 3a. every processed cell: its article gets its first word, marks and all; a word that now
--     belongs to more than one article takes the next free homograph number
update public.kashubian_entry e
set word = h.part, normalized_word = h.nform, homograph_number = h.base + h.rk,
    modified_at = now(), modified_by = 'V1_0_41'
from (select hd.entry_id, hd.part, public.normalize_text(hd.part) as nform,
             coalesce((select max(o.homograph_number) from public.kashubian_entry o
                       where o.word = hd.part
                         and o.id not in (select entry_id from actionable where klass = 'head')),
                      0) as base,
             row_number() over (partition by hd.part order by hd.entry_id) as rk
      from (select distinct entry_id, part from actionable where klass = 'head') hd
     ) h
where e.id = h.entry_id;

-- 3b. same-word parts become variant form rows (V1_0_23's vocabulary), the author's marks kept
insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
select entry_id,
       case nth when 1 then 'variant.spelling'
                when 2 then 'variant.spellingSecond'
                else 'variant.spellingThird' end,
       part, public.normalize_text(part)
from (select entry_id, part,
             row_number() over (partition by entry_id order by n) as nth
      from actionable where klass = 'variant') v;

-- 3c. different words become articles (homograph number behind any current owner of the word)
insert into public.kashubian_entry
    (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word,
     created_at, created_by, homograph_number)
select pa.new_id, o.priority, o.part_of_speech, o.part_of_speech_sub_type,
       pa.part, pa.nform, now(), 'V1_0_41',
       coalesce((select max(homograph_number) from public.kashubian_entry o2
                 where o2.word = pa.part), 0) + 1
from planned_articles pa
     join public.kashubian_entry o on o.id = pa.origin;

-- 3d. the links: a new article states the same senses the original one does
insert into public.meaning (id, entry_id, sense_id, "position")
select nextval('meaning_id_sequence'), pa.new_id, m.sense_id, m."position"
from planned_articles pa
     join public.meaning m on m.entry_id = pa.origin;

-- 3e. parts that already have an article: a see-also, the cross-reference itself
insert into public.other (id, kashubian_entry_id, other_id)
select nextval('other_id_sequence'), t.entry_id, t.existing_id
from existing_targets t
where not exists (select 1 from public.other o
                  where o.kashubian_entry_id = t.entry_id and o.other_id = t.existing_id);

-- 3f. an article's own headword form row must not keep stating the old packed cell
update public.word_form wf
set form = h.part, normalized_form = h.nform
from (select distinct entry_id, part, public.normalize_text(part) as nform
        from actionable where klass = 'head') h
where wf.kashubian_entry_id = h.entry_id and wf.slot = 'word';

-- 3g. when a word now belongs to two articles at the same number, the later one moves down
update public.kashubian_entry e
set homograph_number = nf + 1
from (select e2.id,
             coalesce((select max(homograph_number) from public.kashubian_entry o
                       where o.word = e2.word and o.id <> e2.id), 0) as nf
      from public.kashubian_entry e2) q
where e.id = q.id
  and exists (select 1 from public.kashubian_entry o
              where o.word = e.word and o.id <> e.id and o.homograph_number = e.homograph_number);

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $do$
declare b v41_before%rowtype; c bigint; skipped text;
begin
  select * into b from v41_before;

  -- the same note: these are the counts of the split's work on the reviewed corpus
  if (select listed_here from v41_here) = 0 then return; end if;

  if (select count(*) from public.sense) <> 44139 then
    raise exception 'v41: the sense count moved to %: a split states facts, it does not create meanings',
      (select count(*) from public.sense);
  end if;

  -- exactly the measured numbers happened
  select count(*) into c from public.kashubian_entry where created_by = 'V1_0_41';
  if c <> 60 then raise exception 'v41: % articles created, expected 60', c; end if;
  select count(*) into c from public.meaning
    where entry_id in (select new_id from planned_articles);
  if c <> 91 then raise exception 'v41: % links copied to new articles, expected 91', c; end if;
  select count(*) into c from public.word_form
    where slot like 'variant.%' and kashubian_entry_id in (select entry_id from actionable);
  if c <> 97 then raise exception 'v41: % variant rows written, expected 97', c; end if;
  select count(*) into c from public.other o
    where exists (select 1 from existing_targets t
                  where t.entry_id = o.kashubian_entry_id and t.existing_id = o.other_id);
  if c <> 1 then raise exception 'v41: % see-alsos, expected 1', c; end if;
  if (select count(*) from public.meaning) <> b.links + 91 then
    raise exception 'v41: links moved that the new articles do not explain';
  end if;

  -- the point of the file: no processed cell still hides a form
  select count(*) into c from public.kashubian_entry e
    where exists (select 1 from actionable a where a.entry_id = e.id)
      and (e.word like '%/%' or e.word like '%,%');
  if c <> 0 then raise exception 'v41: % processed cells still carry a separator', c; end if;
  select count(*) into c from public.word_form wf
    where wf.slot = 'word'
      and exists (select 1 from actionable a where a.entry_id = wf.kashubian_entry_id)
      and (wf.form like '%/%' or wf.form like '%,%');
  if c <> 0 then raise exception 'v41: % headword form rows still carry a packed cell', c; end if;
  select count(*) into c from (
      select f.part from final f
      where f.klass <> 'head' and f.klass <> 'dup'
        and not exists (select 1 from public.word_form wf where wf.normalized_form = public.normalize_text(f.part))
        and not exists (select 1 from public.kashubian_entry e2
                        where e2.word = f.part or e2.normalized_word like public.normalize_text(f.part) || '%')) q;
  if c <> 0 then raise exception 'v41: % split parts are still unreachable', c; end if;

  -- the model's own shape stays true
  if exists (select 1 from public.word_form wf
             join public.kashubian_entry e on e.id = wf.kashubian_entry_id
             where wf.slot like 'variant.%' and wf.form = e.word) then
    raise exception 'v41: an article was given its own spelling as a variant of itself';
  end if;
  if exists (select word, homograph_number from public.kashubian_entry
             group by 1,2 having count(*) > 1) then
    raise exception 'v41: two articles share a word and a homograph number';
  end if;
  if exists (select 1 from public.kashubian_entry e
             where not exists (select 1 from public.meaning m where m.entry_id = e.id)) then
    raise exception 'v41: an article has no meanings (the copy of links went wrong)';
  end if;
  if exists (select entry_id, count(*) n, max("position") mx, count(distinct "position") dp, min("position") mn
             from public.meaning group by entry_id
             having max("position") <> count(*) or count(distinct "position") <> count(*) or min("position") <> 1) then
    raise exception 'v41: article positions are not dense';
  end if;

  select string_agg(s, ' | ') into skipped
  from (select distinct 'id ' || c.entry_id || ': ' || left(c.cleaned, 40) as s
          from cells c
          where c.entry_id not in (select entry_id from actionable)
          limit 40) q;
  raise notice 'v41: % approved cells, % processed — % variant.spelling rows, % new articles with % '
    'links, % see-alsos. Left for an editor: the parentheses cells, % phrase cells and % cells with '
    'unplain parts: %',
    155, 142, 97, 60, 91, 1,
    155 - 146, 146 - 142, left(coalesce(skipped, 'none'), 900);
end
$do$;
