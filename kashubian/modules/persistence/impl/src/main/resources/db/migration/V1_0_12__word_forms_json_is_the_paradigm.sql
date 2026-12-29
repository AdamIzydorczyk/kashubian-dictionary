-- word_forms_json, once the headword became a form row too
--
-- `V1_0_10__Backfill_word_forms` moved the paradigm into rows; `V1_0_9` composed them back into the
-- one JSON value the GraphQL `variation` field answers with, and that field's shape is deliberately
-- unchanged until P4 retires it (D5, D7). P2 then added one more kind of row: the entry's own
-- headword, under the `word` slot, so that “which entry did the reader type” is one predicate over
-- `word_form` like any other form (D6).
--
-- A headword is not a form *of* the paradigm, though: it is the word the paradigm belongs to, and it
-- already has its own two columns and its own two fields in the read model. Composing it in would
-- make `variation` answer with a `word` key no client has ever seen — a contract change in a phase
-- that promises none. So the composition stays the paradigm: every form row except the headword's.
--
-- Skipping that one row is safe because no paradigm names a slot `word`: none of the 510 paths
-- declared by `entry/out/values/*.kt` is called that, and neither is any of the 460 the production
-- corpus fills, so nothing that used to be composed is now left out. P4 retires this function with
-- its last reader; the typed `wordForms` relation that replaces it reads rows, and there the headword
-- row is included on purpose (D3).
create or replace function public.word_forms_json(entry_id_value bigint) returns jsonb as $$
with leaf as (
	select
		split_part(slot, '.', 1) as parent_key,
		nullif(split_part(slot, '.', 2), '') as child_key,
		form
	from
		public.word_form
	where
		kashubian_entry_id = entry_id_value
		and slot <> 'word'
),
parts as (
	select
		parent_key,
		jsonb_object_agg(child_key, form) as value
	from
		leaf
	where
		child_key is not null
	group by
		parent_key
	union all
	select
		parent_key,
		to_jsonb(form) as value
	from
		leaf
	where
		child_key is null
)
select
	coalesce(jsonb_object_agg(parent_key, value), '{}'::jsonb)
from
	parts;

$$ language sql;
