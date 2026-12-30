-- a spelling variant becomes a form of the word (SENSE_PLAN.md D5, applied as P8)
--
-- `other` is the see-also table: an article pointing at another article worth reading. 46 of its
-- rows do not point at another word: they point at an article whose word normalizes to exactly the
-- same thing as the row's own article, and the note on such a row is the target headword written out
-- as prose (`żôden` → `żóden`, note `żóden`). That is the dictionary stating a spelling variant in
-- the only place it had. D5 moves the fact: a variant is a **form of the word**, so it belongs in
-- `word_form` under a slot the vocabulary names (`V1_0_23__variant_spelling_vocabulary.sql` is that
-- vocabulary), with `normalized_form` making the other spelling resolve to the article through the
-- index the inflected-form search already uses. One hop, one shape, no new mechanism — and the
-- editor gets a list it can actually edit.
--
-- Measured on `kas_p3` (the copy every P-phase number is quoted from; `kas_prod` and `kas_merged`
-- answer identically), and re-derived from the data and reported by the block in §4:
--
--     `other` rows whose two articles normalize the same                                    46
--     of those, the two articles spelled the same — a see-also between homographs          30  kept
--     of those, the two articles spelled differently — spelling variants                   16  moved
--     that is, pairs of articles                                            14 pairs / 28 articles
--     of those pairs, the author pointed both ways (no primary stated)                     2
--     articles this file gives variant rows                                                14
--     `localized_text` notes that go with the rows, every one the target headword          16
--     `other` rows before / after                                                  17 097 / 17 081
--
-- The 30 that stay are not variants: `bùten` (ADVERB) → `bùten` (PREPOSITION) is one spelling and
-- two words — the homograph pair HOMOGRAPH_PLAN.md numbers — and sending a reader to the other sense
-- of the same spelling is a see-also doing its job. §0's "46 link to an entry that already
-- normalizes the same" counted rows, not variants; D5 as written would have deleted a real see-also
-- 30 times over and written a variant row whose text is the host article's own word.
--
-- Which article states the other spelling (the host): the one the author pointed *at*.
-- `bielëc → see also bielec` reads as "this word is also spelled that one", so the article that was
-- pointed at is the one that gains the other spelling. Where two articles point at each other the
-- author stated no primary one, and the tie is broken the way V1_0_19 breaks it — more meanings
-- first, then the lower id, because an id is what a client and the event log hold.
--
-- Nothing about an article's own content is touched: no definition, translation, relation, sense or
-- link moves. The pairs HOMOGRAPH_PLAN.md listed in `../db/homograph-4-spelling-neighbours.csv`
-- (`grob`/`grób`, `pół`/`pôl`, `kąsk`/`kask`, …) are not moved either — the same decision as its F8:
-- whether such a pair is one lexeme with two spellings or two words is editorial, not mechanical.
-- What is different after this file is that an editor has a field to write down either answer; §5
-- counts those pairs so the number is not lost.
--
-- The one way this goes wrong silently is a name collision: if a `variation` blob already used
-- `variant` as a key, this file would give a meaning to data that was put there for another one.
-- Measured over these 35 147 articles: 0 blobs have that key, and the 37 top-level keys they do use
-- (`nounVariation`, `infinitive`, `superlative`, …) are all inflection. Checked below, because a
-- corpus copied later is not this corpus.

-- ---------------------------------------------------------------------------
-- 1. the state before, so §4 can say what moved and what did not
-- ---------------------------------------------------------------------------
create temp table p8_before as
select (select count(*) from public.other)                     as other_rows,
       (select count(*) from public.word_form)                 as form_rows,
       (select count(*) from public.kashubian_entry)           as articles,
       (select count(*) from public.meaning)                   as links,
       (select count(*) from public.sense)                     as senses,
       (select count(*) from public.localized_text)            as text_rows;

-- ---------------------------------------------------------------------------
-- 2. the rows that connect two articles of one word, and the pairs among them
-- ---------------------------------------------------------------------------
create temp table same_word_other as
select o.id                 as other_id,
       o.kashubian_entry_id as from_entry,
       o.other_id           as to_entry,
       a.word               as from_word,
       b.word               as to_word,
       a.normalized_word    as normalized_word
from public.other o
         join public.kashubian_entry a on a.id = o.kashubian_entry_id
         join public.kashubian_entry b on b.id = o.other_id
where a.normalized_word = b.normalized_word
  and a.id <> b.id;

