-- the hierarchy functions walk once, answer in order, and always answer (audit 2026-12-31,
-- `find_*` defects). None of the four is wrong on the corpus as it stands — the base and hyperonym
-- graphs are acyclic and small — but all four are one bad edge away from wrong, and two are
-- already shaped wrong for the reader:
--
--   * `find_derivatives`/`find_hyponyms` walk with `UNION ALL` and no cycle guard: one day an
--     entry is made its own base, or a sense its own hypernym, and the call runs until the
--     session dies — `statement_timeout` is 0. `find_bases`/`find_hyperonyms` guard themselves by
--     de-duplicating (`UNION`), but pay for it by materializing the whole graph before asking
--     about one node, and they hand back the asked-for node as its own ancestor.
--   * none of them orders anything: the json array comes out in whatever plan order the walk
--     happened to take. `HyperonymSenseNotSkippingUpdatedEntryChain` reads the *first* element as
--     the direct hypernym — an order the function never promised.
--   * they answer SQL `NULL` when there is nothing to say, and their caller has to know that;
--     the answer for "no bases" is the empty array.
--   * the element `find_hyperonyms`/`find_hyponyms` emit is named `meaning_hierarchy_element`
--     with a `meaning_id` field, and every field of it is a sense: a name that has led every
--     reader of the API through the wrong table.
--
-- What this file changes: each walk starts at the asked-for id (never the whole graph), carries a
-- depth, stops at a cycle (`CYCLE`), and answers `[]` when there is nothing to answer. A sense's
-- representative entry is the entry that links it first — its lowest `meaning.position` — the same
-- reading the query layer already documents for sense labels. The element becomes
-- `sense_hierarchy_element` with a `sense_id` field; `meaning_id` is still emitted, equal to
-- `sense_id`, so a consumer written against the old key keeps reading while it is renamed.
-- `find_word_of_the_day` keeps its cursor contract exactly — only the pick gains an `ORDER BY`
-- before its `OFFSET`, because `OFFSET` without one walks the heap in whatever order the pages
-- happen to give, and the same day's seed would answer a different word after a VACUUM. Its seed
-- is clamped to the range `setseed` accepts instead of failing outside it.

-- ---------------------------------------------------------------------------
-- 1. the json reader, honest about empties and its own volatility
-- ---------------------------------------------------------------------------
create or replace function public.localized_json(owner_table_name text, owner_id_value bigint, field_name text)
returns jsonb
language sql stable strict parallel safe
set search_path = public, pg_catalog
as $$
    select coalesce(jsonb_object_agg(lt.language, lt.content), '{}'::jsonb)
    from public.localized_text lt
    where lt.owner_table = owner_table_name
      and lt.owner_id = owner_id_value
      and lt.field = field_name;
$$;

-- ---------------------------------------------------------------------------
-- 2. the element, named for what it holds
-- ---------------------------------------------------------------------------
create type public.sense_hierarchy_element as (
    sense_id   bigint,
    definition jsonb,
    entry_id   bigint,
    word       text,
    -- meaning_id: the key the API has always emitted; equal to sense_id, kept while readers move
    meaning_id bigint
);

-- ---------------------------------------------------------------------------
-- 3. the entry-side walks: safe, bounded, ordered, never NULL
--    (dropped and recreated: the parameters are renamed to say what they name,
--     and Postgres will not rename an input parameter in place)
-- ---------------------------------------------------------------------------
drop function if exists public.find_bases(bigint);
drop function if exists public.find_derivatives(bigint);

create or replace function public.find_bases(target_entry_id bigint)
returns jsonb
language sql stable strict parallel safe
set search_path = public, pg_catalog
as $$
    with recursive ancestors as (
        select ke.base_id as entry_id, base.word, 1 as depth
        from public.kashubian_entry ke
                 join public.kashubian_entry base on base.id = ke.base_id
        where ke.id = target_entry_id
        union all
        select ke.base_id, base.word, a.depth + 1
        from ancestors a
                 join public.kashubian_entry ke on ke.id = a.entry_id
                 join public.kashubian_entry base on base.id = ke.base_id
    ) cycle entry_id set is_cycle using path
    select coalesce(
        jsonb_agg(to_jsonb((a.entry_id, a.word)::public.entry_hierarchy_element) order by a.depth),
        '[]'::jsonb)
    from ancestors a
    where not a.is_cycle;
