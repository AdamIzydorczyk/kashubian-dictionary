TRUNCATE kashubian_entry CASCADE;
-- `localized_text` has no foreign key to cascade from (its owner is named, not referenced), and
-- TRUNCATE does not fire the `<table>_delete_localized_text_trigger` triggers either: it has to
-- be cleared by name, or its rows would outlive the ids they are addressed by.
TRUNCATE localized_text;
TRUNCATE event CASCADE;

SELECT SETVAL(c.oid, 1, false)
from pg_class c JOIN pg_namespace n
on n.oid = c.relnamespace
where c.relkind = 'S' and n.nspname = 'public'
