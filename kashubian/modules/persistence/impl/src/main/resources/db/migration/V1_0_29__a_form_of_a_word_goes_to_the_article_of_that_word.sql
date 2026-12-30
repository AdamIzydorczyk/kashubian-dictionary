-- an inflected-form row that packs two words is split, and the second word's form goes to the
-- article of that word (owner go 2026-12-30, the level below V1_0_28 — a split is only finished
-- when the paradigm rows follow the words).
--
-- Measured: 19 255 `word_form` rows (never the `word` slot, V1_0_28 handled that) state a form as
-- `szëflë / szëplë`. At this level the parts are not two headwords to invent — V1_0_28 already
-- created the second article, but articles it created have NO paradigm rows: the packed row on the
-- first article is where their forms still live. `normalized_form` being the concatenation also
-- leaves the second form unresolvable through the search index.
--
-- What moves, and only when every part of the claim is exact:
--   the row has exactly two parts; one part fits the host article's word (a form of a word starts
--   with that word — allow two edits for an alternation, k→cz); the other part fits exactly one
--   article that shares the sense (the only relation that licenses a form belonging to another
--   article); that sibling lacks the slot, and the slot is a form of the sibling's part of speech
--   (V1_0_14's own vocabulary answers that).
-- Then: the sibling gets its form row, the host keeps its own. 3 916 rows, completing the
-- paradigms of 335 articles; 71 rows where a fit is ambiguous stay and are counted.
--
-- What this file deliberately does NOT touch: forms that are the SAME word spelled two ways
-- (`żądaniu / żądanim`, `strzélbò / strzelbò` — both parts fit the host word and no sibling).
-- Both are true forms of one slot, and `word_form` addresses a form by (article, slot) — stating
-- them separately means fields the model classes do not have yet: the variant family exists for
-- the lemma (V1_0_23), not per inflected case. That is a vocabulary/REST/editor decision
-- (VARIATION_PLAN territory), not a fact this file may invent; after this file they are counted
-- loudly.

create extension if not exists fuzzystrmatch;

-- ---------------------------------------------------------------------------
-- 1. the state before
-- ---------------------------------------------------------------------------
create temp table p29_before as
select (select count(*) from public.word_form) as form_rows,
       (select count(*) from public.word_form
         where slot <> 'word' and form like '%/%')                       as packed_rows,
       (select count(*) from public.kashubian_entry)                    as articles,
       (select count(*) from public.sense)                              as senses,
       (select count(*) from public.meaning)                            as links;

-- ---------------------------------------------------------------------------
-- 2. the parts, and the fit against the host and against sense-sharing articles
-- ---------------------------------------------------------------------------
create temp table pf as
select wf.kashubian_entry_id as entry_id, wf.slot, wf.form, p.n,
       btrim(p.part) as part, public.normalize_text(btrim(p.part)) as nform
from public.word_form wf
     cross join lateral unnest(regexp_split_to_array(wf.form, '\s*/\s*'))
         with ordinality as p(part, n)
where wf.slot <> 'word' and wf.form like '%/%' and btrim(p.part) <> '';

-- a form of a word starts with that word (normalized), allowing two edits for an alternation
create temp table fit as
select pf.entry_id as host, pf.slot, pf.form, pf.n,
       e2.id as sibling,
       (length(pf.nform) >= length(public.normalize_text(e.word))
        and levenshtein(left(pf.nform, greatest(length(public.normalize_text(e.word)), 1)),
                        public.normalize_text(e.word)) <= 2)          as fits_host,
       (length(pf.nform) >= length(public.normalize_text(e2.word))
        and levenshtein(left(pf.nform, greatest(length(public.normalize_text(e2.word)), 1)),
                        public.normalize_text(e2.word)) <= 2)          as fits_sib
from pf
     join public.kashubian_entry e  on e.id  = pf.entry_id
     join public.meaning m          on m.entry_id = e.id
     join public.meaning m2         on m2.sense_id = m.sense_id and m2.entry_id <> e.id
     join public.kashubian_entry e2 on e2.id = m2.entry_id;

create temp table cand as
select host, slot, form, sibling,
       bool_or(n = 1 and fits_host)  as p1_host,
       bool_or(n = 2 and fits_host)  as p2_host,
       bool_or(n = 1 and fits_sib)   as p1_sib,
       bool_or(n = 2 and fits_sib)   as p2_sib
from fit
group by 1, 2, 3, 4
having count(distinct n) = 2;

create temp table moves as
select distinct on (host, slot, form)
       c.host, c.slot, c.form, c.sibling,
       case when c.p1_host and c.p2_sib then 1 else 2 end as host_part_n,
       case when c.p1_host and c.p2_sib then 2 else 1 end as sib_part_n
from cand c
where ((c.p1_host and c.p2_sib) or (c.p2_host and c.p1_sib))
  -- the sibling must not already state that form of its own
  and not exists (select 1 from public.word_form wf
                  where wf.kashubian_entry_id = c.sibling and wf.slot = c.slot)
  -- and the slot must be a form of the sibling's part of speech (V1_0_14's vocabulary)
  and exists (select 1 from public.form_slot_paradigm fsp
              join public.paradigm_sub_type pst on pst.paradigm = fsp.paradigm
              join public.kashubian_entry e2 on e2.id = c.sibling
              where fsp.slot = c.slot and pst.sub_type = e2.part_of_speech_sub_type)
