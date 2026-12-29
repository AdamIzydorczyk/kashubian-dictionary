-- localized_text
--
-- The text fields that were one untyped `text` column each - the note of an entry, other, idiom,
-- proverb, quote, synonym, antonym or example, and the definition of a meaning - become one row
-- per language. Which row they belong to is named, not pointed at: nine different tables own
-- these fields, and a foreign key cannot be optional about *which* table it references, so the
-- owner is (owner_table, owner_id) and the cleanup below those owners is what the triggers at the
-- bottom of this file do. The store writes these rows through `writeLocalizedText`, the read
-- model reads them as one correlated subquery per language.
--
-- The four languages are the dictionary's own (Polish, English, German, Ukrainian) - the same set
-- the `translation` table already carries for headwords. Kashubian is deliberately not among
-- them: the entry's word *is* Kashubian, and no source in the data policy defines a Kashubian
-- gloss of a Kashubian word.
create table public.localized_text (
	id bigint not null,
	owner_table varchar(32) not null,
	owner_id bigint not null,
	field varchar(32) not null,
	language varchar(2) not null,
	content text not null,
	constraint pk_localized_text primary key (id),
	constraint chk_localized_text_field check (field in ('note', 'definition')),
	constraint chk_localized_text_language check (language in ('pl', 'en', 'de', 'uk')),
	constraint uq_localized_text_owner_field_language unique (owner_table, owner_id, field, language)
);
create unique index localized_text_pk_unique_index on public.localized_text (id);
-- the unique constraint below already indexes (owner_table, owner_id, field, language), which is
-- exactly the lookup every read does, so no second index is needed for it
create sequence localized_text_id_sequence;

-- What is stored today is Polish. The notes are Polish dictionary and printed sources; the
-- definitions are Polish prose - checked against the production data (35 147 entries,
-- 44 759 meanings) before writing this migration, not assumed. So every existing string moves
-- into the 'pl' row of its owner, and the other three languages stay absent until an editor
-- writes them.
insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'kashubian_entry', id, 'note', 'pl', note
from public.kashubian_entry where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'other', id, 'note', 'pl', note
from public.other where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'idiom', id, 'note', 'pl', note
from public.idiom where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'proverb', id, 'note', 'pl', note
from public.proverb where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'quote', id, 'note', 'pl', note
from public.quote where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'synonym', id, 'note', 'pl', note
from public.synonym where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'antonym', id, 'note', 'pl', note
from public.antonym where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'example', id, 'note', 'pl', note
from public.example where note is not null;

insert into public.localized_text (id, owner_table, owner_id, field, language, content)
select nextval('localized_text_id_sequence'), 'meaning', id, 'definition', 'pl', definition
from public.meaning where definition is not null;

-- The columns themselves go: one place for this text, not two.
alter table public.kashubian_entry drop column note;
alter table public.other drop column note;
alter table public.idiom drop column note;
alter table public.proverb drop column note;
alter table public.quote drop column note;
alter table public.synonym drop column note;
alter table public.antonym drop column note;
alter table public.example drop column note;
alter table public.meaning drop column definition;

-- A meaning's `definition` was `not null`; that invariant cannot live in a dropped column, so it
-- moves to the two places that can still state it: the command contract rejects a definition
-- without a single language (`@AtLeastOneLanguage`), and the check below rejects a meaning the
-- store wrote without one.
create or replace function validate_on_meaning_has_definition() returns trigger as $$
begin
	if exists (
		select
			1
		from
			meaning m
		where
			m.id = new.id
		limit 1
	)
	and
	not exists (
		select
			1
		from
			localized_text lt
		where
			lt.owner_table = 'meaning'
			and lt.owner_id = new.id
			and lt.field = 'definition'
		limit 1
	) then raise exception 'meaning % must have a definition in at least one language', new.id;
	end if;

	return new;
end;

$$ language plpgsql;

-- Deferred, like the other meaning/entry invariants of this schema (the store writes a meaning
-- row first and its definition rows right after, in one transaction), and asking first whether
-- the meaning is still there for the same reason V1_0_7 asks it about entries: a create and its
-- undo share a transaction whenever the event log is replayed.
create constraint trigger validate_meaning_definition_exists after
insert
	on
	public.meaning initially deferred for each row execute procedure validate_on_meaning_has_definition();

-- delete_localized_text_of function
--
-- One function, nine triggers: the owner table a row of `localized_text` belongs to is named in
-- text, so no foreign key can cascade to it. Every table owning localized text therefore removes
-- its own rows before it is removed - which is also how the cascade below a deleted entry or
-- meaning stays clean, because each cascaded row runs its own trigger.
create or replace function delete_localized_text_of() returns trigger as $$
begin
	delete from
		public.localized_text
	where
		owner_table = tg_argv[0]
		and owner_id = old.id;

	return old;
end;

$$ language plpgsql;