$$;

create or replace function public.find_derivatives(target_entry_id bigint)
returns jsonb
language sql stable strict parallel safe
set search_path = public, pg_catalog
as $$
    with recursive descendants as (
        select ke.id as entry_id, ke.word, 1 as depth
        from public.kashubian_entry ke
        where ke.base_id = target_entry_id
        union all
        select ke.id, ke.word, d.depth + 1
        from public.kashubian_entry ke
                 join descendants d on d.entry_id = ke.base_id
    ) cycle entry_id set is_cycle using path
    select coalesce(
        jsonb_agg(to_jsonb((d.entry_id, d.word)::public.entry_hierarchy_element)
                  order by d.depth, d.word, d.entry_id),
        '[]'::jsonb)
    from descendants d
    where not d.is_cycle;
$$;

-- ---------------------------------------------------------------------------
-- 4. the sense-side walks: the same, and labeled by the entry that owns the sense first
-- ---------------------------------------------------------------------------
drop function if exists public.find_hyperonyms(bigint);
drop function if exists public.find_hyponyms(bigint);

create or replace function public.find_hyperonyms(target_sense_id bigint)
returns jsonb
language sql stable strict parallel safe
set search_path = public, pg_catalog
as $$
    with recursive ancestors as (
        select s.hyperonym_id as sense_id, 1 as depth
        from public.sense s
        where s.id = target_sense_id
          and s.hyperonym_id is not null
        union all
        select s.hyperonym_id, a.depth + 1
        from ancestors a
                 join public.sense s on s.id = a.sense_id
        where s.hyperonym_id is not null
    ) cycle sense_id set is_cycle using path
    select coalesce(
        jsonb_agg(to_jsonb((
            a.sense_id,
            public.localized_json('sense', a.sense_id, 'definition'),
            rep.entry_id,
            rep.word,
            a.sense_id
        )::public.sense_hierarchy_element) order by a.depth),
        '[]'::jsonb)
    from ancestors a
             left join lateral (
        select m.entry_id, ke.word
        from public.meaning m
                 join public.kashubian_entry ke on ke.id = m.entry_id
        where m.sense_id = a.sense_id
        order by m."position", m.id
        limit 1
    ) rep on true
    where not a.is_cycle;
$$;

create or replace function public.find_hyponyms(target_sense_id bigint)
returns jsonb
language sql stable strict parallel safe
set search_path = public, pg_catalog
as $$
    with recursive descendants as (
        select s.id as sense_id, 1 as depth
        from public.sense s
        where s.hyperonym_id = target_sense_id
        union all
        select s.id, d.depth + 1
        from public.sense s
                 join descendants d on d.sense_id = s.hyperonym_id
    ) cycle sense_id set is_cycle using path
    select coalesce(
        jsonb_agg(to_jsonb((
            d.sense_id,
            public.localized_json('sense', d.sense_id, 'definition'),
            rep.entry_id,
            rep.word,
            d.sense_id
        )::public.sense_hierarchy_element) order by d.depth, rep.word, d.sense_id),
        '[]'::jsonb)
    from descendants d
             left join lateral (
        select m.entry_id, ke.word
        from public.meaning m
                 join public.kashubian_entry ke on ke.id = m.entry_id
        where m.sense_id = d.sense_id
        order by m."position", m.id
        limit 1
    ) rep on true
    where not d.is_cycle;
$$;

-- ---------------------------------------------------------------------------
-- 5. the word of the day: the same cursor, picked in a stable order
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
        (select count(*) from kashubian_entry k where k.word = random_word.word) as homograph_total,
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
-- 6. the loudness block
-- ---------------------------------------------------------------------------
do $$
declare
    no_base_entry bigint; no_child_entry bigint;
    no_hypernym_sense bigint; no_hyponym_sense bigint;
    s_child bigint; s_parent bigint;
    answer jsonb; first_element jsonb;
