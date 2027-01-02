-- The owner reported (2027-01-02) that the reader list shows TWO WORDS where one word with two
-- meanings should be: the conjunction entry 61 is headworded „a”, the note entry 34878 „A”, and
-- the list folds a word's articles by the exact spelling. Asked which fix to rule, the owner ruled
-- not a data change but the mechanism itself: case-insensitive, „for all real pairs” (D69 of
-- TRANSLATION_PLAN.md; HOMOGRAPH_PLAN gains D10). The headword spellings stay exactly as the print
-- has them; what changes is what a word IS to the reader: a group of articles is the headword
-- string ignoring case, and every article of such a group is numbered together, densely from one.
--
-- Case is meaning-bearing for words — Arab (an Arabian) and arab (a breed) are different lexemes,
-- and 75 such pairs exist in the corpus — so the spelling in the data and on the card never folds;
-- only the GROUPING and the NUMBERING fold, because a reader who searches a word wants every
-- article of it, and a sense number is a fact about the word they searched, not about one
-- spelling of it. The reader of „a” now gets one row whose sense picker says: article 1 is „a”,
-- article 2 is „A”.
--
-- What must move with the rule, and does here, in one file:
--   * the numbers: 75 case-folded groups hold 151 articles that today number 1 and 1 inside one
--     group (each exact spelling numbered its own run). Every group is renumbered densely from 1:
--     the spelling whose first article was written earlier keeps its order and takes the lower
--     numbers, inside a spelling the existing order is kept. Measured: 75 rows change their
--     number, none of them a word. The conjunction 61 stays „a” number 1; the note 34878 becomes
--     „A” number 2 — the order the owner's own „a (2)” phrasing already assumed.
--   * the guard: the unique index on (word, homograph_number) is what a numbering race falls into
--     (D4, D7). Under D10 two articles of one case-folded group may share an exact spelling's
--     number space without sharing that spelling, so the honest guard is (lower(word),
--     homograph_number). A plain index on (word) keeps the exact-word lookups indexed, exactly
--     as V1_0_17 kept them through the new index's leading column.
--   * the word of the day: find_word_of_the_day counts a word's articles with the same rule the
--     GraphQL read model uses, so the card's „(2/2)” tells the same story as the list. The
--     function is recreated exactly as V1_0_46 has it, only this one count case-folded.
--
-- No headword, word_form row, definition, answer, claim or attestation is touched: no count and
-- no same-definition class moves. The lemma = headword invariant (F3) is asserted to hold,
-- untouched, before and after.

-- ---------------------------------------------------------------------------
-- 0. the groups that are case-folded, as measured, and the numbers they get
-- ---------------------------------------------------------------------------

-- the case-folded groups: a lower(word) carrying more than one spelling (production: 75 of them,
-- 151 articles, never more than two spellings — asserted below when they are here)
create temp table v89_folded as
select lower(word) as group_word
    from public.kashubian_entry
    group by 1
    having count(distinct word) > 1;

create temp table p89_here as select count(*) as groups_here from v89_folded;

-- the order within a folded group (the loudness of a renumber is the order it chose): a spelling
-- sorts by its earliest article, so the word the corpus had first keeps the lower numbers; inside
-- one spelling the existing numbers already tell the editorial order and are kept
create temp table v89_spelling as
select lower(word) as group_word, word, min(id) as first_article
    from public.kashubian_entry
    group by 1, 2;

create temp table v89_renum as
select e.id, e.word, e.homograph_number as old_number,
    row_number() over (partition by lower(e.word)
        order by s.first_article, e.homograph_number, e.id)::smallint as new_number
    from public.kashubian_entry e
    join v89_spelling s on s.group_word = lower(e.word) and s.word = e.word
    where lower(e.word) in (select group_word from v89_folded);

-- a snapshot of every headword: this file moves numbers and nothing else — the assertion at the
-- end asks the snapshot, not a remembered number, what must not have changed
create temp table v89_before as
select id, word, normalized_word, homograph_number from public.kashubian_entry;

