-- The deferred check "an inserted entry must have a meaning" asked that question even when a
-- later statement of the same transaction had deleted the entry again, so a create and its undo
-- could never share a transaction - and a recovery of the event log replays every recorded
-- create and delete in one. The check now asks what the invariant actually is, in the same shape
-- the meaning-delete check already asks it: an entry that is still there needs a meaning.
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
    		m.kashubian_entry_id = new.id
    	limit 1
	) then raise exception 'entry must have at least one meaning';
end if;

return new;
end;

$$ language plpgsql;
