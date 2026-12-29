-- The event contract is versioned: a payload is a snapshot of the DTO shapes of the build
-- that recorded it, so every row says which shape it is (D2 of EVENT_LOG_PLAN.md). Rows from
-- before this column existed are version 1 - the shapes the log was created with in V1_0_5 -
-- and this build reads them no further than to say so (D3).
alter table public.event
    add column event_version integer not null default 1;

-- The audit of a recorded operation is never optional: a replay stamps the recreated rows
-- from these columns. The table used to allow nulls; rows that have none get the placeholder
-- no write path ever produced, so the constraint can hold.
update public.event
   set invoked_by = 'unknown',
       invoked_at = timestamp '1970-01-01 00:00:00'
 where invoked_by is null
    or invoked_at is null;

alter table public.event
    alter column invoked_by set not null,
    alter column invoked_at set not null;