do $do$
declare c bigint; g bigint; p bigint;
begin
    -- a database without the corpus has no case-folded groups: unseeded schema, the production
    -- facts below stand down; the rules are asked of every database
    if (select groups_here from p89_here) = 0 then
        raise notice 'v89: no case-folded groups here — unseeded schema, nothing to renumber';
    else
        if (select groups_here from p89_here) <> 75 then
            raise exception 'v89: % case-folded groups are here, expected the measured 75', (select groups_here from p89_here);
        end if;
        select count(*) into c from v89_renum;
        if c <> 151 then raise exception 'v89: % articles stand in the case-folded groups, expected the measured 151', c; end if;
        select max(spellings) into c from (select count(distinct word) as spellings from public.kashubian_entry
            where lower(word) in (select group_word from v89_folded) group by lower(word)) x;
        if c <> 2 then raise exception 'v89: a case-folded group holds % spellings, the measured maximum is 2', c; end if;
        select count(*) into c from v89_renum where new_number <> old_number;
        if c <> 75 then raise exception 'v89: % articles would change number, expected the measured 75', c; end if;
        -- the pair the owner reported, as measured: conjunction 61 „a” 1, note 34878 „A” 1
        select count(*) into c from v89_renum where lower(word) = 'a'
            and ((word = 'a' and id = 61 and old_number = 1 and new_number = 1)
              or (word = 'A' and id = 34878 and old_number = 1 and new_number = 2));
        if c <> 2 then raise exception 'v89: the „a” pair is not the measured 1 and 1 becoming 1 and 2'; end if;
        -- and the class this kind of file never moves, asked before like always
        select count(*), coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2), 0) into g, p
            from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
                    from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
                   where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
                   group by 1, 2 having count(distinct lt.owner_id) >= 2) x;
        if g <> 202 or p <> 208 then raise exception 'v89: the same-definition class is not the measured 202 / 208 before the renumber'; end if;
    end if;

    -- the rule, of every database: a group of one spelling is already dense — that is D7 of
    -- HOMOGRAPH_PLAN.md and what the store's numbering has promised since V1_0_17
    select count(*) into c from (select lower(word) as group_word from public.kashubian_entry
        where lower(word) not in (select group_word from v89_folded)
        group by 1
        having min(homograph_number) <> 1 or max(homograph_number) <> count(*)
            or count(distinct homograph_number) <> count(*)) x;
    if c <> 0 then raise exception 'v89: % groups of one spelling are not dense from 1 — the numbering this file extends is not the measured one', c; end if;
    -- the lemma = headword invariant, untouched by this file, must be the measured one (F3)
    select count(*) into c from public.word_form wf join public.kashubian_entry e on e.id = wf.kashubian_entry_id
        where wf.slot = 'word' and wf.form is distinct from e.word;
    if c <> 0 then raise exception 'v89: % lemma rows already disagree with their headword', c; end if;
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the guard moves first, the numbers follow it, the lookups keep their index
-- ---------------------------------------------------------------------------
-- the old guard goes before the renumber: while a group's articles share a number they are all
-- here, and the new unique index below closes the window in the same transaction (V1_0_17 moved
-- its index exactly this way)
drop index if exists public.kashubian_entry_word_homograph_number_unique_index;

update public.kashubian_entry e
    set homograph_number = r.new_number
    from v89_renum r
    where e.id = r.id and e.homograph_number <> r.new_number;