order by host, slot, form, sibling;

-- drop anything ambiguous: a second fitting sibling, or one sibling slot wanted by two hosts
delete from moves m
where exists (select 1 from cand c
              where c.host = m.host and c.slot = m.slot and c.form = m.form
                and c.sibling <> m.sibling
                and ((c.p1_host and c.p2_sib) or (c.p2_host and c.p1_sib)));
delete from moves m
where exists (select 1 from moves m2
              where m2.sibling = m.sibling and m2.slot = m.slot
                and (m2.host, m2.form) > (m.host, m.form));

-- ---------------------------------------------------------------------------
-- 3. the moves
-- ---------------------------------------------------------------------------
insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
select m.sibling, m.slot, p.part, p.nform
from moves m
     join pf p on p.entry_id = m.host and p.slot = m.slot and p.form = m.form
             and p.n = m.sib_part_n;

update public.word_form wf
set form = p.part, normalized_form = p.nform
from moves m
     join pf p on p.entry_id = m.host and p.slot = m.slot and p.form = m.form
             and p.n = m.host_part_n
where wf.kashubian_entry_id = m.host and wf.slot = m.slot;

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $$
declare
    b            p29_before%rowtype;
    moved        bigint;
    now_packed   bigint;
begin
    select * into b from p29_before;
    select count(*) into moved from moves;
    select count(*) into now_packed from public.word_form
      where slot <> 'word' and form like '%/%';

    if now_packed <> b.packed_rows - moved then
        raise exception '% packed rows left but % of % were scheduled to unpack',
            now_packed, moved, b.packed_rows;
    end if;
    if exists (select 1 from public.word_form
               where slot <> 'word' and normalized_form like '%/%') then
        raise exception 'a normalized_form still holds a separator';
    end if;
    if (select count(*) from public.word_form) <> b.form_rows + moved then
        raise exception 'form rows moved that the moves table does not account for';
    end if;
    if (select count(*) from public.kashubian_entry) <> b.articles
       or (select count(*) from public.sense) <> b.senses
       or (select count(*) from public.meaning) <> b.links then
        raise exception 'this file touched articles, senses or links — it only moves form rows';
    end if;

    raise notice 'packed inflected forms: % rows measured, % moved to the article of their word '
                 '(completing % paradigms of % articles), % stayed: their parts are both forms of '
                 'the host word — true same-slot variants that the model vocabulary (V1_0_14/23) '
                 'has no field for yet — or the fit was ambiguous (% ambiguous fits measured)',
        b.packed_rows, moved,
        (select count(distinct sibling) from moves),
        (select count(distinct host) from moves),
        now_packed,
        (select count(*) from cand c
          where exists (select 1 from cand c2
                        where c2.host = c.host and c2.slot = c.slot and c2.form = c.form
                          and c2.sibling <> c.sibling
                          and ((c2.p1_host and c2.p2_sib) or (c2.p2_host and c2.p1_sib)))
            and ((c.p1_host and c.p2_sib) or (c.p2_host and c.p1_sib)));
end
$$;

drop table p29_before;
drop table pf;
drop table fit;
drop table cand;
drop table moves;
