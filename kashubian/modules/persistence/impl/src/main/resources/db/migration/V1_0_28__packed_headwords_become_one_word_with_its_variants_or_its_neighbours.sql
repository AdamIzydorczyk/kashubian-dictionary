-- a headword cell that packs several words is split, each part going where its context says
-- (owner decision, 2026-12-30, following the audit recorded in tools/mt/headwords-repair-001).
--
-- Measured there: 2 310 `word` cells join forms with `/` and 22 with `,`; `normalized_word` is the
-- concatenation of the whole cell, and the search index is a prefix match on it, so a part that
-- does not start with the first one is unreachable — 2 139 entries carry a hidden form.
--
-- The context decides what the second form IS:
--   - the same word spelled another way (prothetic j-, a swapped diacritic, a gender or case ending:
--     `miesączno / miesãczno`, `trzej, trzë, troje`) — a spelling variant, and V1_0_23's
--     `variant.spelling*` form rows are where this dictionary keeps that fact, one hop from the
--     typed spelling through the same index (V1_0_24's argument stands verbatim);
--   - another word (`pazurnik / kagùlc`, `weterinôrz / tirast`) — a separate article for it,
--     sharing the very senses the original article defines: the shape the corpus already has
--     (929 senses are defined by more than one article today; `meaning` is a join table precisely
--     because a sense belongs to the dictionary, not to one article).
-- Mechanically, against the first part: equal after `normalize_text`, a prefix of one another, or
-- within two edits ⇒ variant; anything else ⇒ separate article. A same-word part that cannot get
-- one of the three slots the vocabulary names becomes an article instead — searchable and real
-- beats unstated.
--
-- What this file does NOT split, listed loudly: `//` cells (the print's group separator), cells
-- whose parts are not plain words (interjection echoes `tup, tup, tup!`, relative phrases
-- `ten, co célëje`, parentheses, digits), forms carrying the `*` marker, and parts equal to a word
-- that already has its own article — those get an `other` see-also instead, because the
-- cross-reference is the fact, not the spelling. Trailing comma/semicolon dust (`kòrpòrant,`) is
-- stripped as a single-part cell: the headword itself.
--
-- Ids and keys stay the database's own: `nextval` on the app's sequences, `normalize_text` for both
-- normalized columns. Homograph numbers move to the next free number when a word now belongs to
-- two articles (measured: 7 first-part collisions), because that is what the unique index means.

create extension if not exists fuzzystrmatch;

-- ---------------------------------------------------------------------------
-- 1. the state before
-- ---------------------------------------------------------------------------
create temp table p28_before as
select (select count(*) from public.kashubian_entry)    as articles,
       (select count(*) from public.meaning)            as links,
       (select count(*) from public.sense)              as senses,
       (select count(*) from public.word_form)          as form_rows,
       (select count(*) from public.other)              as other_rows,
       (select count(*)
          from public.kashubian_entry
         where word like '%/%' or word like '%,%' or word ~ '[,;]$')   as packed_cells;

-- ---------------------------------------------------------------------------
-- 2. the cells, their parts, and the classification against the first part
-- ---------------------------------------------------------------------------
create temp table cells as
select e.id as entry_id,
       regexp_replace(btrim(e.word), '[,;]+$', '') as cleaned,   -- trailing comma/semicolon dust
       case when e.word like '%/%' then '/' else ',' end         as sep
from public.kashubian_entry e
where e.word like '%/%' or e.word like '%,%' or e.word ~ '[,;]$';

create temp table cells_ok as
select * from cells
where cleaned not like '%//%'            -- the print's stronger separator: a human decides
  and cleaned not like '%*%';            -- the reconstruction marker: an editor's call

create temp table parts as
select c.entry_id, p.n, btrim(p.part) as part, public.normalize_text(btrim(p.part)) as nform
from cells_ok c
     cross join lateral unnest(
         case when c.sep = '/' then regexp_split_to_array(c.cleaned, '\s*/\s*')
              else regexp_split_to_array(c.cleaned, '\s*,\s*') end
     ) with ordinality as p(part, n)
where btrim(p.part) <> '';

-- a comma cell is only mechanical when every part is a single bare word — `ùsz, kacz!` and
-- `ten, co célëje` are phrases with commas inside, not variant lists; a slash part may hold
-- spaces (`w kònkretnym`), a comma part may not
create temp table parts_ok as
select * from parts
where entry_id in (
    select g.entry_id
    from (select entry_id,
                  bool_and(case when s.sep = ',' then part ~ '^[A-Za-zÀ-ž]+$'
                                else part ~ '^[A-Za-zÀ-ž ]+$'
                          end) as clean
          from parts p join cells_ok s using (entry_id)
          group by entry_id) g
    where g.clean);

create temp table classified as
select po.entry_id, po.n, po.part, po.nform,
       case
           when po.n = 1 then 'head'
           when po.nform = h.nform
                and po.part = (select part from parts x where x.entry_id = po.entry_id and x.n = 1)
               then 'dup'                                     -- `hau, hau`: nothing to state twice
           when po.nform = h.nform then 'variant'
           when least(length(po.nform), length(h.nform)) >= 3
                and (po.nform like h.nform || '%' or h.nform like po.nform || '%')
               then 'variant'
           when least(length(po.nform), length(h.nform)) >= 3
                and levenshtein(po.nform, h.nform) <= 2 then 'variant'
           else 'separate'
       end as klass
from parts_ok po
     join lateral (select nform from parts x
                   where x.entry_id = po.entry_id and x.n = 1) h on true;

-- three variant slots exist (V1_0_23); a fourth spelling of one word becomes an article
create temp table final as
select entry_id, n, part, nform,
       case when klass = 'variant'
                 and row_number() over (partition by entry_id, klass
                                        order by n) > 3 then 'separate'
            else klass end as klass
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

-- one new article per distinct new word — planned now, inserted in 3d
create temp table planned_articles as
select nextval('kashubian_entry_id_sequence') as new_id, f.entry_id as origin, f.part, f.nform
from (select distinct on (part) entry_id, part, nform
      from actionable where klass = 'separate' order by part, entry_id) f;

-- ---------------------------------------------------------------------------
-- 3. the moves
-- ---------------------------------------------------------------------------
-- 3a. every processed cell: its article gets its first word; when that word already belongs to
--     other articles (or two heads state the same word), the homograph number moves to the next
--     free one — that is what the unique index means (measured before: 7 first-part collisions)
update public.kashubian_entry e
set word = h.part, normalized_word = h.nform, homograph_number = h.base + h.rk,
    modified_at = now(), modified_by = 'V1_0_28'
from (select hd.entry_id, hd.part, hd.nform,
             coalesce((select max(o.homograph_number) from public.kashubian_entry o
                       where o.word = hd.part
                         and o.id not in (select entry_id from actionable where klass = 'head')),
                      0) as base,
             row_number() over (partition by hd.part order by hd.entry_id) as rk
      from (select distinct entry_id, part, nform from actionable where klass = 'head') hd
     ) h
where e.id = h.entry_id;

-- 3b. same-word parts become variant form rows (V1_0_23's vocabulary)
insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
select entry_id,
       case nth when 1 then 'variant.spelling'
                when 2 then 'variant.spellingSecond'
                else 'variant.spellingThird' end,
       part, nform
from (select entry_id, part, nform,
             row_number() over (partition by entry_id order by n) as nth
      from actionable where klass = 'variant') v;

-- 3c. different words become articles (homograph number behind any current owner of the word)
insert into public.kashubian_entry
    (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word,
     created_at, created_by, homograph_number)
select pa.new_id, o.priority, o.part_of_speech, o.part_of_speech_sub_type,
       pa.part, pa.nform, now(), 'V1_0_28',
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

-- 3g. an article's own headword form row (V1_0_13 keeps `word` in the lemma paradigm too) must
--     not keep stating the old packed cell
update public.word_form wf
set form = h.part, normalized_form = h.nform
from (select distinct entry_id, part, nform from actionable where klass = 'head') h
where wf.kashubian_entry_id = h.entry_id and wf.slot = 'word';

-- 3f. when a word now belongs to two articles at the same number, the later one moves down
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
do $$
declare
    b            p28_before%rowtype;
    now_senses   bigint;
    new_forms    bigint;
    new_articles bigint;
    new_links    bigint;
    new_other    bigint;
    hidden_now   bigint;
    still_packed bigint;
    dup_rows     bigint;
    skipped      text;
begin
    select * into b from p28_before;
    select count(*) into now_senses from public.sense;
    select count(*) into new_forms  from public.word_form
      where slot like 'variant.%'
        and kashubian_entry_id in (select entry_id from actionable);
    select count(*) into new_articles from public.kashubian_entry where created_by = 'V1_0_28';
    select count(*) into new_links    from public.meaning
      where entry_id in (select new_id from planned_articles);
    select count(*) into new_other    from public.other o
      where exists (select 1 from existing_targets t
                    where t.entry_id = o.kashubian_entry_id and t.existing_id = o.other_id);
    select count(*) into dup_rows     from final where klass = 'dup';

    -- nothing measured as hidden is hidden now: every non-head part resolves, by form row,
    -- by article, or by being a prefix of one
    select count(*) into hidden_now
    from (select f.nform, f.part
          from final f
          where f.klass <> 'head' and f.klass <> 'dup'
            and not exists (select 1 from public.word_form wf where wf.normalized_form = f.nform)
            and not exists (select 1 from public.kashubian_entry e2
                            where e2.word = f.part or e2.normalized_word like f.nform || '%')) q;
    if hidden_now > 0 then
        raise exception '% packed parts are still unreachable after the split', hidden_now;
    end if;

    select count(*) into still_packed from public.kashubian_entry e
      where exists (select 1 from actionable a where a.entry_id = e.id)
        and (e.word like '%/%' or e.word like '%,%');
    if still_packed > 0 then
        raise exception '% processed cells still carry a separator in their word', still_packed;
    end if;

    select count(*) into still_packed from public.word_form wf
      where wf.slot = 'word'
        and exists (select 1 from actionable a where a.entry_id = wf.kashubian_entry_id)
        and (wf.form like '%/%' or wf.form like '%,%');
    if still_packed > 0 then
        raise exception '% processed articles keep a packed cell in their own headword form row', still_packed;
    end if;

    if now_senses <> b.senses then
        raise exception 'the sense count moved (% -> %): a split states facts, it does not create meanings',
            b.senses, now_senses;
    end if;
    if (select count(*) from public.meaning) <> b.links + new_links then
        raise exception 'links moved that the new articles do not explain';
    end if;
    if exists (select 1 from public.word_form wf
               join public.kashubian_entry e on e.id = wf.kashubian_entry_id
               where wf.slot like 'variant.%' and wf.form = e.word) then
        raise exception 'an article was given its own spelling as a variant of itself';
    end if;
    if exists (select word, homograph_number from public.kashubian_entry
               group by 1, 2 having count(*) > 1) then
        raise exception 'two articles share a word and a homograph number';
    end if;
    if exists (select 1 from public.kashubian_entry e
               where not exists (select 1 from public.meaning m where m.entry_id = e.id)) then
        raise exception 'an article has no meanings (the copy of links went wrong)';
    end if;

    select string_agg(s, ' | ') into skipped
    from (select distinct 'id ' || c.entry_id || ': ' || left(c.cleaned, 40) as s
          from cells c
          where c.entry_id not in (select entry_id from actionable)
          limit 40) q;

    raise notice 'packed headwords: % cells measured, % processed — % variant.spelling rows, % new '
                 'articles sharing their senses (% links copied), % see-alsos to words that already '
                 'have articles, % plain repeats dropped. Left for a human (%): %',
        b.packed_cells,
        (select count(distinct entry_id) from actionable),
        new_forms, new_articles, new_links, new_other, dup_rows,
        (select count(distinct entry_id) from cells c
          where c.entry_id not in (select entry_id from actionable)),
        left(coalesce(skipped, 'none'), 1200);
end
$$;

drop table p28_before;
drop table cells;
drop table parts;
drop table parts_ok;
drop table classified;
drop table final;
drop table existing_targets;
drop table actionable;
drop table planned_articles;