-- two spellings of one word is a variant; one spelling with two articles is two words
create temp table spelling_variant as
select *
from same_word_other
where from_word <> to_word;

-- every article those rows take part in, how often it was pointed at, and how much it says
create temp table variant_article as
select distinct on (normalized_word, entry_id)
       e.normalized_word,
       e.entry_id,
       e.word,
       (select count(*)
        from spelling_variant v
        where v.to_entry = e.entry_id
          and v.normalized_word = e.normalized_word)  as times_pointed_at,
       (select count(*) from public.meaning m where m.entry_id = e.entry_id) as meanings
from (select normalized_word, from_entry as entry_id, from_word as word from spelling_variant
      union all
      select normalized_word, to_entry as entry_id, to_word as word from spelling_variant) e;

-- the host: the article that was pointed at; where the pointing is mutual, the article that says
-- more, and then the lower id
create temp table variant_host as
select normalized_word, entry_id as host_entry
from (select normalized_word,
             entry_id,
             row_number() over (partition by normalized_word
                                order by times_pointed_at desc, meanings desc, entry_id) as rn
      from variant_article) ranked
where rn = 1;

-- the other spellings of that host, first the one that says most, then by article
create temp table variant_spelling as
select h.host_entry,
       v.entry_id     as variant_entry,
       v.word         as variant_word,
       v.normalized_word,
       row_number() over (partition by h.host_entry
                          order by v.meanings desc, v.entry_id) as nth
from variant_host h
         join variant_article v
              on v.normalized_word = h.normalized_word and v.entry_id <> h.host_entry;

-- ---------------------------------------------------------------------------
-- 3. the facts, as form rows; then the prose that was stating them
-- ---------------------------------------------------------------------------
insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
select host_entry,
       case nth when 1 then 'variant.spelling'
                when 2 then 'variant.spellingSecond'
                else 'variant.spellingThird' end,
       variant_word,
       -- `normalized_word` is that word run through `shared.normalize()` already — V1_0_13's argument
       -- verbatim: reading a derived column is not implementing the rule a second time
       normalized_word
from variant_spelling
where nth <= 3;

-- The notes that go with them, counted where they still exist: `other_delete_localized_text_trigger`
-- takes the note row with the row, so the note that said the target headword in prose is gone with
-- the fact it was stating, and §4 asks whether that is exactly what happened.
create temp table p8_variant_notes as
select lt.id
from public.localized_text lt
where lt.owner_table = 'other'
  and lt.owner_id in (select other_id from spelling_variant);
delete from public.other
using spelling_variant v
where other.id = v.other_id;

-- ---------------------------------------------------------------------------
-- 4. loudness: what moved is what was measured, and nothing else moved
-- ---------------------------------------------------------------------------
do $$
declare
    before          p8_before%rowtype;
    other_rows      bigint;
    moved_rows      bigint;
    kept_rows       bigint;
    moved_notes     bigint;
    variant_rows    bigint;
    hosts           bigint;
    beyond_slots    bigint;
