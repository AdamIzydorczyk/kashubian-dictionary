-- the stored keys, the bounded numbers and the half-asked rules are guarded (audit 2026-12-31,
-- domain hardening). Each guard below is measured against the corpus in its loudness block before
-- it stands: what the corpus already satisfies becomes a constraint; what it does not is left to
-- the data-repair pipeline (D9/D10) and recorded here rather than enforced silently wrong.
--
-- What is guarded:
--   * the derived search columns: `normalized_word`, `normalized_text`, `normalized_form` are
--     written by the application and re-derived by migrations, and until now nothing said they
--     must equal `normalize_text()` of their source — drift was measured at zero, so this
--     constraint is a promise kept, not a repair. (Ship the build whose `normalize()` matches
--     V1_0_43 before applying this file; the constraint refuses the difference otherwise.)
--   * the numbers: a `meaning.position` and a `homograph_number` below 1 index into nothing; an
--     entry that is its own base and a sense that is its own hypernym make the hierarchy walk
--     turn in place; an entry pointing "see also" at itself says nothing.
--   * a word, a form, blank: `kashubian_entry.word` and `word_form.form` must carry a character.
--   * definitions both ways: `sense` is checked for a definition when it is inserted, and nothing
--     ever asked when its last definition row was deleted or blanked. The same deferred check now
--     covers `localized_text`, and the check refuses a whitespace-only definition. The pair
--     guards around entries and meanings now lock the row they ask about — under READ COMMITTED
--     two sessions deleting the last two meanings of one entry used to each see the other's row
--     still standing, and both committed. (The delete-side guards also stop returning `NEW` from
--     an ON DELETE trigger, which is NULL: harmless in an AFTER trigger, a silent mass-deletion
--     canceller in a BEFORE one.)
--   * the literary-text columns: `quote`, `proverb`, `example` and `idiom` are quotations and
--     sentences, and a 150-character cap is a truncation waiting to happen; widening moves no
--     bytes. Their blank rows (776 examples, 139 quotes, 202 proverbs, 57 idioms, plus 48 188
--     blank note rows) are real noise, but noise for the repair pipeline to review, not a
--     constraint to invent failures over — no non-blank constraint lands here.
--   * what the schema no longer uses: the `base` composite type (superseded by
--     `entry_hierarchy_element`) and `meaning_hierarchy_element` (renamed to
--     `sense_hierarchy_element` by V1_0_46) are dropped.
--   * the remaining trigger functions name their tables unqualified; every one of them gets
--     `set search_path = public, pg_catalog`, so a pooled connection that empties the path cannot
--     resolve a name somewhere else.
--   * `sound_file.id` had no sequence to come from; it gets the one the other tables have.

-- ---------------------------------------------------------------------------
-- 1. the derived search keys must equal the rule that derives them
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    select count(*) into bad from public.kashubian_entry
     where normalized_word is distinct from normalize_text(word);
    if bad <> 0 then raise exception 'V1_0_47: % entry keys drift from normalize_text(): apply V1_0_43 and the build that writes the new rule first', bad; end if;
    select count(*) into bad from public.translation
     where normalized_text is distinct from normalize_text(text);
    if bad <> 0 then raise exception 'V1_0_47: % translation keys drift from normalize_text(): apply V1_0_43 and the build that writes the new rule first', bad; end if;
    select count(*) into bad from public.word_form
     where normalized_form is distinct from normalize_text(form);
    if bad <> 0 then raise exception 'V1_0_47: % word-form keys drift from normalize_text(): apply V1_0_43 and the build that writes the new rule first', bad; end if;
end $$;

alter table public.kashubian_entry
    add constraint ck_kashubian_entry_normalized_word
    check (normalized_word = public.normalize_text(word));
alter table public.translation
    add constraint ck_translation_normalized_text
    check (normalized_text = public.normalize_text(text));
alter table public.word_form
    add constraint ck_word_form_normalized_form
    check (normalized_form = public.normalize_text(form));

