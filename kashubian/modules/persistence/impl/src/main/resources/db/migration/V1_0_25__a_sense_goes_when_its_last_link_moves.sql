-- a sense goes when the last link that meant it moves away (SENSE_PLAN.md D11, applied as P9)
--
-- A `sense` exists because entries mean it: the rows that say so are the `meaning` links, and the
-- schema already draws the consequence when a link is *deleted* —
-- `meaning_after_delete_unlink_sense` of `V1_0_18__sense.sql` removes the sense when its last link
-- goes. What it did not cover is the other way a link stops meaning a sense: moving it. An update
-- that sets `meaning.sense_id` to another sense leaves the one it came from with one fewer link, and
-- if that was its last, nothing means it any more — and it stays.
--
-- That was an unvisited path, not an open question: D7's fork was written for the shared case, where
-- the sense a link leaves has other links and must keep them ("the others keep their meaning"). A
-- sense only this entry meant is a different thing, and P9 makes moving such a link an ordinary
-- editor action rather than an odd one: D11's "did you mean one of these?" answers an editor with
-- the senses that already say what they just typed, and the point of offering them is to *link* one —
-- which is exactly a link moved off a sense nobody else means.
--
-- Measured before writing this file, over every copy of the corpus and the test schema:
--
--     `kas_prod`    44 759 senses, senses no entry means: 0
--     `kas_p3`      43 579 senses, senses no entry means: 0
--     `kas_merged`  43 664 senses, senses no entry means: 0
--     `kas_e2e`        100 senses, senses no entry means: 0
--
-- so this file deletes nothing anywhere today and is not a cleanup: it is the invariant, stated for
-- the act that also breaks it, before the editor starts using that act.
--
-- One rule and one function, not a second one: `delete_sense_without_meanings()` asks whether any
-- link still points at the sense and deletes it if none does, deferring to commit time so a
-- transaction that moves a link and writes a new sense in the same breath is judged on its final
-- state — the same reason the existing trigger is `initially deferred`, and why an editor's fork of a
-- shared sense cannot lose anything by this.
do $$
declare
    senses_before   bigint;
    links_before    bigint;
    entries_before  bigint;
    orphans_found   bigint;
    orphans_gone    bigint;
begin
    select count(*) into senses_before from public.sense;
    select count(*) into links_before from public.meaning;
    select count(*) into entries_before from public.kashubian_entry;
    select count(*) into orphans_found from public.sense s
        where not exists (select 1 from public.meaning m where m.sense_id = s.id);

    -- the same rule, applied once to what the rule has so far never reached
    delete from public.sense s
        where not exists (select 1 from public.meaning m where m.sense_id = s.id);
    get diagnostics orphans_gone = row_count;

    raise notice 'senses no entry means: % found, % deleted (their text rows and hyperonym edges go '
        'with them, by the triggers of V1_0_18)', orphans_found, orphans_gone;

    if (select count(*) from public.sense s
            where not exists (select 1 from public.meaning m where m.sense_id = s.id)) > 0 then
        raise exception 'a sense is still standing with no entry meaning it';
    end if;
    if (select count(*) from public.meaning) <> links_before then
        raise exception 'a meaning link went while senses were being unlinked: % before, % now',
            links_before, (select count(*) from public.meaning);
    end if;
    if (select count(*) from public.kashubian_entry) <> entries_before then
        raise exception 'an article went while senses were being unlinked';
    end if;
    if senses_before - orphans_gone <> (select count(*) from public.sense) then
        raise exception 'senses went that were not the unlinked ones: % before, % deleted, % now',
            senses_before, orphans_gone, (select count(*) from public.sense);
    end if;
end $$;

-- the update half of the rule the delete half already states
create constraint trigger meaning_after_update_unlink_sense after
update
    of "sense_id"
    on
    public.meaning initially deferred for each row execute procedure delete_sense_without_meanings();

-- and the pair of them is what an editor can now be told: linking one meaning instead of another
-- never leaves a meaning nobody means
do $$
begin
    -- `tgenabled` is not `O` for a constraint trigger: the database marks those `X` (fires on the
    -- data change) and `I` (fires on SET CONSTRAINTS), so the question here is only whether the
    -- rule is switched off
    if (select count(*) from pg_trigger
            where tgrelid = 'public.meaning'::regclass
                and tgname in ('meaning_after_delete_unlink_sense',
                               'meaning_after_update_unlink_sense')
                and tgenabled <> 'D') <> 2 then
        raise exception 'unlinking a sense is no longer the schema''s rule';
    end if;
    raise notice 'a link that moves now unlinks the sense it leaves, as a link that goes does';
end $$;
