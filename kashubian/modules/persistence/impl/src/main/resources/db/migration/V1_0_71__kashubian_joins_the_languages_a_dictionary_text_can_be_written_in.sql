-- Q13 of the 2027-01-01 question batch (D47: csb localization opens in this run). A dictionary
-- text — a meaning's definition, a note about an entry, a relation, an example — may now be
-- written in Kashubian too. This is the dictionary explaining itself in its own language: the
-- same text a reader reads now in Polish prose, for a reader whose interface language is
-- Kashubian itself. Nothing is translated into Kashubian here and nothing is promised: the
-- content stays the owner's pipeline; this migration opens the shape only.
--
-- What stays closed: translation rows — answer WORDS. The entry word already is Kashubian, and
-- no source in the data policy defines a Kashubian answer to a Kashubian word (V1_0_8's note,
-- D4); translation_language_is_known keeps its four codes.
--
-- Measured 2027-01-02 against the 1.0.70 state: every one of the 121 233 localized_text rows
-- is 'pl' (max language length 2); the only database object naming the four codes is
-- chk_localized_text_language — no function, view or trigger names a language (pg_proc scanned,
-- zero matches), and the graph's per-language columns, the store's json and find_hyperonyms all
-- reach the rows generically, so none of them needs a change. uq_localized_text_owner_field_language
-- is untouched and keeps allowing exactly one Kashubian row per owner and field.
--
-- So this is a pure schema widening: no row is written, no count moves, every text row hashes
-- unchanged. The guards prove the shape instead: the before-state as measured, and after, that a
-- csb row is accepted (probed by id and removed again) while an unknown code is still refused.
-- The counts belong to the loaded corpus: a fresh chain database reaches this file with empty
-- text tables (the data is not in the chain, as in V1_0_70's skip), so there the shape is
-- widened and exercised and only the measured-count guards stand down.

-- ---------------------------------------------------------------------------
-- 0. the measured state
-- ---------------------------------------------------------------------------
create temp table v71_state (has_data boolean not null, texts bigint not null,
                             pl_rows bigint not null, answers bigint not null);
insert into v71_state (has_data, texts, pl_rows, answers)
values ((select count(*) > 0 from public.localized_text), 121233, 121233, 184549);

-- ---------------------------------------------------------------------------
-- 1. before: the widening is not there yet and the data is as measured
-- ---------------------------------------------------------------------------
do $do$
declare def text; maxlen int; c bigint;
begin
    select pg_get_constraintdef(oid) into def from pg_constraint
     where conname = 'chk_localized_text_language';
    if def is null then
        raise exception 'v71: no chk_localized_text_language here — the file expects the V1_0_8 state';
    end if;
    if def like '%csb%' then
        raise exception 'v71: csb is already an allowed text language — widened twice?';
    end if;

    select character_maximum_length into maxlen from information_schema.columns
     where table_schema = 'public' and table_name = 'localized_text' and column_name = 'language';
    if maxlen <> 2 then
        raise exception 'v71: localized_text.language is varchar(%), expected the measured varchar(2)', maxlen;
    end if;

    if not (select has_data from v71_state) then
        raise notice 'v71: empty chain database — the shape is widened and verified, the measured counts apply to the loaded corpus elsewhere';
        return;
    end if;

    select count(*) into c from public.localized_text
     where language not in ('pl', 'en', 'de', 'uk');
    if c <> 0 then
        raise exception 'v71: % text rows name a language outside the measured four', c;
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v71_state) then
        raise exception 'v71: % text rows, expected the measured %', c, (select texts from v71_state); end if;
    select count(*) into c from public.localized_text where language = 'pl';
    if c <> (select pl_rows from v71_state) then
        raise exception 'v71: % Polish text rows, expected the measured %', c, (select pl_rows from v71_state); end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v71_state) then
        raise exception 'v71: % answer rows, expected the measured % unchanged', c, (select answers from v71_state); end if;
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the widening
-- ---------------------------------------------------------------------------
alter table public.localized_text drop constraint chk_localized_text_language;
alter table public.localized_text alter column language type varchar(3);
alter table public.localized_text
    add constraint chk_localized_text_language
    check (language in ('pl', 'en', 'de', 'uk', 'csb'));

-- ---------------------------------------------------------------------------
-- 3. after: the shape exists, is exercised, and nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare def text; maxlen int; c bigint; probe_id bigint;
begin
    select pg_get_constraintdef(oid) into def from pg_constraint
     where conname = 'chk_localized_text_language';
    if def is null or def not like '%csb%' then
        raise exception 'v71: the rebuilt check does not name csb';
    end if;

    select character_maximum_length into maxlen from information_schema.columns
     where table_schema = 'public' and table_name = 'localized_text' and column_name = 'language';
    if maxlen <> 3 then
        raise exception 'v71: localized_text.language is varchar(%), expected the widened varchar(3)', maxlen;
    end if;

    -- the shape is exercised, not just declared: one Kashubian definition row, by an id above
    -- every present one (the ids are assigned outside, so this touches no sequence), removed
    -- again at once — and an unknown code still refused.
    select coalesce(max(id), 0) + 1 into probe_id from public.localized_text;
    insert into public.localized_text (id, owner_table, owner_id, field, language, content)
    values (probe_id, 'sense', 1, 'definition', 'csb', $d71$słowo$d71$);
    delete from public.localized_text where id = probe_id;

    begin
        insert into public.localized_text (id, owner_table, owner_id, field, language, content)
        values (probe_id + 1, 'sense', 1, 'definition', 'csx', $d71$not a language$d71$);
        raise exception 'v71: an unknown language code was accepted by the check';
    exception when check_violation then null;
    end;

    if not (select has_data from v71_state) then
        raise notice 'v71: applied and verified on an empty chain database: localized_text.language is varchar(3), the check now names pl/en/de/uk/csb, a csb row was accepted and removed, an unknown code stayed refused';
        return;
    end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v71_state) then
        raise exception 'v71: % text rows after the widening, expected the measured %', c, (select texts from v71_state); end if;
    select count(*) into c from public.localized_text where language = 'pl';
    if c <> (select pl_rows from v71_state) then
        raise exception 'v71: % Polish text rows after the widening, expected the measured %', c, (select pl_rows from v71_state); end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v71_state) then
        raise exception 'v71: % answer rows after the widening, expected the measured % unchanged', c, (select answers from v71_state); end if;

    raise notice 'v71: applied and verified: localized_text.language is varchar(3), the check now names pl/en/de/uk/csb, a csb row was accepted by id % and removed, an unknown code stayed refused, % text rows and % answer rows untouched',
        probe_id, (select texts from v71_state), (select answers from v71_state);
end
$do$;
