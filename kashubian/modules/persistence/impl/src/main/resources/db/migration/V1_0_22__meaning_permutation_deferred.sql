-- A save may permute an entry's senses — D8 pairs payload positions with the stored links at
-- those positions, and P4 kept the link rows themselves (`the link itself is the row it was`).
-- Updating each link in place means the transaction passes through states where two links of one
-- entry temporarily name the same sense: swapping meanings 1. and 2. is a two-cycle, and the
-- immediate unique check refuses it (`duplicate key value violates unique constraint
-- "meaning_entry_id_sense_id_unique_index"`, Detail: Key (entry_id, sense_id)=(1, 3) already
-- exists — measured 2026-12-30 when the P5 read-model spec relinked an entry's three senses).
-- The contract is about the saved state, not about the middle of writing it: the check moves to
-- commit time, where no two links of one entry name one sense.

drop index public.meaning_entry_id_sense_id_unique_index;

alter table public.meaning
    add constraint meaning_entry_id_sense_id_unique
    unique (entry_id, sense_id) deferrable initially deferred;

-- loudness: the constraint the table now carries is the deferred one — the same columns, the same
-- promise, checked at commit. A `create unique index` cannot be deferred, so the promise now
-- belongs to a constraint, and that is exactly what is verified.
do $$
declare
    deferred boolean;
begin
    select condeferrable and convalidated into deferred
    from pg_constraint
    where conrelid = 'public.meaning'::regclass
      and conname = 'meaning_entry_id_sense_id_unique';
    if deferred is null then
        raise exception 'meaning has no meaning_entry_id_sense_id_unique constraint at all';
    end if;
    if not deferred then
        raise exception 'meaning_entry_id_sense_id_unique is not deferrable; a save that swaps '
                        'two of an entry''s senses would still be refused';
    end if;
end $$;
