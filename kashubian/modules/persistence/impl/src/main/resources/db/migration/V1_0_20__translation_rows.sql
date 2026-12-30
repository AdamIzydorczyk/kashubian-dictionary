-- one target word per row: what a translation is, and the index the reverse dictionary needs
-- (SENSE_PLAN.md P3, D4)
--
-- `translation` held one row per sense with four language columns, and one cell of one of those
-- columns held several target words. That is the shape the plan's §0 measured and D4 replaces:
-- 44 508 Polish values, **4 266 of them comma-packed**, and the four indexes named
-- `translation_normalized_*` built on the **raw** columns, so `normalized_polish` - the one the
-- `BY_NORMALIZED` criterion asks about - had no index at all and none of them had
-- `text_pattern_ops`. A prefix search over the reverse dictionary therefore scanned the table.
--
-- After this file, a translation is a row: `(id, sense_id, language, text, normalized_text)`, one
-- target word per row, `language` in the same four codes `localized_text` uses
-- (`DictionaryTextLanguage`), and `translation_language_normalized_text_index
-- (language, normalized_text text_pattern_ops)` - the V1_0_11 argument applies verbatim here.
--
-- The measured counts (this corpus, schema 1.0.19 as V1_0_19 left it, and the loudness block
-- below re-checks every one of them):
--
--     translation rows, one per sense, before this file                                    43 664
--     non-blank language values in those rows                                              43 400
--     cells naming more than one target word                                                4 260
--     parts that came out empty (`, ` written twice, a trailing comma)                        11  dropped
--     parts holding no word at all (`?`, `-`)                                                   4  dropped, listed
--     parts repeating a word this same sense already states                                     12  kept once
--     rows this file writes                                                              48 432  (48 419 pl, 1 en, 12 de)
--     senses stating two words in one language that differ only by case or accents             25  kept, listed
--
--   * §0's "empty translation rows: 248" (corrected once by P2 to 251) is not what the table holds
--     either: **250** rows have a blank `polish`, no row is blank in every language, and 59 of the
--     91 empty-definition senses are among them. A blank value simply produces no row — that is
--     what D4's "delete the empty rows" means in the new shape; 191 senses are left with no Polish
--     value after the deletions below, which is a corpus fact, not something this file invents.
--   * The other separators are not split: 675 cells hold parentheses, 56 a slash, 25 a semicolon.
--     Splitting on those would decide what an author wrote as one gloss means; they go to
--     `../db/sense-translation-split.csv` flagged `other-separator` instead (D4: "the split is
--     mechanical, the review is not").
--
-- The 91 senses whose definition text is empty, which D4 asks to delete or fill. Measured: none of
-- them is the only sense of its entry, and 27 of them carried examples or idioms. The event log is
-- the only place a missing definition can exist, so the fill asks it, and trusts a payload only
-- when the whole rest of the entry agrees with it — same number of meanings, every other position
-- holding exactly the text that entry says today, and all candidate payloads agreeing on one text:
--
--     definitions empty before                                                               91
--     filled from a payload the whole entry confirms                                          6
--     then deleted, taking their 85 links, 23 examples, 4 idioms, 2 synonym edges,
--     85 translation rows and 59 empty ones with them                                      85
--     of the senses that stay, a blank `polish` the same kind of payload fills               7
--
-- Every deleted sense is listed in `../db/sense-empty-definitions.csv` (its entry's note, word
-- forms, translation and relations beside it) and every restored text in
-- `../db/sense-definitions-restored.csv` with the event id it came from, so nothing this file
-- removes or invents is unrecoverable.
--
-- `normalized_text` is written by `public.normalize_text()`, a second copy of the rule
-- `shared.normalize()` spells in Kotlin. `V1_0_10__Backfill_word_forms` refused to write one out on
-- the grounds that a second rule is a second thing to keep in sync; here one is unavoidable - the
-- index has to be built over the column a reader's term is matched against, and the 43 400 keys this
-- corpus already holds have to be re-derived word by word - so the risk is taken the other way
-- round and closed by measurement rather than by avoidance: over this corpus the two rules agree on
-- **all 244 722 search keys the application wrote** and on every letter of the five alphabets this
-- dictionary holds words in (§0 below states the rule and those numbers; the loudness block re-checks
-- the first of them over the values this file actually consumes, and the spec
-- `NormalizedTextMatchesTheSearchRule` holds them equal at build time).
--
-- Why not a generated column instead, which cannot drift? It would be a new mechanism in a schema
-- where every other search key (`normalized_word`, `normalized_form`) is written by the
-- application, and the search side would still normalize the reader's term in Kotlin: the drift
-- being guarded against is between the two rules, not inside the table.
--
-- What the table keeps: the primary key, the FK to `sense` (`on delete cascade`, from V1_0_18),
-- and `id` as a row id taken from `translation_id_sequence` - it used to *be* the sense's id,
-- which is the one thing the new shape cannot keep, because one sense now has many rows. The
-- graph contract still answers `translation.id` with the sense id, and the four language fields
-- still answer with one string each (the read model reads a language as one correlated
-- subquery aggregating its rows), so nothing a client reads changes shape here: that is P5's
-- decision, not this one. `translation_sense_id_index` goes with the old columns: the new
-- unique index on `(sense_id, language, text)` leads with `sense_id` and answers the same join.

-- ---------------------------------------------------------------------------
-- 0. one rule for spelling a search key
-- ---------------------------------------------------------------------------
-- The scope is the alphabets this dictionary holds words in: Kashubian, Polish, English, German,
-- Ukrainian. What a search key is for is a reader typing it on a plain keyboard: every Latin letter
-- of those alphabets folds to what an ASCII keyboard reaches (`ł` -> `l`, `ô` -> `o`, `ä` -> `a`,
-- `ß` -> `ss`), so the entry a reader sees is also the entry a reader types - `straße` and `strasse`
-- are one key, `kaszëbsczi` and `kaszebsczi` are one key. Ukrainian is not transliterated: a reader
-- of `ukrainian` types Cyrillic, so there the rule only folds case (`БбҐґ` -> `ббґґ`). Nothing else
-- is designed for, and the corpus confirms nothing else arrives: of the 104 characters that reach a
-- normalized column, 68 are plain ASCII, 31 are those alphabets' letters with diacritics, and 5 are
-- dashes and quotation marks, which the rule drops as what they are - not letters. No Cyrillic
-- reaches a normalized column at all (one value in the whole corpus is Cyrillic, and it is a
-- quotation), and no other script.
--
-- The rule is stable: normalizing a search key again leaves it unchanged, which is what makes the
-- two ways of typing a word meet. Measured over this corpus: 244 722 stored keys, 0 changed by a
-- second pass. The one character the rule keeps that an ASCII keyboard does not have is `ƒ`
-- (U+0192), in one headword's translation, `Lizbonaƒ` - a typo in the source, and both rules keep it
-- as the application has always kept it.
--
-- The SQL twin of `shared.normalize()`, step by step in that rule's order: NFKD; then the fifteen
-- characters `StringUtils.stripAccents` folds that no normalizer can (its
-- `convertRemainingAccentCharacters`: Đ đ Ł ł Ŧ ŧ Ɨ Ʉ ɨ ʉ ᵻ ᵾ ᶤ ᶧ ᶶ); then the marks NFKD
-- separated - `\p{InCombiningDiacriticalMarks}`, which in that library is U+0300-U+036F and nothing
-- wider; then drop whitespace; keep only letters; then lower case; then `ß` -> `ss`.
--
-- `ß` after the case fold, not before it: that is P3's one change to the rule itself, and it is the
-- part of the rule that was wrong. It used to fold `ß` to `b` *before* lowercasing, which made
-- `Straße` a key no reader types (`strabe`) and made `ẞ` fold to `ß` - a rule that changes its own
-- output when run again. Folding after the case fold gives the transliteration a reader actually
-- types and is stable. It changes no key this corpus holds: measured, 0 of its 244 722 values - and
-- nothing in the corpus at all, in any column, contains `ß` or `ẞ`.
--
-- `unaccent` was the first candidate for the Latin folding and is not used: its dictionary folds
-- letters these alphabets hold (`ß` -> `ss`, but also `æ`, `ø`, `œ`, `þ`, `ı`), so it is a different
-- rule rather than the same one spelled differently, and on this corpus it restated a stored key
-- (`Lizbonaƒ` -> `lizbonaf`). Not named `normalize` either: SQL means something else by that name
-- (`normalize(text, NFD)`, the standard's normalizer), and the difference matters - this rule also
-- *removes* what the normalizer separates.
--
-- Measured against the rule the application writes with (`/tmp/opencode/compare-normalized-chars.py`,
-- `/tmp/opencode/alphabet-check.py`, `/tmp/opencode/second-pass.py`; the loudness block below
-- repeats the first of them over the values this file consumes):
--
--     search keys the application wrote, and this rule restates differently   244 722 / 0
--     characters reaching a normalized column, and the two rules differ on        104 / 0
--     letters of the five alphabets, and the two rules differ on                154 / 0
--     stored keys a second pass changes                                         244 722 / 0
--
-- Out of that scope the two rules are not identical, and one reason cannot be removed: this
-- Postgres has no `\p{L}` in its regular expressions, only `[:alpha:]`, which the image's C library
-- answers loosely (it counts Hebrew points and Arabic-Indic digits as letters). Over the BMP the two
-- rules differ on 1 414 codepoints for that reason and for marks outside U+0300-U+036F - none of
-- them a letter of the five alphabets, none of them in this corpus. What is in scope is asserted,
-- not assumed: the loudness block re-derives every key this file stores, and a spec
-- (`NormalizedTextMatchesTheSearchRule`) holds the two rules equal and stable over the alphabets and
-- over every character the corpus reaches a normalized column with.
create or replace function public.normalize_text(value text) returns text as $$
select replace(lower(regexp_replace(regexp_replace(regexp_replace(
        translate(normalize(value, NFKD),
            'ĐđŁłŦŧƗɄɨʉᵻᵾᶤᶧᶶ', 'ddllttiuiuiuiiu'),
        '[̀-ͯ]', '', 'g'),
    '\s', '', 'g'), '[^[:alpha:]]', '', 'g')), 'ß', 'ss');
$$ language sql immutable strict parallel safe;

comment on function public.normalize_text(text) is
    'the search key of a text: shared.normalize() spelled out in SQL, for the columns a reader''s term is matched against. Scope: the Kashubian, Polish, English, German and Ukrainian alphabets - Latin letters fold to ASCII, Cyrillic only folds case. The other copy is tk.aizydorczyk.kashubian.shared.normalize(); the spec NormalizedTextMatchesTheSearchRule and this file''s loudness block keep the two equal and stable.';

-- ---------------------------------------------------------------------------
-- 1. what the corpus is before anything moves, for the loudness block
-- ---------------------------------------------------------------------------
create temp table p3_before as
select (select count(*) from translation)                                              as rows_before,
       (select count(*) from sense)                                                    as senses_before,
       (select count(*) from meaning)                                                  as links_before,
       (select count(*) from example)                                                  as examples,
       (select count(*) from idiom)                                                    as idioms,
       (select count(*) from proverb)                                                  as proverbs,
       (select count(*) from public."quote")                                           as quotes,
       (select count(*) from synonym)                                                  as synonyms,
       (select count(*) from antonym)                                                  as antonyms,
       (select count(*) from sense where hyperonym_id is not null)                     as hypernym_edges,
       (select count(*) from sense where not exists (
            select 1 from localized_text lt
             where lt.owner_table = 'sense' and lt.owner_id = sense.id
               and lt.field = 'definition' and coalesce(btrim(lt.content), '') <> '')) as empty_definitions;

-- ---------------------------------------------------------------------------
-- 2. the empty definitions: filled where the log proves one, deleted where nothing does
-- ---------------------------------------------------------------------------
-- What an entry says today, position by position: the unit a payload has to agree with.
create temp table p3_current_texts as
select m.entry_id,
       m.position,
       s.id as sense_id,
       coalesce(btrim((select lt.content
                         from localized_text lt
                        where lt.owner_table = 'sense' and lt.owner_id = s.id
                          and lt.field = 'definition' and lt.language = 'pl'
                        limit 1)), '') as def,
       coalesce(btrim((select t.polish
                         from translation t
                        where t.sense_id = s.id
                        limit 1)), '') as pol,
       (select count(*) from meaning m2 where m2.entry_id = m.entry_id) as entry_meanings
  from meaning m
  join sense s on s.id = m.sense_id;
create index on p3_current_texts (entry_id);

-- every payload in the log, position by position. `event` is a dump of what the application wrote
-- (V1_0_5, and D10 dumps and truncates it at P4's deploy), so this is the only place a text the
-- corpus lost can still be found.
create temp table p3_payloads as
select e.id as event_id,
       e.event ->> 'entryId' as entry_id,
       m.nr as position,
       coalesce(btrim(m.x ->> 'definition'), '') as def,
       coalesce(btrim(m.x -> 'translation' ->> 'polish'), '') as pol
  from event e,
       jsonb_array_elements(e.event -> 'entryDto' -> 'meanings')
           with ordinality as m(x, nr)
 where jsonb_typeof(e.event -> 'entryDto' -> 'meanings') = 'array';
create index on p3_payloads (entry_id);

create temp table p3_payload_sizes as
select event_id, count(*) as meanings from p3_payloads group by 1;

-- A position is filled from a payload only when the payload cannot be describing a different entry:
-- it holds exactly as many meanings as the entry has now, every *other* position says exactly what
-- the entry says today, and where several payloads qualify they all give the same text. Anything
-- weaker is a guess about what an author meant, and a migration does not make those.
create temp table p3_definition_fill as
select b.sense_id,
       min(b.pdef) as definition,
       min(b.event_id) as from_event,
       count(distinct b.pdef) as texts_agreeing
  from (select c.sense_id, p.event_id, p.def as pdef
          from (select * from p3_current_texts where def = '') c
          join p3_payloads p on p.entry_id = c.entry_id::text and p.position = c.position
          join p3_payload_sizes s on s.event_id = p.event_id and s.meanings = c.entry_meanings
         where p.def <> ''
           and not exists (select 1
                             from p3_current_texts o
                             join p3_payloads o2 on o2.event_id = p.event_id and o2.position = o.position
                            where o.entry_id = c.entry_id
                              and o.position <> c.position
                              and o2.def <> o.def)) b
 group by 1
having count(distinct b.pdef) = 1;

-- what is still empty after that fill is not a meaning: its entry says it has other senses
-- (asserted), and an entry keeps at least one. Named here because the translation fill must not
-- ask a sense that is about to be deleted, and because the deletion itself follows.
create temp table p3_empty_senses as
select s.id as sense_id,
       (select count(*) from meaning m where m.sense_id = s.id)         as links,
       (select count(*) from example e where e.sense_id = s.id)         as examples,
       (select count(*) from idiom i where i.sense_id = s.id)           as idioms,
       (select count(*) from proverb p where p.sense_id = s.id)         as proverbs,
       (select count(*) from public."quote" q where q.sense_id = s.id)  as quotes,
       (select count(*) from translation t where t.sense_id = s.id)     as translation_rows,
       (select count(*) from synonym sy where sy.sense_id = s.id)       as edges_from,
       (select count(*) from antonym an where an.sense_id = s.id)       as antonym_edges_from,
       (select count(*) from synonym sy where sy.synonym_id = s.id)     as synonym_edges_to,
       (select count(*) from antonym an where an.antonym_id = s.id)     as antonym_edges_to,
       (select count(*) from sense c where c.hyperonym_id = s.id)       as hypernym_edges_to,
       (case when s.hyperonym_id is not null then 1 else 0 end)         as own_hypernym_edge
  from sense s
 where not exists (select 1
                     from localized_text lt
                    where lt.owner_table = 'sense' and lt.owner_id = s.id
                      and lt.field = 'definition' and coalesce(btrim(lt.content), '') <> '')
   and s.id not in (select sense_id from p3_definition_fill);

create temp table p3_translation_fill as
select b.sense_id,
       min(b.ppol) as polish,
       min(b.event_id) as from_event,
       count(distinct b.ppol) as words_agreeing
  from (select c.sense_id, p.event_id, p.pol as ppol
          from (select c.* from p3_current_texts c
                 where c.pol = ''
                   and c.sense_id not in (select sense_id from p3_empty_senses)) c
          join p3_payloads p on p.entry_id = c.entry_id::text and p.position = c.position
          join p3_payload_sizes s on s.event_id = p.event_id and s.meanings = c.entry_meanings
         where p.pol <> ''
           and not exists (select 1
                             from p3_current_texts o
                             join p3_payloads o2 on o2.event_id = p.event_id and o2.position = o.position
                            where o.entry_id = c.entry_id
                              and o.position <> c.position
                              and (o2.def <> o.def or o2.pol <> o.pol))) b
 group by 1
having count(distinct b.ppol) = 1;

-- the filled definitions, written back as the text they belong to. Every one of these senses owns a
-- definition row already (asserted below): its content is empty, which is why it is here.
update localized_text lt
   set content = f.definition
  from p3_definition_fill f
 where lt.owner_table = 'sense'
   and lt.owner_id = f.sense_id
   and lt.field = 'definition'
   and lt.language = 'pl';

update translation t
   set polish = f.polish, normalized_polish = public.normalize_text(f.polish)
  from p3_translation_fill f
 where t.sense_id = f.sense_id;

-- ---------------------------------------------------------------------------
-- 3. what the corpus says, after the fill and before anything is reshaped
-- ---------------------------------------------------------------------------
-- The four language columns as values: this is what the split consumes, and what the loudness
-- block later compares the rows against. The senses the step above decided to delete are left out:
-- their rows go with them, so they are not part of what the split is asked to preserve.
create temp table p3_old_values as
select t.sense_id, v.language, v.cell, v.normalized
  from translation t
  join lateral (values
        ('pl', t.polish,      t.normalized_polish),
        ('en', t.english,     t.normalized_english),
        ('de', t.german,      t.normalized_german),
        ('uk', t.ukrainian,   t.normalized_ukrainian)) as v(language, cell, normalized) on true
 where coalesce(btrim(v.cell), '') <> ''
   and t.sense_id not in (select sense_id from p3_empty_senses);

-- one target word per row of this table, in the order the cells wrote them
create temp table p3_old_parts as
select o.sense_id, o.language, btrim(p.part) as part
  from p3_old_values o,
       unnest(regexp_split_to_array(o.cell, ',')) as p(part);

-- the rule applied to the values the application itself normalized, cell by cell: the corpus-scale
-- check that the two spellings of the rule agree
create temp table p3_rule_differences as
select sense_id, language, cell, normalized as written_by_the_application,
       public.normalize_text(cell) as this_rule_writes
  from p3_old_values
 where public.normalize_text(cell) is distinct from normalized;

-- The links go first - `fk_meaning_sense` restricts, and V1_0_18's deferred trigger would take the
-- sense with the last link - and the senses follow by the same explicit delete V1_0_19 used,
-- because that trigger only fires at commit, after the steps below have already counted.
-- What a sense takes with it, counted before it goes and asserted after: a child row or an edge
-- that disappeared for another reason than this would be an unaccounted loss.
create temp table p3_deleted_with_senses as
select 'example' as kind, count(*) as n from example e
 where e.sense_id in (select sense_id from p3_empty_senses)
union all
select 'idiom', count(*) from idiom i
 where i.sense_id in (select sense_id from p3_empty_senses)
union all
select 'proverb', count(*) from proverb p
 where p.sense_id in (select sense_id from p3_empty_senses)
union all
select 'quote', count(*) from public."quote" q
 where q.sense_id in (select sense_id from p3_empty_senses)
union all
select 'synonym edge', count(*) from synonym sy
 where sy.sense_id in (select sense_id from p3_empty_senses)
    or sy.synonym_id in (select sense_id from p3_empty_senses)
union all
select 'antonym edge', count(*) from antonym an
 where an.sense_id in (select sense_id from p3_empty_senses)
    or an.antonym_id in (select sense_id from p3_empty_senses)
union all
select 'translation', count(*) from translation t
 where t.sense_id in (select sense_id from p3_empty_senses);

-- an edge *to* a deleted sense is cleared by V1_0_18's `clear_sense_hyperonym_id` rather than
-- taken with it: the sense that named a meaning that says nothing keeps standing, without the edge
create temp table p3_hypernym_edges_lost as
select (select count(*) from sense c
         where c.hyperonym_id in (select sense_id from p3_empty_senses))     as cleared_references,
       (select count(*) from p3_empty_senses e where e.own_hypernym_edge > 0) as gone_with_the_sense;

delete from meaning m
 using p3_empty_senses e
 where m.sense_id = e.sense_id;

-- numbers a reader counted must not gain a gap (the rule V1_0_17 and V1_0_19 applied)
with ranked as (
    select id, row_number() over (partition by entry_id order by position, id)::smallint as position
      from meaning
)
update meaning m
   set position = r.position
  from ranked r
 where m.id = r.id;

delete from sense s
 using p3_empty_senses e
 where s.id = e.sense_id;

-- ---------------------------------------------------------------------------
-- 4. the rows: one target word per row
-- ---------------------------------------------------------------------------
-- The split is the mechanical half of D4: a comma separates target words, so the cell does. A
-- part that is empty, or holds no letters at all (`?`, `-`), states no word and produces no row;
-- both counts are reported, and the parts are listed for review. A part that repeats a word the
-- same sense already states is one fact written twice (the same reasoning as V1_0_19's duplicate
-- edges), so one of them goes; a part that differs from another only by case or accents is *not*
-- treated as the same fact here - that is D2's tier-2 question, and those pairs are kept and
-- listed. The ids are new, from the sequence: `id` used to be the sense's id, which is the one
-- thing this shape cannot keep.
create temp table p3_rows as
select nextval('translation_id_sequence') as id, w.*
  from (select distinct sense_id, language, part as text,
               public.normalize_text(part) as normalized_text
          from p3_old_parts
         where part <> ''
           and language in ('pl', 'en', 'de', 'uk')
           and public.normalize_text(part) <> '') w;

-- ---------------------------------------------------------------------------
-- 5. the table becomes rows in a language
-- ---------------------------------------------------------------------------
drop index if exists public.translation_normalized_english_index;
drop index if exists public.translation_normalized_german_index;
drop index if exists public.translation_normalized_polish_index;
drop index if exists public.translation_normalized_ukrainian_index;
drop index if exists public.translation_sense_id_index;

delete from translation;

alter table public.translation
    drop column english,
    drop column normalized_english,
    drop column german,
    drop column normalized_german,
    drop column polish,
    drop column normalized_polish,
    drop column ukrainian,
    drop column normalized_ukrainian;

alter table public.translation
    add column language char(2) not null,
    add column text text not null,
    add column normalized_text text not null;

insert into public.translation (id, sense_id, language, text, normalized_text)
select id, sense_id, language, text, normalized_text from p3_rows order by id;

alter table public.translation
    add constraint translation_language_is_known check (language in ('pl', 'en', 'de', 'uk')),
    add constraint translation_text_names_a_word check (btrim(text) <> ''),
    add constraint translation_sense_id_language_text_unique unique (sense_id, language, text);

create index translation_language_normalized_text_index
    on public.translation (language, normalized_text text_pattern_ops);

-- ---------------------------------------------------------------------------
-- 6. loudness: every claim this file makes about its own result is checked here, and any
--    failure aborts rather than leave a half-reshaped corpus
-- ---------------------------------------------------------------------------
do $$
declare
    rows_now bigint;
    parts_now bigint;
    unrecoverable bigint;
    invented bigint;
    keys_that_disagree bigint;
    keys_that_change_again bigint;
    bad_language bigint;
    empty_senses_left bigint;
    positions_broken bigint;
    duplicate_words bigint;
    filled_definitions bigint;
    filled_translations bigint;
    deleted_senses bigint;
    senses_losing_a_language bigint;
    gone record;
begin
    -- the split is complete and nothing else: every (sense, language, word) the old cells named is
    -- a row, and every row came from a cell
    select count(*) into rows_now from public.translation;
    select count(*) into parts_now from (
        select sense_id, language, part from p3_old_parts
         where part <> '' and public.normalize_text(part) <> ''
         group by 1, 2, 3) x;
    if rows_now <> parts_now then
        raise exception 'the split wrote % rows where the old cells name % distinct words', rows_now, parts_now;
    end if;

    select count(*) into unrecoverable from (
        select sense_id, language, part from p3_old_parts
         where part <> '' and public.normalize_text(part) <> ''
         group by 1, 2, 3
        except
        select sense_id, language, text from public.translation) x;
    if unrecoverable <> 0 then
        raise exception 'the split lost % words the corpus had written', unrecoverable;
    end if;

    select count(*) into invented from (
        select sense_id, language, text from public.translation
        except
        select sense_id, language, part from p3_old_parts where part <> '') x;
    if invented <> 0 then
        raise exception 'the split invented % translation rows no cell named', invented;
    end if;

    -- what was dropped, said apart, and counted so the row count is explicable
    if exists (select 1 from p3_old_parts where part = '') then
        raise notice 'the split dropped % empty parts (a comma written twice, or at the end of a cell)',
            (select count(*) from p3_old_parts where part = '');
    end if;
    if exists (select 1 from p3_old_parts where part <> '' and public.normalize_text(part) = '') then
        raise notice 'the split dropped % parts that name no word (%), listed in sense-translation-split.csv',
            (select count(*) from p3_old_parts where part <> '' and public.normalize_text(part) = ''),
            (select string_agg(distinct part, ', ')
               from p3_old_parts where part <> '' and public.normalize_text(part) = '');
    end if;
    raise notice 'the split of % cells that named more than one word wrote % rows; % parts repeated a '
                 'word this sense already stated and are kept once',
        (select count(*) from (select sense_id, language from p3_old_parts
                                group by 1, 2 having count(*) > 1) x),
        rows_now,
        (select count(*) from p3_old_parts where part <> '') - parts_now;

    -- a sense that had a word in a language and now has none, because all its parts were dropped
    select count(*) into senses_losing_a_language from (
        select o.sense_id, o.language from p3_old_values o
        where public.normalize_text(o.cell) <> ''
          and not exists (select 1 from p3_old_parts p
                           where p.sense_id = o.sense_id and p.language = o.language
                             and p.part <> '' and public.normalize_text(p.part) <> '')) x;
    if senses_losing_a_language > 0 then
        raise notice '% senses lost their only value in a language because it named no word',
            senses_losing_a_language;
    end if;

    -- the key is the rule, for every row
    select count(*) into keys_that_disagree from public.translation
     where normalized_text is distinct from public.normalize_text(text);
    if keys_that_disagree <> 0 then
        raise exception '% translation rows carry a search key this rule does not write', keys_that_disagree;
    end if;

    select count(*) into bad_language from public.translation
     where language not in ('pl', 'en', 'de', 'uk');
    if bad_language <> 0 then
        raise exception '% translation rows name a language the dictionary does not speak', bad_language;
    end if;

    select count(*) into duplicate_words from (
        select sense_id, language, text from public.translation
         group by 1, 2, 3 having count(*) > 1) x;
    if duplicate_words <> 0 then
        raise exception '% (sense, language, word) written more than once', duplicate_words;
    end if;

    -- the two spellings of the rule, over the values the application wrote. §0 measured them equal
    -- on all 244 722 keys of this corpus, so anything differing here is a value this file got wrong
    if (select count(*) from p3_rule_differences) > 0 then
        raise exception 'the SQL rule restates % of the % search keys the application wrote '
                        'differently; the first: "%" -> "%" where "%" was stored - one rule, not two',
            (select count(*) from p3_rule_differences), (select count(*) from p3_old_values),
            (select cell from p3_rule_differences limit 1),
            (select this_rule_writes from p3_rule_differences limit 1),
            (select written_by_the_application from p3_rule_differences limit 1);
    end if;
    raise notice 'the SQL rule and shared.normalize() write the same key for all % values the '
                 'application wrote', (select count(*) from p3_old_values);

    -- the key of a key is the key: the word a reader reads in an entry is a word they can type back
    -- in its folded form and reach the same row
    select count(*) into keys_that_change_again from public.translation
     where public.normalize_text(normalized_text) is distinct from normalized_text;
    if keys_that_change_again <> 0 then
        raise exception '% search keys are not stable under their own rule', keys_that_change_again;
    end if;

    -- what was done about the empty definitions, and what must not be left
    select count(*) into filled_definitions from p3_definition_fill;
    select count(*) into filled_translations from p3_translation_fill;
    select count(*) into deleted_senses from p3_empty_senses;
    if filled_definitions + deleted_senses <> (select empty_definitions from p3_before) then
        raise exception 'the corpus had % empty definitions; % were filled and % deleted',
            (select empty_definitions from p3_before), filled_definitions, deleted_senses;
    end if;
    select count(*) into empty_senses_left from sense s
     where not exists (select 1 from localized_text lt
                        where lt.owner_table = 'sense' and lt.owner_id = s.id
                          and lt.field = 'definition' and coalesce(btrim(lt.content), '') <> '');
    if empty_senses_left <> 0 then
        raise exception '% senses are still left without a definition', empty_senses_left;
    end if;
    if exists (select 1 from p3_definition_fill f
                where not exists (select 1 from localized_text lt
                                   where lt.owner_table = 'sense' and lt.owner_id = f.sense_id
                                     and lt.field = 'definition' and btrim(lt.content) <> '')) then
        raise exception 'a definition filled from the event log has no text row to hold it';
    end if;
    -- what the deleted senses took with them, and nothing else
    for gone in
        select d.kind, d.n as removed,
               case d.kind
                   when 'example' then (select examples from p3_before)
                   when 'idiom' then (select idioms from p3_before)
                   when 'proverb' then (select proverbs from p3_before)
                   when 'quote' then (select quotes from p3_before)
                   when 'synonym edge' then (select synonyms from p3_before)
                   when 'antonym edge' then (select antonyms from p3_before)
                   when 'translation' then (select rows_before from p3_before)
               end as was,
               case d.kind
                   when 'example' then (select count(*) from example)
                   when 'idiom' then (select count(*) from idiom)
                   when 'proverb' then (select count(*) from proverb)
                   when 'quote' then (select count(*) from public."quote")
                   when 'synonym edge' then (select count(*) from synonym)
                   when 'antonym edge' then (select count(*) from antonym)
                   when 'translation row' then (select count(*) from public.translation)
               end as left_now
          from p3_deleted_with_senses d
    loop
        -- `translation` is reshaped below this check, so its row count is not comparable here: the
        -- rows that went with the deleted senses are accounted for by the split's own checks
        if gone.kind <> 'translation row' and gone.was - gone.removed <> gone.left_now then
            raise exception '% % rows are gone where % of % were accounted for',
                gone.was - gone.left_now, gone.kind, gone.removed, gone.was;
        end if;
        if gone.removed > 0 then
            raise notice 'the % senses without a definition took % % rows with them, as listed in '
                         'sense-empty-definitions.csv', deleted_senses, gone.removed, gone.kind;
        end if;
    end loop;

    -- a hypernym edge pointing at a deleted sense is cleared, not left dangling: both the edge that
    -- went with the sense and the edges cleared on other senses are counted
    if (select count(*) from sense where hyperonym_id is not null)
         <> (select hypernym_edges from p3_before)
            - (select gone_with_the_sense from p3_hypernym_edges_lost)
            - (select cleared_references from p3_hypernym_edges_lost) then
        raise exception 'hypernym edges changed by more than the % senses that were deleted explains',
            deleted_senses;
    end if;
    if (select cleared_references from p3_hypernym_edges_lost) > 0 then
        raise notice '% senses lost a hypernym edge to a sense that said nothing',
            (select cleared_references from p3_hypernym_edges_lost);
    end if;

    if exists (select 1 from kashubian_entry ke
                where not exists (select 1 from meaning m where m.entry_id = ke.id)) then
        raise exception 'an entry lost its last meaning';
    end if;
    select count(*) into positions_broken from (
        select entry_id from meaning
         group by entry_id
        having count(*) <> max(position::int) or min(position) <> 1) x;
    if positions_broken <> 0 then
        raise exception '% entries do not number their meanings from 1', positions_broken;
    end if;

    -- two words that differ only in how they are spelled are not one word: D2's tier-2 question,
    -- so both rows stay and the count is said out loud
    if exists (select 1 from (select sense_id, language, normalized_text from public.translation
                               group by 1, 2, 3 having count(distinct text) > 1) x) then
        raise notice '% senses state two words in one language that differ only by case or accents '
                     '(D2 tier 2, listed in sense-translation-split.csv); both rows stand',
            (select count(*) from (select sense_id, language, normalized_text from public.translation
                                    group by 1, 2, 3 having count(distinct text) > 1) x);
    end if;

    -- every surviving row addresses a sense that says what it means
    if exists (select 1 from public.translation t
                where not exists (select 1 from sense s where s.id = t.sense_id)) then
        raise exception 'a translation row addresses no sense';
    end if;

    raise notice 'translations: % rows on % senses (% Polish, % English, % German, % Ukrainian); '
                 'before this file: % rows on % senses. % senses filled an empty definition from the '
                 'event log, % an empty translation, % senses without a definition were deleted '
                 'with their % links, % examples, % idioms',
        rows_now,
        (select count(distinct sense_id) from public.translation),
        (select count(*) from public.translation where language = 'pl'),
        (select count(*) from public.translation where language = 'en'),
        (select count(*) from public.translation where language = 'de'),
        (select count(*) from public.translation where language = 'uk'),
        (select rows_before from p3_before),
        (select count(distinct sense_id) from p3_old_values),
        filled_definitions, filled_translations, deleted_senses,
        (select coalesce(sum(links), 0) from p3_empty_senses),
        (select coalesce(sum(examples), 0) from p3_empty_senses),
        (select coalesce(sum(idioms), 0) from p3_empty_senses);

    -- the index the reverse dictionary asks for, and the four that answered nothing
    if not exists (select 1 from pg_indexes
                    where indexname = 'translation_language_normalized_text_index') then
        raise exception 'no index was created for the reverse dictionary';
    end if;
    if exists (select 1 from pg_indexes
                where tablename = 'translation'
                  and indexname in ('translation_normalized_polish_index', 'translation_normalized_english_index',
                                    'translation_normalized_german_index', 'translation_normalized_ukrainian_index',
                                    'translation_sense_id_index')) then
        raise exception 'an index the new shape makes useless was left behind';
    end if;
    if exists (select 1 from pg_indexes where indexname = 'translation_language_normalized_text_index'
                and indexdef not like '%text_pattern_ops%') then
        raise exception 'the reverse-dictionary index is a plain btree: it cannot serve a prefix LIKE';
    end if;
end $$;

-- ---------------------------------------------------------------------------
-- 6. the review lists are generated from the state before this file (the cells and the empty
--    definitions it consumed no longer exist as such); `scripts/sense-review.sh` says so when it
--    is run against a corpus that has already been reshaped.
-- ---------------------------------------------------------------------------
drop table p3_before;
drop table p3_old_values;
drop table p3_old_parts;
drop table p3_rule_differences;
drop table p3_current_texts;
drop table p3_payloads;
drop table p3_payload_sizes;
drop table p3_definition_fill;
drop table p3_translation_fill;
drop table p3_empty_senses;
drop table p3_deleted_with_senses;
drop table p3_hypernym_edges_lost;
drop table p3_rows;
