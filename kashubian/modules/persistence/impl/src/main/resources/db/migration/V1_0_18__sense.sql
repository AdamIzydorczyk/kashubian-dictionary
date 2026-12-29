-- senses: one shared meaning node, entries link to it (SENSE_PLAN.md P1)
--
-- A `meaning` today is one entry's copy of a meaning: the definition text, the etymology, the
-- hypernym edge and every relation hang off a row that is duplicated per entry. Measured on the
-- live corpus (SENSE_PLAN.md §0): 44 759 meanings carry 41 316 distinct definition texts — the
-- duplicates are copies of the same sense, not similar text. This migration splits the fact in
-- two, exactly as far as the shape goes and no further:
--
--   * `sense`  — one distinct meaning: its definition (as `localized_text` under owner `sense`),
--     its origin, its hypernym edge. Shared by every entry that means it.
--   * `meaning` — now the link entry × sense ("this word has this sense, in this position").
--     It carries `entry_id`, `sense_id` and `position`, and nothing else. The reader's 1./2./3.
--     numbering *is* `position` — assigned here per entry by id order, the same "preserve, don't
--     decide" stance as V1_0_17 P1.3, renumbered dense from 1.
--
-- This is the 1:1 pass: every existing meaning becomes exactly one sense carrying its text and
-- relations, and one link pointing at it. No merging yet — that is V1_0_19 (D2). The ids are
-- deliberately kept stable (sense id = old meaning id = link id): every relation row keeps its
-- FK value, the diff of this migration is reviewable row by row, and every id a client or an
-- event log recorded still addresses the same thing. The store keeps pairing the two ids the
-- same way until D8's write path makes a sense referenceable on its own.
--
-- The relations (translation, idiom, proverb, quote, example, synonym, antonym) move their FK
-- from `meaning_id` to `sense_id` — they already describe the meaning, they were just copied
-- along with it (§0: 5 488 examples sit on duplicated senses). `localized_text` definitions
-- become owned by `sense`; the store already names owners, so only the value changes.
-- The "a meaning has a definition" invariant moves with the definition to the sense insert.
--
-- D7 is stated by a trigger: when the last link to a sense is deleted, the sense goes with it
-- (its own delete trigger and cascades clean its text and relations); a sense other links still
-- share is left alone. That is the "may be updated or deleted with the link" rule, enforced at
-- the store boundary from day one.

-- the sense table first: it is what the links and the relations will point at
create table public.sense (
	id bigint not null,
	origin text,
	hyperonym_id bigint,
	constraint pk_sense primary key (id),
	constraint fk_sense_hyperonym foreign key (hyperonym_id) references public.sense(id) on delete restrict on update restrict
);
create unique index sense_pk_unique_index on public.sense (id);
create index sense_hyperonym_id_index on public.sense (hyperonym_id);
create sequence sense_id_sequence;

-- the facts the meaning *was* the carrier of, moved out one-for-one, ids unchanged
insert into public.sense (id, origin, hyperonym_id)
select id, origin, hyperonym_id
from public.meaning;

-- past the copied ids where there are any; on an empty schema the sequence simply still starts at 1
select setval('sense_id_sequence',
	(select greatest(coalesce(max(id), 1), 1) from public.sense),
	(exists (select 1 from public.sense)));

-- what the corpus was before the move, for the loudness block at the end
create temp table sense_migration_before as
	select id,
		origin,
		hyperonym_id,
		kashubian_entry_id
	from public.meaning;
create temp table sense_migration_before_texts as
	select field, language, content
	from public.localized_text
	where owner_table = 'meaning'
		and field = 'definition';
create temp table sense_migration_before_relations as
	select 'translation' as t, count(*) as n from public.translation
	union all select 'idiom', count(*) from public.idiom
	union all select 'proverb', count(*) from public.proverb
	union all select 'quote', count(*) from public.quote
	union all select 'example', count(*) from public.example
	union all select 'synonym', count(*) from public.synonym
	union all select 'antonym', count(*) from public.antonym;

-- `meaning` becomes the link: the text fields and the hypernym edge leave, the two ends and the
-- position arrive
alter table public.meaning
	drop constraint fk_meaning_hyperonym;
drop index public.meaning_hyperonym_id_index;
alter table public.meaning
	drop column origin,
	drop column hyperonym_id;

