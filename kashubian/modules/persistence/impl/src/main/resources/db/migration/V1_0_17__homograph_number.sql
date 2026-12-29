-- homographs: the sense numeral becomes data (HOMOGRAPH_PLAN.md P1)
--
-- Two entries may be spelled the same and mean different things. The unique index on `word` alone
-- forbade that, so the second sense was stored *inside the word*: `czë (1)`, `czë (2)` - 272 rows
-- of the production corpus carry such a suffix. This migration moves the numeral into
-- `homograph_number` and leaves `word` holding a headword exactly as spelled (D1). The group is the
-- exact `word` string, never the normalized form (D2: 526 of the 658 normalized collisions are
-- different words - `Arab` and `arab` are different lexemes).
--
-- The lookup is deliberately untouched. `shared.normalize()` already erases digits and punctuation,
-- so `czë (1)` and `czë` normalize to the same `cze`: the suffix only ever served the unique index
-- and the display string. That is why no `normalized_*` column is rewritten here, why
-- `word_form.normalized_form` keeps its value, and why `kashubian_entry_normalized_word_index`
-- (`text_pattern_ops`, V1_0_11) is not touched — the assertions at the end check exactly that.
-- Nothing links by the numeral (D6), so no reference moves with it.

alter table public.kashubian_entry
	add column homograph_number smallint not null default 1;

-- The old index goes *before* the data move, not after it: once `czë (1)` and `czë (2)` are
-- stripped, two rows share the bare word `czë` — that is what this migration is for — and an
-- index on `word` alone would refuse the update. The replacement index below closes the window.
-- The new index has `word` as its leading column, so `notExistsEntriesByWord`'s `WORD.eq(word)`
-- and every other exact-word lookup keep using an index; no extra index is added (P1.5).
drop index public.kashubian_entry_word_unique_index;

-- the entry count as it was, for the "unchanged" assertion at the end (the loudness list;
-- 35 147 is a fact about the production dump, not a rule for every database)
create temp table homograph_migration_entry_count as
	select count(*) as entries from public.kashubian_entry;

-- Take the numeral out of `word` and assign the number in one step (P1.2 and P1.3 — the two
-- lists of §5 are the same computation, and one statement is the only way a row's word and its
-- number move together):
--
--   base — the word with the ` ([0-9]+)` suffix cut off, exactly as ../db/homograph-*.csv list it;
--   sn   — the old suffix as a number, 0 for an entry that was never numbered;
--   an unnumbered entry sorts first of its group (sn 0 < any numeral), so it becomes sense 1 —
--   the ordering preserves what the data already shows, it does not decide which sense *ought* to
--   be first (P1.3; that is an editorial question this migration must not answer);
--   a group's members are numbered contiguously from 1 (P1.3, the 44 broken groups), and an entry
--   whose suffix had no sibling at all (the 30 noise suffixes, `Mrózk (2)`) is a group of one and
--   takes 1 — a lone word never shows a numeral;
--   groups already contiguous from 1 compute their own numbers back and are left alone.
with stripped as (
	select
		id,
		word,
		homograph_number,
		btrim(regexp_replace(word, '[[:space:]]*\([0-9]+\)$', '')) as base,
		coalesce((regexp_match(word, '\(([0-9]+)\)$'))[1]::int, 0) as sn
	from public.kashubian_entry
), numbered as (
	select
		id,
		base,
		case
			when count(*) over (partition by base) = 1 then 1
			else row_number() over (partition by base order by sn, id)
		end::smallint as new_number
	from stripped
)
update public.kashubian_entry e
	set word = n.base,
		homograph_number = n.new_number
	from numbered n
	where e.id = n.id
	  and (e.word is distinct from n.base or e.homograph_number <> n.new_number);

-- the lemma row of every moved headword moves with it (F3): `word` and the `word` slot of
-- `word_form` are one fact kept in two places by `WordFormRows.lemmaRow`, so they are corrected
-- in the same migration. `normalized_form` is NOT rewritten — `normalize()` already erased the
-- digits, so it holds the same value before and after, and the assertion below proves the
-- search path never saw the suffix in the first place.
update public.word_form wf
	set form = e.word
	from public.kashubian_entry e
	where wf.kashubian_entry_id = e.id
	  and wf.slot = 'word'
	  and wf.form is distinct from e.word;