-- the exact-word lookups keep an index (notExistsEntriesByWord's WORD.eq and the search paths),
-- as V1_0_17 kept them through its index's leading column
create index kashubian_entry_word_index on public.kashubian_entry (word);

-- the honest guard of D10: one number per (word, sense) whatever the spelling's case. This
-- statement is also the assertion that the renumber was dense — a group numbered twice on one
-- number cannot be indexed
create unique index kashubian_entry_lower_word_homograph_number_unique_index
    on public.kashubian_entry (lower(word), homograph_number);

-- ---------------------------------------------------------------------------
-- 2. the word of the day counts a word the way the list now counts it (D10)
-- ---------------------------------------------------------------------------
create or replace function public.find_word_of_the_day(seed double precision) returns refcursor
language plpgsql
set search_path = public, pg_catalog
as $$ declare random_result refcursor;
begin
    -- setseed answers outside [-1, 1] with an error: a caller that strayed the range meets a
    -- clamped day, not a failed page
    perform setseed(case when seed is null or seed < -1.0 then -1.0
                         when seed > 1.0 then 1.0
                         else seed end);

    open random_result for
    select
        random_word.id as id,
        random_word.word as word,
        random_word.homograph_number as homograph_number,
        (select count(*) from kashubian_entry k where lower(k.word) = lower(random_word.word)) as homograph_total,
        m.position as position,
        coalesce(localized_json('sense', m.sense_id, 'definition'), '{}'::jsonb) as definition
    from
        (
        select
            ke.id, ke.word, ke.homograph_number
        from
            kashubian_entry ke
        where
            ke.priority = true
        -- the offset walks an order, and without this one that order is the heap: two calls of
        -- one day's seed can answer different words once an update or a VACUUM has moved pages
        order by
            ke.id
        offset floor(random() * ( select count(*) from kashubian_entry where priority = true))
        limit 1 ) as random_word
    join meaning m on
        m.entry_id = random_word.id
    order by
        m.position;

    return random_result;
end;
$$;

-- ---------------------------------------------------------------------------
-- 3. loudness: the groups are numbered, the guard stands, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    -- no headword moved: this file owns numbers alone (the snapshot asks, per row)
    select count(*) into c from public.kashubian_entry e join v89_before b using (id)
        where e.word is distinct from b.word or e.normalized_word is distinct from b.normalized_word;
    if c <> 0 then raise exception 'v89: % headwords changed spelling — this file renumbers, it does not rename', c; end if;
    select count(*) into c from public.kashubian_entry e join v89_before b using (id)
        where e.homograph_number is distinct from b.homograph_number
          and e.id not in (select id from v89_renum where new_number <> old_number);
    if c <> 0 then raise exception 'v89: % articles changed number outside the measured renumber', c; end if;

    -- the rule, of every database: every case-folded group is dense from 1 — this is what the
    -- unique index above cannot let be false, said in words too
    select count(*) into c from (select lower(word) as group_word from public.kashubian_entry
        group by 1
        having min(homograph_number) <> 1 or max(homograph_number) <> count(*)
            or count(distinct homograph_number) <> count(*)) x;
    if c <> 0 then raise exception 'v89: % case-folded groups are not dense from 1 after the renumber', c; end if;

    -- the guards: the new one stands, the old one is gone, the lemma invariant is untouched
    if to_regclass('public.kashubian_entry_lower_word_homograph_number_unique_index') is null then
        raise exception 'v89: the case-folded guard index is not there';
    end if;
    if to_regclass('public.kashubian_entry_word_homograph_number_unique_index') is not null then
        raise exception 'v89: the exact-spelling guard index still stands';
    end if;
    if to_regclass('public.kashubian_entry_word_index') is null then
        raise exception 'v89: the exact-word lookups lost their index';
    end if;
    select count(*) into c from public.word_form wf join public.kashubian_entry e on e.id = wf.kashubian_entry_id
        where wf.slot = 'word' and wf.form is distinct from e.word;
    if c <> 0 then raise exception 'v89: % lemma rows disagree with their headword after the renumber', c; end if;

    if (select groups_here from p89_here) > 0 then
        -- the reported pair, as ruled: „a” is the conjunction number 1, „A” the note number 2
        select count(*) into c from public.kashubian_entry where id = 61 and word = 'a' and homograph_number = 1;
        if c <> 1 then raise exception 'v89: the conjunction „a” lost its number 1'; end if;
        select count(*) into c from public.kashubian_entry where id = 34878 and word = 'A' and homograph_number = 2;
        if c <> 1 then raise exception 'v89: the note „A” did not become number 2 of the word „a”'; end if;
        select count(*) into c from (select id from public.kashubian_entry where word = 'a'
            union all select id from public.kashubian_entry where word = 'A') x;
        if c <> 2 then raise exception 'v89: the word „a” holds % articles, expected the ruled pair', c; end if;
        -- and nothing of the corpus itself was touched
        select count(*) into c from public.sense; if c <> 44032 then raise exception 'v89: % senses', c; end if;
        select count(*) into c from public.meaning; if c <> 46257 then raise exception 'v89: % meaning rows', c; end if;
        select count(*) into c from public.translation; if c <> 184462 then raise exception 'v89: % answer rows', c; end if;
        select count(*) into c from public.localized_text; if c <> 121212 then raise exception 'v89: % text rows', c; end if;
        select count(*) into c from public.kashubian_entry; if c <> 35950 then raise exception 'v89: % articles', c; end if;
        select count(*) into c from public.word_form; if c <> 238777 then raise exception 'v89: % word-form rows', c; end if;
        select count(*), coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2), 0) into g, p
            from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
                    from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
                   where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
                   group by 1, 2 having count(distinct lt.owner_id) >= 2) x;
        if g <> 202 or p <> 208 then raise exception 'v89: the same-definition class moved — this file touches no definition'; end if;
    end if;
    raise notice 'v89: applied and verified: the homograph group is the word ignoring case (D10), every case-folded group numbers densely from one, „a” is the ruled pair (conjunction 1, note 2), the guard is (lower(word), homograph_number), headwords and counts unmoved';
end
$do$;