begin
    select * into before from p8_before;
    select count(*) into other_rows from public.other;
    select count(*) into moved_rows from spelling_variant;
    select count(*) into kept_rows from same_word_other where from_word = to_word;
    select count(*) into moved_notes from p8_variant_notes;
    select count(*) into variant_rows from public.word_form where slot like 'variant.%';
    select count(*) into hosts from variant_host;
    select count(*) into beyond_slots from variant_spelling where nth > 3;

    -- the name has to be free before it can mean something
    if variant_rows > (select count(*) from variant_spelling where nth <= 3) then
        raise exception 'a form row of the variant family existed before this file: % rows, % expected',
            variant_rows, (select count(*) from variant_spelling where nth <= 3);
    end if;
    if exists (select 1
               from information_schema.columns
               where table_schema = 'public' and table_name = 'kashubian_entry' and column_name = 'variation') then
        -- A nested block, not one `and`: plpgsql plans the whole condition, and a schema where
        -- V1_0_10 ran has no such column to parse (it moved the paradigm into rows and dropped it).
        -- A schema where it did not run — which is what the analysis copies here are — still has it,
        -- and there the question is real.
        if exists (select 1 from public.kashubian_entry where variation ? 'variant') then
            raise exception '% articles already use % as a key of their variation: that name is not '
                            'free',
                (select count(*) from public.kashubian_entry where variation ? 'variant'), 'variant';
        end if;
    end if;

    -- an article spelled more ways than the vocabulary names is a vocabulary gap, not a reason to
    -- drop data on the floor
    if beyond_slots > 0 then
        raise exception '% articles spell one word in more ways than the three slots the vocabulary '
                       'names: add the field to VariantSpellings and regenerate V1_0_23', beyond_slots;
    end if;

    -- what moved is what was measured
    if variant_rows <> (select count(*) from variant_spelling where nth <= 3) then
        raise exception '% variant form rows for % spellings found',
            variant_rows, (select count(*) from variant_spelling where nth <= 3);
    end if;
    if other_rows <> before.other_rows - moved_rows then
        raise exception '% other rows left, % were before and % were accounted for',
            other_rows, before.other_rows, moved_rows;
    end if;
    if exists (select 1
               from public.other o
                        join public.kashubian_entry a on a.id = o.kashubian_entry_id
                        join public.kashubian_entry b on b.id = o.other_id
               where a.normalized_word = b.normalized_word and a.id <> b.id and a.word <> b.word) then
        raise exception 'a spelling variant is still being said as a see-also';
    end if;

    -- nothing else moved: an article keeps its word, its meanings, its text
    if (select count(*) from public.kashubian_entry) <> before.articles
       or (select count(*) from public.meaning) <> before.links
       or (select count(*) from public.sense) <> before.senses then
        raise exception 'this file touched what an article means, which is not its job';
    end if;
    if (select count(*) from public.localized_text) <> before.text_rows - moved_notes then
        raise exception 'text rows went that no see-also row explains';
    end if;
    if exists (select 1 from public.kashubian_entry e
               where not exists (select 1 from public.meaning m where m.entry_id = e.id)) then
        raise exception 'an article lost its last meaning';
    end if;
    if exists (select 1
               from public.word_form wf
                        join public.kashubian_entry e on e.id = wf.kashubian_entry_id
               where wf.slot like 'variant.%' and wf.form = e.word) then
        raise exception 'an article was given its own spelling as a variant of itself';
    end if;
    if exists (select 1 from public.word_form wf where wf.slot like 'variant.%' and wf.normalized_form is null) then
        raise exception 'a variant row has no normalization, so the resolution edge is not there';
    end if;

    if moved_rows = 0 then
        raise notice 'spelling variants: none in this corpus; % see-alsos between homographs of one '
                     'spelling stay', kept_rows;
        return;
    end if;
    raise notice 'spelling variants: % see-also rows (% articles in % pairs) became % form rows on % '
                 'articles, and their % notes — every one of them the target headword — went with the '
                 'rows. % rows were see-alsos between homographs of one spelling and stay; % other '
                 'rows are left. The pairs are listed in ../db/spelling-variants-moved.csv',
        moved_rows,
        (select count(distinct entry_id) from variant_article),
        (select count(distinct normalized_word) from variant_host),
        variant_rows, hosts, moved_notes, kept_rows, other_rows;
end
$$;

-- ---------------------------------------------------------------------------
-- 5. the work this file does not decide, counted so the number is not lost. `normalize()` drops the
--    diacritics, so many pairs of articles are spelled differently and normalize to one string: some
--    are one lexeme with two spellings, some are two words entirely, and the normalized string alone
--    cannot tell those apart. HOMOGRAPH_PLAN.md flagged 14 such pairs as editorial (its F8) and this
--    file moves none of them; what it moves are the 16 an author had already written down as a
--    see-also. The rest belongs to the editor, and now the editor has a field to answer with.
-- ---------------------------------------------------------------------------
do $$
declare
    lookalikes bigint;
begin
    select count(*) into lookalikes
    from (select a.id
          from public.kashubian_entry a
                   join public.kashubian_entry b
                        on a.normalized_word = b.normalized_word and a.id < b.id and a.word <> b.word
          where not exists (select 1 from public.word_form wf
                            where wf.kashubian_entry_id in (a.id, b.id) and wf.slot like 'variant.%')) x;
    if lookalikes > 0 then
        raise notice '% pairs of articles are spelled differently and normalize to one string, and '
                     'nothing either of them says connects them: candidate material for the editor '
                     '(../db/homograph-4-spelling-neighbours.csv flagged 14 of them; D5 and this '
                     'phase are the field an answer would be written into), not a fact this file can '
                     'decide', lookalikes;
    end if;
end
$$;

drop table p8_before;
drop table p8_variant_notes;
drop table same_word_other;
drop table spelling_variant;
drop table variant_article;
drop table variant_host;
drop table variant_spelling;
