-- changing an entry's type now checks the word forms it already has (audit 2026-12-31, one-sided
-- paradigm validation).
--
-- `trg_word_form_slot_matches_entry_sub_type` asks, when a word form is written, whether its slot
-- belongs to the paradigm of the entry's `part_of_speech_sub_type`. The question has two sides and
-- only one is asked: an entry that already holds forms can have its type changed freely, and its
-- forms stay — a feminine noun with a full feminine paradigm can be re-typed to masculine without
-- one word about the forms that are now forms of a type the entry does not have. The same
-- deferred check, asked of the other side, closes it: an update to `part_of_speech_sub_type` is
-- refused when a form already attached to the entry is not a form of the new type.
--
-- The predicate is the existing trigger's, unchanged — a slot is assignable when the new type's
-- paradigms contain it. Nothing about what a slot is changes here.

-- ---------------------------------------------------------------------------
-- 1. the other half of the existing rule
-- ---------------------------------------------------------------------------
create or replace function public.validate_entry_sub_type_update_against_word_forms() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
declare
    v_bad_slot text;
begin
    if new.part_of_speech_sub_type is distinct from old.part_of_speech_sub_type then
        select wf.slot
        into v_bad_slot
        from public.word_form wf
        where wf.kashubian_entry_id = new.id
          and not exists (
              select 1
              from public.form_slot_paradigm fsp
                       join public.paradigm_sub_type pst on pst.paradigm = fsp.paradigm
              where fsp.slot = wf.slot
                and pst.sub_type = new.part_of_speech_sub_type
          )
        limit 1;

        if v_bad_slot is not null then
            raise exception 'the form of slot % is not a form of a % entry', v_bad_slot,
                    new.part_of_speech_sub_type;
        end if;
    end if;

    return new;
end;
$$;

drop trigger if exists validate_update_entry_sub_type_word_forms_match on public.kashubian_entry;
create constraint trigger validate_update_entry_sub_type_word_forms_match
    after update of part_of_speech_sub_type on public.kashubian_entry
    deferrable initially deferred
    for each row execute function public.validate_entry_sub_type_update_against_word_forms();

-- ---------------------------------------------------------------------------
-- 2. the loudness block: the corpus as it stands answers the new question cleanly
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    -- every form in the corpus already belongs to its entry's type — the new trigger guards the
    -- future and moves nothing now
    select count(*) into bad
    from public.word_form wf
             join public.kashubian_entry e on e.id = wf.kashubian_entry_id
    where not exists (
        select 1
        from public.form_slot_paradigm fsp
                 join public.paradigm_sub_type pst on pst.paradigm = fsp.paradigm
        where fsp.slot = wf.slot
          and pst.sub_type = e.part_of_speech_sub_type
    );
    if bad <> 0 then
        raise exception 'V1_0_45: % word forms do not match their entry''s type today: '
                        'the corpus must be repaired before this guard can stand', bad;
    end if;
end $$;