-- ---------------------------------------------------------------------------
-- 2. numbers that index into something, and edges that must not point at themselves
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    select count(*) into bad from public.meaning where "position" < 1;
    if bad <> 0 then raise exception 'V1_0_47: % meaning positions are below 1: the corpus needs a renumber pass before this guard', bad; end if;
    select count(*) into bad from public.kashubian_entry where homograph_number < 1;
    if bad <> 0 then raise exception 'V1_0_47: % homograph numbers are below 1', bad; end if;
    select count(*) into bad from public.kashubian_entry where base_id = id;
    if bad <> 0 then raise exception 'V1_0_47: % entries are their own base', bad; end if;
    select count(*) into bad from public.sense where hyperonym_id = id;
    if bad <> 0 then raise exception 'V1_0_47: % senses are their own hypernym', bad; end if;
    select count(*) into bad from public.other where kashubian_entry_id = other_id;
    if bad <> 0 then raise exception 'V1_0_47: % entries see also themselves', bad; end if;
end $$;

alter table public.meaning
    add constraint ck_meaning_position_positive check ("position" >= 1);
alter table public.kashubian_entry
    add constraint ck_kashubian_entry_homograph_positive check (homograph_number >= 1),
    add constraint ck_kashubian_entry_no_self_base check (base_id is null or base_id <> id);
alter table public.sense
    add constraint ck_sense_no_self_hyperonym check (hyperonym_id is null or hyperonym_id <> id);
alter table public.other
    add constraint ck_other_ends_are_different check (kashubian_entry_id <> other_id);

-- ---------------------------------------------------------------------------
-- 3. a word or a form that carries nothing is not a word or a form
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    select count(*) into bad from public.kashubian_entry where btrim(word) = '';
    if bad <> 0 then raise exception 'V1_0_47: % headwords are blank', bad; end if;
    select count(*) into bad from public.word_form where btrim(form) = '';
    if bad <> 0 then raise exception 'V1_0_47: % word forms are blank', bad; end if;
end $$;

alter table public.kashubian_entry
    add constraint ck_kashubian_entry_word_non_blank check (btrim(word) <> '');
alter table public.word_form
    add constraint ck_word_form_form_non_blank check (btrim(form) <> '');

-- ---------------------------------------------------------------------------
-- 4. definitions are asked for from both sides, and blank no longer answers
-- ---------------------------------------------------------------------------
create or replace function public.validate_on_sense_has_definition() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
declare
    v_sense_id bigint;
begin
    -- TG_OP answers in upper case, and the trigger's own table says which record holds the
    -- sense: a single expression over both records cannot be written, because the missing
    -- side of the operation is an unassigned record, not a row of nulls
    if tg_table_name = 'sense' then
        v_sense_id := new.id;
    elsif tg_op = 'DELETE' then
        v_sense_id := old.owner_id;
    else
        v_sense_id := new.owner_id;
    end if;

    if tg_table_name = 'localized_text' then
        if (tg_op = 'DELETE' and (old.owner_table <> 'sense' or old.field <> 'definition'))
           or (tg_op <> 'DELETE' and (new.owner_table <> 'sense' or new.field <> 'definition')) then
            return coalesce(new, old);
        end if;
    end if;

    -- the lock makes the two sessions that each delete one of a sense's last two definitions
    -- queue: the second one's exists-check then sees the first one's answer gone
    perform 1 from public.sense s where s.id = v_sense_id for update;

    if found and not exists (
        select 1 from public.localized_text lt
        where lt.owner_table = 'sense'
          and lt.owner_id = v_sense_id
          and lt.field = 'definition'
          and btrim(lt.content) <> ''
    ) then
        raise exception 'sense % must have a definition in at least one language', v_sense_id;
    end if;

    return coalesce(new, old);
end;
$$;

drop trigger if exists validate_sense_definition_through_localized_text on public.localized_text;
create constraint trigger validate_sense_definition_through_localized_text
    after insert or update or delete on public.localized_text
    deferrable initially deferred
    for each row execute function public.validate_on_sense_has_definition();

