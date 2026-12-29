-- word_form
--
-- The inflection paradigm of an entry was one `variation` jsonb column, written whole and read
-- whole. It becomes one row per (entry, slot). This is not a purity move: measured on the
-- production corpus (35 147 entries, 198 330 form values), the paradigm is a fixed sparse grid
-- over a closed vocabulary - `entry/out/values/*.kt` declares 510 slot paths, the 460 the corpus
-- actually uses are all among them, depth <= 2, 37 top-level keys, and 94 % of the stored leaf
-- values empty strings. Naming the slot loses nothing that the blob expressed, and it is the
-- only way to get the two things the blob could not do: an inflected form becomes a lookup key
-- (104 538 spellings no query could reach), and a read pays only for the forms that exist
-- instead of 3.3 KB of placeholders.
--
-- `slot` is deliberately unconstrained here: the slot vocabulary is data too, and it arrives in
-- P3, where `alter table word_form add constraint fk_word_form_slot foreign key (slot)
-- references form_slot (slot)` is the moment the corpus proves that vocabulary complete. It is
-- `varchar(128)` because a slot is a name and not free text: the longest path the corpus holds is
-- 70 characters (`passiveAdjectiveParticipleVariationsSecond.instrumentalPluralMasculine`), and
-- only the classes that declare the vocabulary can make it longer.
-- The primary key is the composite below - `word_form` takes no id from a sequence, since (entry,
-- slot) already identifies a form - and the foreign key really references the entry, unlike the
-- `(owner_table, owner_id)` pair of `localized_text`, which is only polymorphic there because
-- nine different tables own a text.
create table public.word_form (
	kashubian_entry_id bigint not null,
	slot varchar(128) not null,
	form text not null,
	normalized_form text,
	constraint pk_word_form primary key (kashubian_entry_id, slot),
	constraint fk_word_form_kashubian_entry foreign key (kashubian_entry_id)
		references public.kashubian_entry(id) on delete cascade on update restrict
);

-- `normalized_form` is nullable only until `V1_0_10__Backfill_word_forms` has written it for
-- every copied form; the index that answers "which word did the reader type" is created there
-- too, with `text_pattern_ops`: under this database's `en_US.utf8` collation a plain btree
-- cannot serve `LIKE 'x%'` at all (measured: `Seq Scan` before, `Index Scan` after).

-- word_forms_json function
--
-- The paradigm of one entry as one jsonb object, composed from its rows. The read model keeps
-- answering its `variation` field with exactly that JSON until P4, and `localized_json()` of
-- `V1_0_8__localized_text.sql` is the precedent for composing it in SQL rather than in the
-- mapper.
--
-- The trap this shape avoids: several rows share one parent key (`nounVariation.genitivePlural`,
-- `nounVariation.dative`, …), so the children of a parent are aggregated *first* and only then
-- merged with the top-level scalars - `jsonb_object_agg(split_part(slot, '.', 1), form)` over
-- the rows would let one row per parent win and lose all its siblings. Slot paths are dotted and
-- at most two segments deep (measured over all 460 slots holding data), which is what makes the
-- two branches below complete. An entry without forms composes to `{}`: the same answer the
-- mapper gave for a null blob.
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
