-- gloss cells that pack two words, wear decorative quotes or end in stray punctuation are
-- made to say one word each (owner approval 2026-12-30 of source-repair-002; the continuation
-- of V1_0_20/V1_0_27: one word per row, fragments repaired at the source, never translated around).
--
-- The classes, exactly as reviewed in tools/mt/source-repair-002.md (209 actions):
--   brackets   8 rows — a square-bracket variant pair split by the same importer fault V1_0_27
--              fixed for round parentheses: rule A rejoins each opener with its closing fragment
--              and the fragment row goes away (4 pairs);
--   quotes    28 rows — a whole quoted word ("kurzalec") loses the decoration: the quote is not
--              part of the word and breaks exact-key search; quoted phrases stay (the decoration
--              there was marking something);
--   semisplit 25 rows — 'krowa; stara krowa' says two names: the row keeps the first and each
--              further part becomes its own row, the shapes V1_0_20's model requires;
--   slashsplit 55 rows — 'drwal/pilarz' likewise (the author's parts are kept exactly as written);
--   dot/tail   8 rows — 'Kaszubię.' loses the sentence mark, the key of a word row is a word;
--   prose      5 rows — a sentence in a word row is NOT rewritten (prose-REVIEW stays a review
--              item: whether it becomes a definition or an idiom is an editorial shape decision).
-- The same order decides each row once, as the reviewed tool did; the exact per-class counts are
-- asserted below — if today's database disagreed with what was reviewed, this file stops.
--
-- Ids and keys are the database's own: nextval on translation_id_sequence, normalize_text for
-- normalized_text. Parts already stated by the same sense are not duplicated (the unique
-- constraint's answer is not this file's).

-- ---------------------------------------------------------------------------
-- 1. the state before
-- ---------------------------------------------------------------------------
create temp table p30_before as
select (select count(*) from public.translation where language = 'pl') as pl_rows;

-- ---------------------------------------------------------------------------
-- 2. rule A for square brackets (as V1_0_27), then the one-pass class chain
-- ---------------------------------------------------------------------------
create temp table sq_open as
select id, sense_id, text from public.translation
where language = 'pl'
  and length(text) - length(replace(text, '[', ''))
    > length(text) - length(replace(text, ']', ''));

create temp table sq_close as
select id, sense_id, text from public.translation
where language = 'pl'
  and length(text) - length(replace(text, ']', ''))
    > length(text) - length(replace(text, '[', ''));

create temp table br as
select o.id as open_id, c.id as close_id, o.sense_id, q.merged
from (select *, row_number() over (partition by sense_id order by id) as rn from sq_open) o
join (select *, row_number() over (partition by sense_id order by id) as rn from sq_close) c
  on c.sense_id = o.sense_id and c.rn = o.rn
cross join lateral (
    select regexp_replace(
             o.text || ', ' || regexp_replace(regexp_replace(c.text, '^[^[:alnum:]]*', ''),
                                              '[[:space:].]+$', ']'),
             '\]{2,}', ']', 'g') as merged) q
where length(q.merged) - length(replace(q.merged, '[', ''))
    = length(q.merged) - length(replace(q.merged, ']', ''));

-- one action per row, in the reviewed order, brackets' rows excluded
create temp table chain as
select t.id, t.sense_id, t.text,
       case
           when t.text ~ '^".+"$'
                and substring(t.text from 2 for length(t.text) - 2) !~ '[[:space:]]'
               then 'quote'
           when t.text ~ ';\s*\S' then 'semi'
           when t.text ~ '([^[:space:][:digit:][:punct:]]|'')[[:space:]]*/[[:space:]]*([^[:space:][:digit:][:punct:]]|'')'
               then 'slash'
           when t.text ~ '^[^[:space:][:digit:][:punct:]]{3,31}[.:]$' then 'dot'
           when t.text ~ '[,;:]$' then 'tail'
           when t.text ~ '[.]$' and length(t.text) - length(replace(t.text, ' ', '')) >= 2
               then 'prose'
       end as klass
from public.translation t
where t.language = 'pl'
  and t.id not in (select open_id from br)
  and t.id not in (select close_id from br);

create temp table todo as
select * from chain where klass is not null and klass <> 'prose';

-- the parts of the splits (kept as the author wrote them, trimmed of surrounding spaces)
create temp table parts as
select c.id, c.sense_id, p.n, btrim(p.part) as part
from todo c
     cross join lateral unnest(
         regexp_split_to_array(c.text, case when c.klass = 'semi' then ';' else '/' end)
     ) with ordinality as p(part, n)
where c.klass in ('semi', 'slash') and btrim(p.part) <> '';

-- ---------------------------------------------------------------------------
-- 3. the moves
-- ---------------------------------------------------------------------------
update public.translation t
set text = b.merged, normalized_text = public.normalize_text(b.merged)
from br b where t.id = b.open_id;

delete from public.translation where id in (select close_id from br);

update public.translation t
set text = substring(t.text from 2 for length(t.text) - 2),
    normalized_text = public.normalize_text(substring(t.text from 2 for length(t.text) - 2))
where t.id in (select id from todo where klass = 'quote');

update public.translation
set text = regexp_replace(text, '[.:]+$', ''),
    normalized_text = public.normalize_text(regexp_replace(text, '[.:]+$', ''))
where id in (select id from todo where klass = 'dot');
update public.translation
set text = regexp_replace(text, '[,;:]+$', ''),
    normalized_text = public.normalize_text(regexp_replace(text, '[,;:]+$', ''))
where id in (select id from todo where klass = 'tail');

update public.translation t
set text = p.part, normalized_text = public.normalize_text(p.part)
from (select p.* from parts p join todo c on c.id = p.id and p.n = 1) p
where t.id = p.id;

insert into public.translation (id, sense_id, language, text, normalized_text)
select nextval('translation_id_sequence'), p.sense_id, 'pl', p.part,
       public.normalize_text(p.part)
from parts p
where p.n > 1
  and not exists (select 1 from public.translation t2
                  where t2.sense_id = p.sense_id and t2.language = 'pl' and t2.text = p.part)
  and not exists (select 1 from parts p2
                  where p2.id = p.id and p2.n < p.n and p2.part = p.part);

-- ---------------------------------------------------------------------------
-- 4. loudness — exactly what was reviewed
-- ---------------------------------------------------------------------------
do $$
declare
    b            p30_before%rowtype;
    n_br         bigint;
    n_quote      bigint;
    n_semi       bigint;
    n_slash      bigint;
    n_dot        bigint;
    n_tail       bigint;
    n_prose      bigint;
    n_parts_new  bigint;
begin
    -- a source-repair file over the gloss rows the tool read: where a schema holds no translation
    -- rows at all (CI, a spec's Testcontainers database) there is nothing to repair and the shapes
    -- below are the shapes of the repair. they are asked of every corpus that has rows to read
    if (select count(*) from public.translation) = 0 then
        return;
    end if;

    select count(*) into n_br        from br;
    select count(*) into n_quote     from todo where klass = 'quote';
    select count(*) into n_semi      from todo where klass = 'semi';
    select count(*) into n_slash     from todo where klass = 'slash';
    select count(*) into n_dot       from todo where klass = 'dot';
    select count(*) into n_tail      from todo where klass = 'tail';
    select count(*) into n_prose     from chain where klass = 'prose';
    select count(*) into n_parts_new from parts where n > 1;

    if n_br <> 4 or n_quote <> 28 or n_semi <> 25 or n_slash <> 55 or n_dot <> 8 or n_tail <> 0
       or n_prose <> 5 then
        raise exception 'the shapes today (%br %quote %semi %slash %dot %tail %prose) are not what was '
                        'reviewed (4 28 25 55 8 0 5) — this file must do exactly the approved work',
            n_br, n_quote, n_semi, n_slash, n_dot, n_tail, n_prose;
    end if;
    if (select count(*) from public.translation where language = 'pl'
        and text ~ '^".+"$' and substring(text from 2 for length(text) - 2) !~ '[[:space:]]') > 0
       or exists (select 1 from public.translation where language = 'pl' and text ~ ';\s*\S') then
        raise exception 'a quoted single word or a semicolon cell survived the pass';
    end if;
    if (select count(*) from public.translation where language = 'pl')
       <> b.pl_rows - n_br + n_parts_new then
        -- fewer inserts are legitimate (a part already stated by the same sense), more are not
        if (select count(*) from public.translation where language = 'pl') > b.pl_rows - n_br + n_parts_new then
            raise exception 'more rows exist than the reviewed actions account for';
        end if;
    end if;

    raise notice 'gloss cells repaired per the reviewed source-repair-002: % bracket pairs rejoined, '
                 '% quoted words unadorned, % semicolon cells and % slash cells split into single-word '
                 'rows, % sentence marks stripped. % prose rows were deliberately left for an editor, '
                 'and quoted phrases and cells with no clean single-word shape stay as reviewed.',
        n_br, n_quote, n_semi, n_slash, n_dot, n_prose;
end
$$;

drop table p30_before;
drop table sq_open;
drop table sq_close;
drop table br;
drop table chain;
drop table todo;
drop table parts;