-- the guard asked for real: a sense is given a definition, the definition is taken away, and the
-- deferred check is called out by name — it must answer. the exception rolls the block's own
-- insert back, so the test leaves nothing behind
do $$
declare s bigint := -1;
begin
    -- ids below zero, not the sequences: these rows are a measurement, not data, and a schema
    -- built for the first time (CI, a spec's Testcontainers database) must reach its first real
    -- insert with its sequences at their start. no real row is ever below zero
    insert into public.sense (id) values (s) returning id into s;
    insert into public.localized_text (id, owner_table, owner_id, field, language, content)
    values (-2, 'sense', s, 'definition', 'pl', 'V1_0_47 test definicja');
    delete from public.localized_text where owner_table = 'sense' and owner_id = s and field = 'definition';
    execute 'set constraints validate_sense_definition_through_localized_text immediate';
    raise exception 'V1_0_47: the definition guard stayed silent when the last definition was removed';
exception
    when raise_exception then
        if sqlerrm like 'sense %must have a definition%' then
            null; -- the guard answered
        else
            raise;
        end if;
end $$;

-- ---------------------------------------------------------------------------
-- 5. the entry/meaning pair guards: locked, and returning the row of their own operation
-- ---------------------------------------------------------------------------
create or replace function public.validate_on_meaning_delete_at_least_one_meaning_related() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
begin
    perform 1 from public.kashubian_entry ke where ke.id = old.entry_id for update;

    if found and not exists (
        select 1 from public.meaning m where m.entry_id = old.entry_id
    ) then
        raise exception 'entry must have at least one meaning';
    end if;

    return old;
end;
$$;

create or replace function public.validate_on_entry_insert_at_least_one_meaning_related() returns trigger
language plpgsql
set search_path = public, pg_catalog
as $$
begin
    perform 1 from public.kashubian_entry ke where ke.id = new.id for update;

    if found and not exists (
        select 1 from public.meaning m where m.entry_id = new.id
    ) then
        raise exception 'entry must have at least one meaning';
    end if;

    return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 6. quotations keep their length
-- ---------------------------------------------------------------------------
alter table public.quote   alter column quote   type text;
alter table public.proverb alter column proverb type text;
alter table public.example alter column example type text;
alter table public.idiom   alter column idiom   type text;

-- ---------------------------------------------------------------------------
-- 7. what is no longer used, and the sequence one table never got
-- ---------------------------------------------------------------------------
drop type if exists public.base;
drop type if exists public.meaning_hierarchy_element;

create sequence if not exists public.sound_file_id_sequence start with 1 increment by 1 cache 1;
alter table public.sound_file alter column id set default nextval('public.sound_file_id_sequence');
alter sequence public.sound_file_id_sequence owned by public.sound_file.id;

-- ---------------------------------------------------------------------------
-- 8. every remaining function resolves its names in one place
-- ---------------------------------------------------------------------------
alter function public.clear_kashubian_entry_base_id()          set search_path = public, pg_catalog;
alter function public.clear_sense_hyperonym_id()               set search_path = public, pg_catalog;
alter function public.delete_localized_text_of()               set search_path = public, pg_catalog;
alter function public.delete_sense_without_meanings()          set search_path = public, pg_catalog;
alter function public.word_form_slot_matches_entry_sub_type()  set search_path = public, pg_catalog;

-- ---------------------------------------------------------------------------
-- 9. the loudness block: every guard stands, and the corpus is inside all of them
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    select count(*) into bad from pg_constraint
     where connamespace = 'public'::regnamespace
       and conname in ('ck_kashubian_entry_normalized_word', 'ck_translation_normalized_text',
                       'ck_word_form_normalized_form', 'ck_meaning_position_positive',
                       'ck_kashubian_entry_homograph_positive', 'ck_kashubian_entry_no_self_base',
                       'ck_sense_no_self_hyperonym', 'ck_other_ends_are_different',
                       'ck_kashubian_entry_word_non_blank', 'ck_word_form_form_non_blank');
    if bad <> 10 then raise exception 'V1_0_47: only % of the 10 guards are in place', bad; end if;

    -- the definition-from-both-sides rule, asked of the current corpus, is answered
    select count(*) into bad from public.sense s
     where not exists (select 1 from public.localized_text lt
                        where lt.owner_table = 'sense' and lt.owner_id = s.id
                          and lt.field = 'definition' and btrim(lt.content) <> '');
    if bad <> 0 then raise exception 'V1_0_47: % senses have no non-blank definition', bad; end if;
    select count(*) into bad from public.kashubian_entry ke
     where not exists (select 1 from public.meaning m where m.entry_id = ke.id);
    if bad <> 0 then raise exception 'V1_0_47: % entries have no meaning', bad; end if;

    -- the types that were in the way are gone
    if exists (select 1 from pg_type where typname in ('base', 'meaning_hierarchy_element')
               and typnamespace = 'public'::regnamespace) then
        raise exception 'V1_0_47: a retired composite type survived';
    end if;
end $$;
