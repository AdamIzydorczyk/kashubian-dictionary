-- the headword of every entry that already exists becomes a form row
--
-- The store writes this row from now on (`writeWordForms`, VARIATION_PLAN.md D6), but the entries in
-- a migrated database were written before it did, and the search the frontend runs is now
-- `wordForms.normalizedForm.BY_NORMALIZED` — one predicate over `word_form`, chosen precisely because
-- the criteria cannot OR a headword column with a joined table. Without these rows, upgrading would
-- mean the dictionary could find an entry by an inflected form and could no longer find it by its own
-- word, which is the opposite of what this phase is for.
--
-- This is plain SQL, not the Kotlin of `V1_0_10__Backfill_word_forms`, because no rule has to be
-- applied to get here: `normalized_word` is already that entry's word run through `shared.normalize()`
-- (`DraftNormalization`), so the row is the two columns this table has always had. Copying it in SQL
-- duplicates no normalization rule — reading a derived column is not the same as implementing it.
--
-- The `word` slot cannot collide with a form of the paradigm: no path declared by
-- `entry/out/values/*.kt` and none of the 460 the corpus fills is named `word`. `on conflict do
-- nothing` is here for the one case that could repeat a row — a database where an entry was rewritten
-- by the new store before this migration ran — and it keeps the statement safe to run twice.
insert into public.word_form (kashubian_entry_id, slot, form, normalized_form)
select
	id,
	'word',
	word,
	normalized_word
from
	public.kashubian_entry
on conflict (kashubian_entry_id, slot) do nothing;
