-- an antonym shows from both sides (audit 2026-12-31, `public.antonym` asymmetry).
--
-- An antonym is one relation between two senses, but the table stores it as two directed rows —
-- and only 10 of the 62 recorded pairs have both. The reader joins through `sense_id` alone, so 52
-- edges show on the page of the sense stored first and never on the page of the sense stored
-- second: `angel` answers "opposite of poor, shabby" while that sense's own page shows no
-- antonym at all. Whether a relation is visible depends on which half a botch of events happened
-- to record.
--
-- The repair closes the graph from both sides and keeps it closed: the triggers below insert the
-- mirror of any inserted edge and take the mirror away with a deleted one, so a pair is one
-- relation that answers from either side, and the admin flow of deleting an antonym from either
-- entry removes it from both. The pair stays directed rows: a single canonical row per pair
-- (`CHECK (sense_id < antonym_id)` + a unique index) would hide every relation from one of its
-- sides as long as reads join through `sense_id`, and it breaks the replay of the log, which
-- records pairs from whichever side its author was editing.
--
-- `antonym_sense_id_antonym_id_unique_index` already refuses the same directed pair twice; it is
-- unchanged. `V1_0_19` and the entry update flow replay through this table's triggers like any
-- writer: an event that inserts a pair the closure already made present meets a mirror that
-- already exists and stays put, and an event that deletes one half takes the other half with it —
-- the state after a replay is the state this file leaves.

-- ---------------------------------------------------------------------------
-- 1. close the graph: every recorded pair gets the direction it lacks
-- ---------------------------------------------------------------------------
create temp table v44_pairs as
select count(distinct least(a.sense_id, a.antonym_id) || '-' || greatest(a.sense_id, a.antonym_id)) as pairs
from public.antonym a;

insert into public.antonym (id, antonym_id, sense_id)
select nextval('public.antonym_id_sequence'), a.sense_id, a.antonym_id
from public.antonym a
where not exists (select 1 from public.antonym r
                   where r.sense_id = a.antonym_id and r.antonym_id = a.sense_id);

-- ---------------------------------------------------------------------------
-- 2. keep it closed: an edge always stands in both directions
-- ---------------------------------------------------------------------------
create or replace function public.antonym_keep_both_sides() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
begin
    if not exists (select 1 from public.antonym a
                    where a.sense_id = new.antonym_id and a.antonym_id = new.sense_id) then
        insert into public.antonym (id, antonym_id, sense_id)
        values (nextval('public.antonym_id_sequence'), new.sense_id, new.antonym_id);
    end if;
    return new;
end;
$$;

create or replace function public.antonym_drop_the_other_side() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
begin
    delete from public.antonym a
     where a.sense_id = old.antonym_id and a.antonym_id = old.sense_id;
    return old;
end;
$$;

drop trigger if exists antonym_keep_both_sides_trigger on public.antonym;
create trigger antonym_keep_both_sides_trigger
    after insert on public.antonym
    for each row execute function public.antonym_keep_both_sides();

drop trigger if exists antonym_drop_the_other_side_trigger on public.antonym;
create trigger antonym_drop_the_other_side_trigger
    after delete on public.antonym
    for each row execute function public.antonym_drop_the_other_side();

-- ---------------------------------------------------------------------------
-- 3. the loudness block: the graph is closed, and nothing else moved
-- ---------------------------------------------------------------------------
do $$
declare bad bigint; pairs bigint; total bigint; s_a bigint; s_b bigint; seq bigint; called boolean;
begin
    select count(*) into bad from public.antonym a
     where not exists (select 1 from public.antonym r
                        where r.sense_id = a.antonym_id and r.antonym_id = a.sense_id);
    if bad <> 0 then raise exception 'V1_0_44: % antonym edges still show from one side only', bad; end if;

    select v44_pairs.pairs into pairs from v44_pairs;
    select count(*) into total from public.antonym;
    if total <> 2 * pairs then
        raise exception 'V1_0_44: % antonym rows for % pairs: a closed graph is two rows per pair', total, pairs;
    end if;
    if pairs <> (select count(distinct least(a.sense_id, a.antonym_id) || '-' || greatest(a.sense_id, a.antonym_id))
                 from public.antonym a) then
        raise exception 'V1_0_44: the set of pairs changed: the closure adds directions, never relations';
    end if;

    -- the two triggers answer for new writes: insert one half, find two; delete one half, find none.
    -- two senses no edge touches make the test real without touching a recorded relation, and the
    -- pair is inserted and removed inside this same transaction — the net state is nothing.
    select min(id), max(id) into s_a, s_b from (
        select s.id from public.sense s
         where not exists (select 1 from public.antonym a
                            where a.sense_id = s.id or a.antonym_id = s.id)
         order by s.id limit 2) free;
    if s_a is null or s_a = s_b then
        -- a schema that holds no two senses no edge touches (CI, a spec's Testcontainers database)
        -- cannot be shown the round trip: the closure above is asserted on its own, and every real
        -- write still meets the triggers
        return;
    end if;

    select last_value, is_called into seq, called from public.antonym_id_sequence;
    insert into public.antonym (id, antonym_id, sense_id)
    values (nextval('public.antonym_id_sequence'), s_a, s_b);
    select count(*) into bad from public.antonym
     where (sense_id = s_b and antonym_id = s_a) or (sense_id = s_a and antonym_id = s_b);
    if bad <> 2 then raise exception 'V1_0_44: the insert trigger left % rows for a new pair', bad; end if;
    delete from public.antonym where sense_id = s_b and antonym_id = s_a;
    select count(*) into bad from public.antonym
     where (sense_id = s_b and antonym_id = s_a) or (sense_id = s_a and antonym_id = s_b);
    if bad <> 0 then raise exception 'V1_0_44: the delete trigger left % rows behind a removed pair', bad; end if;

    -- the round trip spent two ids of the sequence (one for its row, one for the mirror the
    -- trigger wrote). it was a measurement, not data: a schema built for the first time (CI, a
    -- spec's Testcontainers database) reaches its first real write with this sequence at the value
    -- this file found it at, and the measurement must not spend that id
    perform setval('public.antonym_id_sequence', seq, called);
end $$;
