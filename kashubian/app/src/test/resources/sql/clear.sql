-- The aggregate root, its meaning links and their senses all go by name: `meaning` no longer
-- cascades away below `kashubian_entry` *to* the senses (a sense survives its links until the
-- last one goes, by trigger — and TRUNCATE fires no triggers), so the senses go first, taking
-- their links and relations with them.
TRUNCATE sense CASCADE;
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
