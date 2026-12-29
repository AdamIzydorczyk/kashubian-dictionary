-- the vocabulary, resolved per part of speech
--
-- `form_slot` (V1_0_14) says what a slot is; `paradigm_sub_type` says which part of speech is
-- described by which paradigm; `form_slot_paradigm` says which slots a paradigm has and in what
-- order. A client that renders a paradigm asks none of those three separately - it asks one
-- question: “what forms does a masculine noun have, in what order, and what is each of them
-- called”. That is the question the GraphQL `wordFormSlots` relation answers, and the question the
-- admin editor of VARIATION_PLAN.md P4 will ask instead of keeping its own field tables.
--
-- A view, not a table: these three tables are the data, and a copy of their join would be a
-- fourth thing to keep in step with them. Composing a read model in SQL rather than in the read
-- model's code is the precedent here (`localized_json()` in V1_0_8, `word_forms_json()` in V1_0_9).
create view public.applicable_form_slot as
select
	pst.sub_type,
	fs.slot,
	fs.label_key,
	fs.render_kind,
	fsp.ordering
from
	public.paradigm_sub_type pst
	join public.form_slot_paradigm fsp on fsp.paradigm = pst.paradigm
	join public.form_slot fs on fs.slot = fsp.slot;