begin
    -- nothing to say answers as the empty array, in all four directions
    select min(ke.id) into no_base_entry from public.kashubian_entry ke where ke.base_id is null;
    select min(ke.id) into no_child_entry from public.kashubian_entry ke
     where not exists (select 1 from public.kashubian_entry c where c.base_id = ke.id);
    select min(s.id) into no_hypernym_sense from public.sense s where s.hyperonym_id is null;
    select min(s.id) into no_hyponym_sense from public.sense s
     where not exists (select 1 from public.sense c where c.hyperonym_id = s.id);
    if find_bases(no_base_entry) <> '[]' or find_derivatives(no_child_entry) <> '[]'
       or find_hyperonyms(no_hypernym_sense) <> '[]' or find_hyponyms(no_hyponym_sense) <> '[]' then
        raise exception 'V1_0_46: a walk with nothing to answer did not answer []';
    end if;

    -- a real edge: the walk starts at the direct relation, never at itself, and names the sense
    -- under both keys — sense_id now, meaning_id while readers move
    select s.id, s.hyperonym_id into s_child, s_parent
    from public.sense s where s.hyperonym_id is not null order by s.id limit 1;
    if s_child is not null then
        answer := find_hyperonyms(s_child);
        if jsonb_typeof(answer) <> 'array' or answer = '[]'::jsonb then
            raise exception 'V1_0_46: find_hyperonyms(%) did not answer an array for a sense with a hypernym', s_child;
        end if;
        first_element := answer -> 0;
        if (first_element ->> 'sense_id')::bigint <> s_parent
           or (first_element ->> 'meaning_id')::bigint <> s_parent then
            raise exception 'V1_0_46: find_hyperonyms(%) does not start at its direct hypernym %', s_child, s_parent;
        end if;
        if answer @> jsonb_build_array(jsonb_build_object('sense_id', s_child)) then
            raise exception 'V1_0_46: find_hyperonyms(%) answers the sense itself', s_child;
        end if;
        if not (first_element ? 'definition' and first_element ? 'entry_id' and first_element ? 'word') then
            raise exception 'V1_0_46: the element shape lost a field: %', first_element;
        end if;
    end if;

    -- a derivative walk that would have looped answers anyway: tested below, on a cycle made
    -- and removed inside this same transaction
end $$;

-- the cycle guard, on a cycle that really exists: two entries made bases of each other
do $$
declare a bigint := -1; b bigint := -2;
begin
    -- ids below zero, not the sequence: a schema built for the first time (CI, a spec's
    -- Testcontainers database) reaches this file with its sequences at their start, and these two
    -- rows are a measurement, not data — they must not spend the ids a fresh database hands to the
    -- first real insert. no real row is ever below zero, so nothing is collided with
    insert into public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type,
                                       word, normalized_word, created_at, created_by)
    values (a, false, 'NOUN', 'sg tantum', 'v46-a', 'v46a', now(), 'V1_0_46 loudness'),
           (b, false, 'NOUN', 'sg tantum', 'v46-b', 'v46b', now(), 'V1_0_46 loudness');
    update public.kashubian_entry set base_id = b where id = a;
    update public.kashubian_entry set base_id = a where id = b;
    -- an entry inside a base cycle: both walks answer, neither runs forever
    if jsonb_typeof(find_derivatives(a)) <> 'array' then
        raise exception 'V1_0_46: find_derivatives hung or broke on a cycle';
    end if;
    if jsonb_typeof(find_bases(a)) <> 'array' then
        raise exception 'V1_0_46: find_bases hung or broke on a cycle';
    end if;
    -- the entries leave again here: the deferred meaning check would (rightely) refuse to commit
    -- an entry that never had a meaning. the base edges go first — the entry-delete trigger that
    -- clears dangling bases cannot rewrite a row the same command is already deleting
    update public.kashubian_entry set base_id = null where id in (a, b);
    delete from public.kashubian_entry where id in (a, b);
end $$;
