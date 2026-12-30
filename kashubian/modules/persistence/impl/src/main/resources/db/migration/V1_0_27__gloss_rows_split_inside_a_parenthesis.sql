-- the halves a comma-split left inside a parenthesis are joined back into one gloss
-- (TRANSLATION_PLAN.md P3.5; the owner's rule, 2026-12-30: a defective source row is repaired,
-- never translated around)
--
-- `V1_0_20__translation_rows.sql` split a packed gloss cell on every comma and said so: "the
-- other separators are not split: 675 cells hold parentheses, 56 a slash, 25 a semicolon". What
-- it did not count is a comma *inside* a parenthesis, which is a comma the author wrote between
-- two words of one gloss, not between two glosses. `stokrotka (pospolita, łąkowa), polna` came
-- out as three rows, and two of them are not words: `stokrotka (pospolita` and `łąkowa)`.
--
-- Measured on this corpus today (schema 1.0.26, adam-server's `kas`):
--
--     pl gloss rows holding a parenthesis                                        690
--     of those, balanced inside one row - fine, and not touched here           638   `bić (bydło)`
--     rows with an unbalanced parenthesis                                      104
--     senses holding such a row                                                 52
--     senses holding exactly one opening half and one closing half              52   <- all of them
--     opening halves whose closing half is missing                               0
--     closing halves whose opening half is missing                               0
--
-- The defect is therefore closed: every half has its other half on the same sense, and the two
-- are rejoined here with `, ` - the character the split removed, put back where it was. The
-- joined text and its search key are both written, the second by `public.normalize_text()`, the
-- same rule V1_0_20 wrote and `shared.normalize()` spells in Kotlin; a stray space cannot
-- change a key, since that rule drops whitespace.
--
-- The 52 pairs are listed in `../db/gloss-rows-rejoined.csv` (the two fragments, the row ids
-- that go, the text that stands). Two things that file also shows are deliberately NOT done
-- here:
--
--   * 22 further rows of these senses are balanced on their own (`polna`, `sidła`, `marka`).
--     Whether the author meant them inside or outside the parenthesis cannot be recovered from
--     the database - a row id carries no source order, and measured, the closing half very
--     often has the smaller id - so they stand and are listed for a human second look.
--   * one gloss that is not a cut at all: sense 7113 (`nieprosti`, "Odbiegający od normy")
--     answers `jak być powinien` ("as it should be"), which states the opposite of the sense and
--     of its four other glosses (`nie taki`, `niewłaściwy`, `podejrzany`, `zły`), and is the
--     only such gloss in the corpus. It lost its negation somewhere before this database. The
--     owner chose the repair: `nie jak być powinien`. It is written out below as a correction
--     row, matched by (sense, language, text) and not by id, so it lands the same way on any
--     restore of this corpus.

-- ---------------------------------------------------------------------------
-- 1. the halves, paired
-- ---------------------------------------------------------------------------
create temp table split_rows as
select t.id, t.sense_id, t.text,
       (length(t.text) - length(replace(t.text, '(', '')))
     - (length(t.text) - length(replace(t.text, ')', ''))) as unbalanced
  from translation t
 where t.language = 'pl'
   and (t.text like '%(%' or t.text like '%)%');

-- only the shape the corpus holds: one opening half and one closing half under one sense. A
-- sense shaped otherwise is left alone and the loudness block stops the migration, because the
-- point of this file is that no half survives it.
create temp table split_pairs as
select o.sense_id, o.id as opening_id, o.text as opening_text,
       c.id as closing_id, c.text as closing_text,
       o.text || ', ' || c.text as joined_text
  from split_rows o
  join split_rows c on c.sense_id = o.sense_id and c.unbalanced < 0
  join (select sense_id
          from split_rows
         group by sense_id
        having count(*) filter (where unbalanced > 0) = 1
           and count(*) filter (where unbalanced < 0) = 1) one on one.sense_id = o.sense_id
 where o.unbalanced > 0;

-- the state before anything moves, and everything this file may not touch
create temp table join_before as
select (select count(*) from translation)                                as rows_all,
       (select count(*) from translation where language = 'pl')          as rows_pl,
       (select count(*) from split_rows where unbalanced <> 0)           as rows_split,
       (select count(*) from split_pairs)                                as pairs,
       (select count(*) from translation t
         where t.language = 'pl'
           and t.sense_id in (select sense_id from split_pairs)
           and t.id not in (select opening_id from split_pairs)
           and t.id not in (select closing_id from split_pairs))         as siblings_left_alone,
       (select count(*) from sense)                                      as senses,
       (select count(*) from meaning)                                    as links,
       (select count(*) from localized_text)                             as sense_and_other_texts;

-- the one gloss this file restates rather than joins, listed before the snapshot below so the
-- snapshot can see it is not an untouched row
create temp table gloss_text_corrections as
select 7113::bigint as sense_id, 'pl'::varchar as language,
       'jak być powinien'::varchar as old_text,
       'nie jak być powinien'::varchar as new_text;

create temp table join_untouched as
select t.id, t.text, t.normalized_text
  from translation t
 where t.id not in (select opening_id from split_pairs union select closing_id from split_pairs)
   and not exists (select 1 from gloss_text_corrections c
                    where c.sense_id = t.sense_id and c.language = t.language and c.old_text = t.text);

-- ---------------------------------------------------------------------------
-- 2. the one gloss that lost a word rather than being cut (its correction row is above)
-- ---------------------------------------------------------------------------
update translation t
   set text = c.new_text,
       normalized_text = public.normalize_text(c.new_text)
  from gloss_text_corrections c
 where t.sense_id = c.sense_id
   and t.language = c.language
   and t.text = c.old_text;

-- ---------------------------------------------------------------------------
-- 3. join the halves: the opening row stands, the closing row goes
-- ---------------------------------------------------------------------------
update translation t
   set text = p.joined_text,
       normalized_text = public.normalize_text(p.joined_text)
  from split_pairs p
 where t.id = p.opening_id;

delete from translation t
 using split_pairs p
 where t.id = p.closing_id;

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $$
declare
    still_split bigint;
    unpaired bigint;
    joined_missing bigint;
    keys_wrong bigint;
    over_limit bigint;
    duplicated bigint;
    others_moved bigint;
    old_text_left bigint;
begin
    -- the whole point: no gloss row keeps an unclosed parenthesis
    select count(*) into still_split
      from translation
     where language = 'pl'
       and (length(text) - length(replace(text, '(', '')))
         <> (length(text) - length(replace(text, ')', '')));
    if still_split <> 0 then
        select count(*) into unpaired
          from (select sense_id
                  from translation
                 where language = 'pl'
                   and (length(text) - length(replace(text, '(', '')))
                     <> (length(text) - length(replace(text, ')', '')))
                 group by sense_id) x;
        raise exception 'the join left % gloss rows with an unbalanced parenthesis across % senses, a shape this file does not pair',
            still_split, unpaired;
    end if;

    -- every pair became the text this file wrote, with the search key the application would write
    select count(*) into joined_missing
      from split_pairs p
     where not exists (select 1 from translation t
                        where t.sense_id = p.sense_id and t.language = 'pl' and t.text = p.joined_text);
    if joined_missing <> 0 then
        raise exception 'the join left % pairs whose rejoined gloss is not in the table', joined_missing;
    end if;

    select count(*) into keys_wrong
      from translation t
      join split_pairs p on p.sense_id = t.sense_id and t.text = p.joined_text
     where t.normalized_text <> public.normalize_text(p.joined_text)
        or public.normalize_text(t.normalized_text) <> t.normalized_text;
    if keys_wrong <> 0 then
        raise exception 'the join wrote % search keys that are not what the application''s rule derives', keys_wrong;
    end if;

    -- the limit the write path itself enforces (TranslationDto, 100 characters): a gloss this
    -- file cannot write must not be created silently
    select count(*) into over_limit from split_pairs where length(joined_text) > 100;
    if over_limit <> 0 then
        raise exception 'the join would write % gloss rows longer than the 100 characters the application accepts (see gloss-rows-rejoined.csv)',
            over_limit;
    end if;

    -- the unique index on (sense_id, language, text) is not tricked by a case or space change
    select count(*) into duplicated
      from (select sense_id, language, text from translation
             group by sense_id, language, text having count(*) > 1) x;
    if duplicated <> 0 then
        raise exception 'the join left % translation rows repeating a word one sense already states', duplicated;
    end if;

    -- rows: only the closing halves of the counted pairs disappear
    if (select count(*) from translation) <> (select rows_all from join_before) - (select pairs from join_before) then
        raise exception 'the join left % translation rows where % minus the % closing halves expected %',
            (select count(*) from translation), (select rows_all from join_before),
            (select pairs from join_before), (select rows_all from join_before) - (select pairs from join_before);
    end if;
    if (select count(*) from translation where language = 'pl')
        <> (select rows_pl from join_before) - (select pairs from join_before) then
        raise exception 'the join changed the polish gloss count by something other than the % closing halves',
            (select pairs from join_before);
    end if;

    -- and nothing else moved by one character
    select count(*) into others_moved
      from join_untouched u
      join translation t on t.id = u.id
     where t.text is distinct from u.text
        or t.normalized_text is distinct from u.normalized_text;
    if others_moved <> 0 then
        raise exception 'the join rewrote % gloss rows it did not pair or correct', others_moved;
    end if;

    -- senses, links and text rows are not this file's business
    if (select count(*) from sense) <> (select senses from join_before)
       or (select count(*) from meaning) <> (select links from join_before)
       or (select count(*) from localized_text) <> (select sense_and_other_texts from join_before) then
        raise exception 'the join touched senses, links or sense texts, which it has no reason to touch';
    end if;

    -- the one correction: the old text is gone, the new one stands
    select count(*) into old_text_left
      from translation t
      join gloss_text_corrections c on c.sense_id = t.sense_id and c.language = t.language
     where t.text = c.old_text;
    if old_text_left <> 0 then
        raise exception 'the corrected gloss is still written the old way in % rows', old_text_left;
    end if;

    raise notice 'the join rejoined % halves into % complete gloss rows under % senses; no unbalanced parenthesis remains',
        2 * (select pairs from join_before), (select pairs from join_before), (select pairs from join_before);
    if (select siblings_left_alone from join_before) > 0 then
        raise notice 'the join left % rows of those senses alone because they stand on their own; they are listed in gloss-rows-rejoined.csv for a second look',
            (select siblings_left_alone from join_before);
    end if;
    if exists (select 1 from translation t
                join gloss_text_corrections c on c.sense_id = t.sense_id
                                             and c.language = t.language
                                             and c.new_text = t.text) then
        raise notice 'the join restated one gloss that had lost its negation (sense 7113, see gloss-rows-rejoined.csv)';
    end if;
end $$;

drop table join_before;
drop table join_untouched;
drop table split_rows;
drop table split_pairs;
drop table gloss_text_corrections;