create trigger kashubian_entry_delete_localized_text_trigger before
delete
	on
	public.kashubian_entry for each row execute function delete_localized_text_of('kashubian_entry');

create trigger meaning_delete_localized_text_trigger before
delete
	on
	public.meaning for each row execute function delete_localized_text_of('meaning');

create trigger other_delete_localized_text_trigger before
delete
	on
	public.other for each row execute function delete_localized_text_of('other');

create trigger idiom_delete_localized_text_trigger before
delete
	on
	public.idiom for each row execute function delete_localized_text_of('idiom');

create trigger proverb_delete_localized_text_trigger before
delete
	on
	public.proverb for each row execute function delete_localized_text_of('proverb');

create trigger quote_delete_localized_text_trigger before
delete
	on
	public.quote for each row execute function delete_localized_text_of('quote');

create trigger synonym_delete_localized_text_trigger before
delete
	on
	public.synonym for each row execute function delete_localized_text_of('synonym');

create trigger antonym_delete_localized_text_trigger before
delete
	on
	public.antonym for each row execute function delete_localized_text_of('antonym');

create trigger example_delete_localized_text_trigger before
delete
	on
	public.example for each row execute function delete_localized_text_of('example');

-- meaning_hierarchy_element type, find_hyponyms function, find_hyperonyms function
--
-- The hierarchy projections carried one definition string per meaning; they now carry that
-- meaning's definition as it is stored, an object of its languages, and the caller (the client)
-- chooses which one to show. A composite type cannot change an attribute's type, so the type is
-- rebuilt here - nothing depends on it but these two functions, both replaced below.
drop type public.meaning_hierarchy_element;

create type public.meaning_hierarchy_element as (
	meaning_id bigint,
	definition jsonb,
	entry_id bigint,
	word text
);

-- the definition of one meaning, all languages, as one jsonb object: the shape the read model
-- and these projections agree on
create or replace function localized_json(owner_table_name text, owner_id_value bigint,
	field_name text) returns jsonb as $$
select
	jsonb_object_agg(lt.language, lt.content)
from
	public.localized_text lt
where
	lt.owner_table = owner_table_name
	and lt.owner_id = owner_id_value
	and lt.field = field_name;

$$ language sql;

create or replace
function public.find_hyponyms(meaning_id bigint) returns jsonb as $$
declare
	hyponyms jsonb;

begin
with recursive childs(id, definition, entry_id, word) as (
select
	meaning_id::bigint as id,
	'{}'::jsonb as definition,
	-1::bigint as entry_id,
	''::text as word
union all
select
	m.id,
	coalesce(localized_json('meaning', m.id, 'definition'), '{}'::jsonb),
	ke.id,
	ke.word
from
	meaning as m
join kashubian_entry ke on
	ke.id = m.kashubian_entry_id
join childs on
	childs.id = m.hyperonym_id ) (
select into hyponyms
	json_agg((c.id,
	c.definition,
	c.entry_id,
	c.word)::meaning_hierarchy_element)
from
	childs c where c.id != meaning_id);

return hyponyms;
end;

$$ language plpgsql;

create or replace
function public.find_hyperonyms(meaning_id bigint) returns jsonb as $$
declare
	hyperonyms jsonb;

begin
with recursive parents(id, hyperonym_id, definition, entry_id, word) as (
select
	m.id,
	m.hyperonym_id,
	coalesce(localized_json('meaning', hyperonym.id, 'definition'), '{}'::jsonb),
	ke.id,
	ke.word
from
	meaning m
join meaning hyperonym on
	m.hyperonym_id = hyperonym.id
join kashubian_entry ke on
	ke.id = hyperonym.kashubian_entry_id
union
select
	parents.id,
	m.hyperonym_id,
	coalesce(localized_json('meaning', hyperonym.id, 'definition'), '{}'::jsonb),
	ke.id,
	ke.word
from
	parents
join meaning m on
	parents.hyperonym_id = m.id
join meaning hyperonym on
	m.hyperonym_id = hyperonym.id
join kashubian_entry ke on
	ke.id = hyperonym.kashubian_entry_id )
select into hyperonyms
	json_agg((p.hyperonym_id,
	p.definition,
	p.entry_id,
	p.word)::meaning_hierarchy_element)
from
	parents p
where
	p.id = meaning_id
	and p.hyperonym_id is not null;

return hyperonyms;
end;

$$ language plpgsql;

-- find_word_of_the_day function
--
-- Same change for the day's word: its definitions come back as the languages they exist in, and
-- the client picks.
create or replace function public.find_word_of_the_day(seed float8) returns refcursor as $$ declare random_result refcursor;
begin
	perform setseed(seed);

open random_result for
select
	random_word.id as id,
	random_word.word as word,
	coalesce(localized_json('meaning', m.id, 'definition'), '{}'::jsonb) as definition
from
	(
	select
		ke.id, ke.word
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