-- one row per (word, sense): the numeral makes a headword unique again, with its sense number
-- instead of text baked into it (D1)
create unique index kashubian_entry_word_homograph_number_unique_index
	on public.kashubian_entry (word, homograph_number);

-- the day's word names its sense now (P3 of HOMOGRAPH_PLAN.md, F11): the card shows one entry,
-- and without the number and the count of senses it cannot tell the reader *which* one it picked.
-- Same shape as the finder's `homographTotal` — a correlated count over the same exact word (D2),
-- never a join that would multiply the row.
create or replace function public.find_word_of_the_day(seed float8) returns refcursor as $$ declare random_result refcursor;
begin
	perform setseed(seed);

open random_result for
select
	random_word.id as id,
	random_word.word as word,
	random_word.homograph_number as homograph_number,
	(select count(*) from kashubian_entry k where k.word = random_word.word) as homograph_total,
	coalesce(localized_json('meaning', m.id, 'definition'), '{}'::jsonb) as definition
from
	(
	select
		ke.id, ke.word, ke.homograph_number
	from
		kashubian_entry ke
	where
		ke.priority = true offset floor(random() * ( select count(*) from kashubian_entry where priority = true))
	limit 1 ) as random_word
join meaning m on
	m.kashubian_entry_id = random_word.id;

return random_result;
end;

$$ language plpgsql;

-- loudness (as always in a move): every claim this migration makes about its own result is
-- checked here, and any failure aborts the migration rather than leaving a half-moved corpus.
do $$
declare
	entries_before bigint;
	entries_after bigint;
	suffixed_rows bigint;
	empty_words bigint;
	broken_groups bigint;
	moved_lemmas bigint;
	disagreed_normalized bigint;
begin
	select entries into entries_before from homograph_migration_entry_count;
	select count(*) into entries_after from public.kashubian_entry;
	if entries_after <> entries_before then
		raise exception 'the homograph move changed the number of entries: was %, now %',
			entries_before, entries_after;
	end if;

	-- no headword carries a numeral any more (§4: that query returns zero rows on a migrated db)
	select count(*) into suffixed_rows from public.kashubian_entry where word ~ '\([0-9]+\)$';
	if suffixed_rows <> 0 then
		raise exception 'the homograph move left % headwords ending in a (n) suffix', suffixed_rows;
	end if;

	-- stripping cannot have left a word empty (`(2)` alone as a whole headword)
	select count(*) into empty_words from public.kashubian_entry where btrim(word) = '';
	if empty_words <> 0 then
		raise exception 'the homograph move left % entries with an empty headword', empty_words;
	end if;

	-- every same-word group numbers exactly 1..n — no gap, no duplicate, nothing starting above 1
	select count(*) into broken_groups from (
		select word
		from public.kashubian_entry
		group by word
		having min(homograph_number) <> 1
			or max(homograph_number) <> count(*)
			or count(distinct homograph_number) <> count(*)
	) broken;
	if broken_groups <> 0 then
		raise exception 'the homograph move left % same-word groups not numbered contiguously from 1',
			broken_groups;
	end if;

	-- the `word` slot of word_form is its entry's word, byte for byte (F3), and its normalized
	-- form still agrees with the entry's — the check that says no search path changed
	select
		count(*) filter (where wf.form is distinct from e.word),
		count(*) filter (where wf.normalized_form is distinct from e.normalized_word)
	into moved_lemmas, disagreed_normalized
	from public.word_form wf
	join public.kashubian_entry e on e.id = wf.kashubian_entry_id
	where wf.slot = 'word';
	if moved_lemmas <> 0 then
		raise exception 'the homograph move left % word_form lemma rows differing from their entry''s word',
			moved_lemmas;
	end if;
	if disagreed_normalized <> 0 then
		raise exception '% word_form lemma rows no longer match their entry''s normalized_word: '
				'the move touched what normalize() sees, which it must not',
			disagreed_normalized;
	end if;
end $$;

drop table homograph_migration_entry_count;
