-- the two prefix searches this dictionary runs, both indexed
--
-- `V1_0_10__Backfill_word_forms` already created `word_form_normalized_form_index` over the form
-- rows. This is the other half: the headword search, whose index `V1_0_0__initdb.sql:16` created
-- as a plain btree and which that btree cannot serve.
--
-- The reason is the operator class, not the index: under this database's `en_US.utf8` collation a
-- plain btree orders text by collation rules, and `LIKE 'wod%'` is a *pattern* comparison the
-- planner cannot turn into a range on such an index. Measured on the production dump
-- (35 147 entries):
--     explain select id from kashubian_entry where normalized_word like 'wod%';
--         -> Seq Scan on kashubian_entry
--     explain select id from word_form where normalized_form like 'wod%';   -- text_pattern_ops
--         -> Index Scan using word_form_normalized_form_index
-- `text_pattern_ops` compares by byte pattern, which is exactly what a prefix `LIKE` asks for, and
-- it is also what the search actually means here: `normalized_word` is produced by
-- `shared.normalize()` (lower case, no diacritics, no punctuation), so its values are ASCII-ish and
-- collation-order and byte-order agree on them.
--
-- What is given up: `text_pattern_ops` does not serve a comparison in the column's own collation,
-- so `normalized_word = 'x'` or `ORDER BY normalized_word` could not use this index. Nothing does
-- either — the only uses of that column are the `BY_NORMALIZED` prefix criterion
-- (`AllFinderBase.prepareCondition`) and reading the column. `kashubian_entry_word_unique_index`
-- and the equality checks on `word` are untouched.
drop index if exists public.kashubian_entry_normalized_word_index;

create index kashubian_entry_normalized_word_index on public.kashubian_entry (normalized_word text_pattern_ops);
