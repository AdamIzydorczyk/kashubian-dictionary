-- the day's word is one sense of one entry, and a card that names it needs the number the reader
-- counts by (SENSE_PLAN.md §4: `czë (1..3)` numbering and the day's word read `position`).
--
-- `find_word_of_the_day` already reads through the links — `V1_0_18__sense.sql` made it answer the
-- definition of the sense each link points at. What it did not answer was which of the entry's
-- senses each row is: the rows came in whatever order the plan produced, and a card showing three
-- definitions of one word cannot say which one it picked without that number. So the function
-- answers `meaning.position` and orders its rows by it, the same order `KashubianEntry.meanings` is
-- read in.

create or replace function public.find_word_of_the_day(seed float8) returns refcursor as $$ declare random_result refcursor;
begin
	perform setseed(seed);

open random_result for
select
	random_word.id as id,
	random_word.word as word,
	random_word.homograph_number as homograph_number,
	(select count(*) from kashubian_entry k where k.word = random_word.word) as homograph_total,
	m.position as position,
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
	m.entry_id = random_word.id
order by
	m.position;

return random_result;
end;

$$ language plpgsql;

-- loudness: the one thing this migration claims is that the function answers `position` and orders
-- its rows by it. Checked against the cursor the function itself opens (pg_cursors keeps the
-- statement of every open cursor), so it says nothing about the data — the function answers no rows
-- on an empty schema — and everything about the shape.
do $$
declare
	opened_cursor refcursor;
	function_query text;
begin
	opened_cursor := find_word_of_the_day(0.5);
	select statement into function_query from pg_cursors where name = opened_cursor::text;
	if function_query is null then
		raise exception 'find_word_of_the_day opened no cursor to check: %', opened_cursor::text;
	end if;
	if function_query not like '%as position%' then
		raise exception 'find_word_of_the_day does not answer position; its query is: %', function_query;
	end if;
	if function_query not like '%order by%m.position%' then
		raise exception 'find_word_of_the_day does not order its senses by position; its query is: %',
			function_query;
	end if;
	close opened_cursor;
end $$;