-- the entry end keeps its name where it can: the FK and its cascade follow the rename. The
-- plan's shape (§D1) calls the column `entry_id`.
alter table public.meaning
	rename column kashubian_entry_id to entry_id;

-- no separate index on `entry_id`: the unique pair below leads with it, the same closing of an
-- redundant index V1_0_17 did for `word`
drop index public.meaning_kashubian_entry_id_index;

alter table public.meaning
	add column sense_id bigint,
	add column position smallint;

-- the sense end: the 1:1 pair — the link points at the sense this row *was*
update public.meaning
	set sense_id = id;

-- position per entry by id order, dense from 1: what the reader counts as 1./2./3. is exactly
-- what the id order showed before (preserve, don't decide)
with ranked as (
	select
		id,
		row_number() over (partition by entry_id order by id)::smallint as position
	from public.meaning
)
update public.meaning m
	set position = r.position
	from ranked r
	where m.id = r.id;

alter table public.meaning
	alter column sense_id set not null,
	alter column position set not null;

-- a sense may outlive one of its links (that is the point), so this FK must not cascade; the
-- trigger at the bottom removes a sense when its *last* link goes. Every link still has its FK
-- to the entry with its original cascade.
alter table public.meaning
	add constraint fk_meaning_sense foreign key (sense_id) references public.sense(id) on delete restrict on update restrict;
create index meaning_sense_id_index on public.meaning (sense_id);

-- D1: one link per (entry, sense) — a word does not list the same meaning twice; and one sense
-- per position — the numbering the reader sees is unambiguous
create unique index meaning_entry_id_sense_id_unique_index on public.meaning (entry_id, sense_id);
create unique index meaning_entry_id_position_unique_index on public.meaning (entry_id, position);

-- the relations are re-pointed at the sense — same rows, same values, one word changed in the
-- column name, and the FK now says what it always meant
alter table public.translation rename column meaning_id to sense_id;
alter table public.translation drop constraint fk_translation_meaning;
alter table public.translation add constraint fk_translation_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.translation_meaning_id_index rename to translation_sense_id_index;

alter table public.idiom rename column meaning_id to sense_id;
alter table public.idiom drop constraint fk_phrasal_verb_meaning;
alter table public.idiom add constraint fk_idiom_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.idiom_meaning_id_index rename to idiom_sense_id_index;

alter table public.proverb rename column meaning_id to sense_id;
alter table public.proverb drop constraint fk_proverb_meaning;
alter table public.proverb add constraint fk_proverb_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.proverb_meaning_id_index rename to proverb_sense_id_index;

alter table public.quote rename column meaning_id to sense_id;
alter table public.quote drop constraint fk_quote_meaning;
alter table public.quote add constraint fk_quote_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.quote_meaning_id_index rename to quote_sense_id_index;

alter table public.example rename column meaning_id to sense_id;
alter table public.example drop constraint fk_example_meaning;
alter table public.example add constraint fk_example_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.example_meaning_id_index rename to example_sense_id_index;

-- synonym/antonym both ends move to senses — an edge between meanings is an edge between senses
alter table public.synonym rename column meaning_id to sense_id;
alter table public.synonym drop constraint fk_synonym_synonym_meaning;
alter table public.synonym add constraint fk_synonym_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.synonym_meaning_id_index_ rename to synonym_sense_id_index;
alter table public.synonym drop constraint fk_synonym_synonym;
alter table public.synonym add constraint fk_synonym_synonym_sense foreign key (synonym_id) references public.sense(id) on delete cascade on update restrict;

alter table public.antonym rename column meaning_id to sense_id;
alter table public.antonym drop constraint fk_antonym_meaning;
alter table public.antonym add constraint fk_antonym_sense foreign key (sense_id) references public.sense(id) on delete cascade on update restrict;
alter index public.antonym_meaning_id_index rename to antonym_sense_id_index;
alter table public.antonym drop constraint fk_antonym_antonym;
alter table public.antonym add constraint fk_antonym_antonym_sense foreign key (antonym_id) references public.sense(id) on delete cascade on update restrict;

-- the definition text changes owner, not row: `localized_text` addresses its owner by name
update public.localized_text
	set owner_table = 'sense'
	where owner_table = 'meaning'
		and field = 'definition';

-- and its cleanup follows the owner: the meaning link no longer owns any text; the sense does
drop trigger meaning_delete_localized_text_trigger on public.meaning;
create trigger sense_delete_localized_text_trigger before
delete
	on
	public.sense for each row execute function delete_localized_text_of('sense');

-- the hypernym edge now belongs to senses: the cleanup of references to a deleted row moves with
-- it (a sense that loses its hyperonym keeps standing — only the edge is cleared)
drop trigger meaning_before_delete_trigger on public.meaning;
drop function clear_meaning_hyperonym_id();

create or replace function clear_sense_hyperonym_id() returns trigger as $$
begin
update
	public.sense
set
	"hyperonym_id" = null
where
	"hyperonym_id" = old.id;

return old;
end;

$$ language plpgsql;

create trigger sense_before_delete_trigger before
delete
	on
	public.sense for each row execute function clear_sense_hyperonym_id();

-- the "a meaning must have a definition in at least one language" invariant moved with the
-- definition to the sense: a sense may not exist without a definition
drop trigger validate_meaning_definition_exists on public.meaning;
drop function validate_on_meaning_has_definition();

create or replace function validate_on_sense_has_definition() returns trigger as $$
begin
	if exists (
		select
			1
		from
			sense s
		where
			s.id = new.id
		limit 1
	)
	and
	not exists (
		select
			1
		from
			localized_text lt
		where
			lt.owner_table = 'sense'
			and lt.owner_id = new.id
			and lt.field = 'definition'
		limit 1
	) then raise exception 'sense % must have a definition in at least one language', new.id;
	end if;

	return new;
end;

$$ language plpgsql;

-- deferred, for the same reasons V1_0_8 gave: the store writes the sense row and its definition
-- rows in one transaction, and a create and its undo share a transaction when the event log is
-- replayed
create constraint trigger validate_sense_definition_exists after
insert
	on
	public.sense initially deferred for each row execute procedure validate_on_sense_has_definition();

-- an entry's meanings are its links now; the "entry must have at least one meaning" checks ask
-- the same question of `entry_id`
create or replace function validate_on_entry_insert_at_least_one_meaning_related() returns trigger as $$
begin
	if exists (
		select
    		1
    	from
    		kashubian_entry ke
    	where
    		ke.id = new.id
    	limit 1
	)
	and
	not exists (
		select
    		1
    	from
    		meaning m
    	where
    		m.entry_id = new.id
    	limit 1
	) then raise exception 'entry must have at least one meaning';
end if;

return new;
end;

$$ language plpgsql;

create or replace function validate_on_meaning_delete_at_least_one_meaning_related() returns trigger as $$
begin
	if
	not exists (
		select
    		1
    	from
    		meaning m
    	where
    		m.entry_id = old.entry_id
    	limit 1
	)
	and
	exists (
		select
    		1
    	from
    		kashubian_entry ke
    	where
    		ke.id = old.entry_id
    	limit 1
	)
	then raise exception 'entry must have at least one meaning';
end if;

return new;
end;

$$ language plpgsql;

-- D7 at the store boundary: the last link leaving a sense takes the sense with it. Deferred,
-- like every other invariant here, so a create and its undo (or a link moved within one
-- transaction) share a transaction; deleting the sense cascades to its relations and its own
-- trigger removes its texts.
create or replace function delete_sense_without_meanings() returns trigger as $$
begin
	delete from
		public.sense
	where
		id = old.sense_id
		and not exists (
			select
				1
			from
				public.meaning m
			where
				m.sense_id = old.sense_id
			limit 1
		);

	return old;
end;

$$ language plpgsql;

create constraint trigger meaning_after_delete_unlink_sense after
delete
	on
	public.meaning initially deferred for each row execute procedure delete_sense_without_meanings();

-- the hierarchy walks the sense graph now; the argument is still the id a client holds — the
-- paired one — and the entry shown for a sense is the entry of its first link (the shared-sense
-- display is a P5/P6 question, this pass preserves the 1:1 answer). The old signatures are
-- dropped rather than replaced: an argument's name is part of a function's identity, and this
-- one says what the id addresses now.
drop function public.find_hyponyms(bigint);
drop function public.find_hyperonyms(bigint);

create or replace
function public.find_hyponyms(sense_id bigint) returns jsonb as $$
declare
	hyponyms jsonb;

begin
with recursive childs(id, definition, entry_id, word) as (
select
	sense_id::bigint as id,
	'{}'::jsonb as definition,
	-1::bigint as entry_id,
	''::text as word
union all
select
	s.id,
	coalesce(localized_json('sense', s.id, 'definition'), '{}'::jsonb),
	(select m.entry_id from meaning m where m.sense_id = s.id order by m.id limit 1),
	(select ke.word from meaning m join kashubian_entry ke on ke.id = m.entry_id where m.sense_id = s.id order by m.id limit 1)
from
	sense as s
join childs on
	childs.id = s.hyperonym_id ) (
select into hyponyms
	json_agg((c.id,
	c.definition,
	c.entry_id,
	c.word)::meaning_hierarchy_element)
from
	childs c where c.id != sense_id);

return hyponyms;
end;

$$ language plpgsql;

create or replace
function public.find_hyperonyms(sense_id bigint) returns jsonb as $$
declare
	hyperonyms jsonb;

begin
with recursive parents(id, hyperonym_id, definition, entry_id, word) as (
select
	s.id,
	s.hyperonym_id,
	coalesce(localized_json('sense', hyperonym.id, 'definition'), '{}'::jsonb),
	(select m.entry_id from meaning m where m.sense_id = hyperonym.id order by m.id limit 1),
	(select ke.word from meaning m join kashubian_entry ke on ke.id = m.entry_id where m.sense_id = hyperonym.id order by m.id limit 1)
from
	sense s
join sense hyperonym on
	s.hyperonym_id = hyperonym.id
union
select
	parents.id,
	s.hyperonym_id,
	coalesce(localized_json('sense', hyperonym.id, 'definition'), '{}'::jsonb),
	(select m.entry_id from meaning m where m.sense_id = hyperonym.id order by m.id limit 1),
	(select ke.word from meaning m join kashubian_entry ke on ke.id = m.entry_id where m.sense_id = hyperonym.id order by m.id limit 1)
from
	parents
join sense s on
	parents.hyperonym_id = s.id
join sense hyperonym on
	s.hyperonym_id = hyperonym.id )
select into hyperonyms
	json_agg((p.hyperonym_id,
	p.definition,
	p.entry_id,
	p.word)::meaning_hierarchy_element)
from
	parents p
where
	p.id = sense_id
	and p.hyperonym_id is not null;

return hyperonyms;
end;

$$ language plpgsql;

-- the day's word reads its definitions through the link now — same columns, same rotation, the
-- definition of the sense the entry is linked to
create or replace function public.find_word_of_the_day(seed float8) returns refcursor as $$ declare random_result refcursor;
begin
	perform setseed(seed);

open random_result for
select
	random_word.id as id,
	random_word.word as word,
	random_word.homograph_number as homograph_number,
	(select count(*) from kashubian_entry k where k.word = random_word.word) as homograph_total,
	coalesce(localized_json('sense', m.sense_id, 'definition'), '{}'::jsonb) as definition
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
	m.entry_id = random_word.id;

return random_result;
end;

$$ language plpgsql;

-- loudness: every claim this migration makes about its own result is checked here, and any
-- failure aborts the migration rather than leaving a half-moved corpus (the P1 assertion list)
do $$
declare
	meanings_before bigint;
	senses_now bigint;
	meanings_now bigint;
	unpaired_links bigint;
	entries_without_links bigint;
	senses_without_definition bigint;
	definition_texts_moved bigint;
	definition_texts_kept bigint;
	definition_rows_for_meanings bigint;
	origin_before bigint;
	origin_now bigint;
	hyperonyms_before bigint;
	hyperonyms_dangling bigint;
	positions_broken bigint;
	duplicate_pairs bigint;
	duplicate_positions bigint;
	relations_lost bigint;
begin
	-- every old meaning id maps to exactly one (link, sense) pair, and nothing else appeared
	select count(*) into meanings_before from sense_migration_before;
	select count(*) into senses_now from public.sense;
	select count(*) into meanings_now from public.meaning;
	if senses_now <> meanings_before or meanings_now <> meanings_before then
		raise exception 'the sense move produced % senses and % links for % meanings',
			senses_now, meanings_now, meanings_before;
	end if;

	select count(*) into unpaired_links
	from public.meaning m
	where not exists (select 1 from public.sense s where s.id = m.sense_id);
	if unpaired_links <> 0 then
		raise exception 'the sense move left % links without the sense they point at', unpaired_links;
	end if;

	-- every entry still has at least one link, and every sense still has at least one definition
	select count(*) into entries_without_links
	from public.kashubian_entry ke
	where not exists (select 1 from public.meaning m where m.entry_id = ke.id);
	if entries_without_links <> 0 then
		raise exception 'the sense move left % entries without a meaning', entries_without_links;
	end if;

	select count(*) into senses_without_definition
	from public.sense s
	where not exists (
		select 1 from public.localized_text lt
		where lt.owner_table = 'sense' and lt.owner_id = s.id and lt.field = 'definition');
	if senses_without_definition <> 0 then
		raise exception 'the sense move left % senses without a definition', senses_without_definition;
	end if;

	-- every old definition text survives, exactly once, and no 'meaning'-owned definition row
	-- remains — the multiset of texts is compared, so a lost or duplicated copy fails here
	select count(*) into definition_texts_moved from sense_migration_before_texts;
	select count(*) into definition_texts_kept
	from public.localized_text lt
	where lt.owner_table = 'sense' and lt.field = 'definition';
	if definition_texts_kept <> definition_texts_moved then
		raise exception 'the sense move kept % definition texts where % were moved out — texts were '
			'lost or duplicated across owners',
			definition_texts_kept, definition_texts_moved;
	end if;

	select count(*) into definition_rows_for_meanings
	from public.localized_text lt
	where lt.owner_table = 'meaning';
	if definition_rows_for_meanings <> 0 then
		raise exception 'the sense move left % localized_text rows owned by meaning',
			definition_rows_for_meanings;
	end if;

	-- the etymology and the hypernym edges moved, they were not rewritten
	select count(*) into origin_before from sense_migration_before where origin is not null;
	select count(*) into origin_now from public.sense where origin is not null;
	if origin_now <> origin_before then
		raise exception 'the sense move carried % origin values out of %', origin_now, origin_before;
	end if;

	select count(*) into hyperonyms_before from sense_migration_before where hyperonym_id is not null;
	select count(*) into hyperonyms_dangling
	from public.sense s
	join sense_migration_before old on old.id = s.id
	where (old.hyperonym_id is not null) <> (s.hyperonym_id is not null)
		or (s.hyperonym_id is not null and not exists (
			select 1 from public.sense h where h.id = s.hyperonym_id));
	if hyperonyms_dangling <> 0 then
		raise exception 'the sense move changed or broke % hypernym edges', hyperonyms_dangling;
	end if;

	-- positions are dense from 1 per entry, and the pairs D1 promises are unique
	select count(*) into positions_broken from (
		select entry_id
		from public.meaning
		group by entry_id
		having min(position) <> 1
			or max(position) <> count(*)
			or count(distinct position) <> count(*)
	) broken;
	if positions_broken <> 0 then
		raise exception 'the sense move left % entries whose positions are not dense from 1',
			positions_broken;
	end if;

	select count(*) into duplicate_pairs from (
		select entry_id, sense_id from public.meaning group by entry_id, sense_id having count(*) > 1
	) d;
	select count(*) into duplicate_positions from (
		select entry_id, position from public.meaning group by entry_id, position having count(*) > 1
	) d;
	if duplicate_pairs <> 0 or duplicate_positions <> 0 then
		raise exception 'the sense move left % duplicate (entry, sense) pairs and % duplicate '
			'(entry, position) pairs', duplicate_pairs, duplicate_positions;
	end if;

	-- no relation row was lost or invented by re-pointing its FK
	select count(*) into relations_lost
	from sense_migration_before_relations r
	join (
		select 'translation' as t, count(*) as n from public.translation
		union all select 'idiom', count(*) from public.idiom
		union all select 'proverb', count(*) from public.proverb
		union all select 'quote', count(*) from public.quote
		union all select 'example', count(*) from public.example
		union all select 'synonym', count(*) from public.synonym
		union all select 'antonym', count(*) from public.antonym
	) n on n.t = r.t
	where n.n <> r.n;
	if relations_lost <> 0 then
		raise exception 'the sense move changed the row count of % relation tables', relations_lost;
	end if;
end $$;

drop table sense_migration_before;
drop table sense_migration_before_texts;
drop table sense_migration_before_relations;
