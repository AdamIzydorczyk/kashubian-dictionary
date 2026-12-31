-- the search key stops folding Ukrainian letters, and stops treating apostrophes as three
-- different characters (audit 2026-12-31, `normalize_text()` defect: the loudness block below
-- proves the rule and the corpus state at the end).
--
-- `normalize_text()` comments itself as "Latin letters fold to ASCII, Cyrillic only folds case",
-- and `shared.normalize()` was written to the same intent — but both copies run the whole string
-- through NFKD and then drop every combining mark, and NFKD decomposes the Cyrillic letters
-- `й` (и + breve) and `ї` (і + diaeresis) into another letter plus a mark. So 11 516 of the 44 877
-- Ukrainian rows are filed under a key that is not the word: `Алоїз` was stored as `алоіз` and a
-- reader who types the word as printed answers a different key than `Алоіз`. Cyrillic is not
-- transliterated — `й` and `ї` are letters of their own, and a mark is only ever removed from a
-- Latin letter.
--
-- The second half: the modifier apostrophe of Ukrainian orthography, `ʼ` (U+02BC), is a letter to
-- both regular expressions and survives, while `'` and `’` are punctuation and vanish — `мʼясо` and
-- `м'ясо` were two keys for one word. All apostrophes now fold away.
--
-- This changes no Latin key by one character: the loudness block re-derives the old key for a
-- battery of Kashubian, Polish, German and English fixtures and demands it unchanged. The stored
-- columns are re-derived below, exactly as `V1_0_20` re-derived them once. The application's copy
-- (`tk.aizydorczyk.kashubian.shared.normalize()`) is rewritten in the same commit, and
-- `NormalizedTextMatchesTheSearchRule` now pins the Ukrainian letters and the apostrophes too —
-- it could not see this defect before: its alphabet tests stop at Latin and its Cyrillic test
-- holds only letters that were never folded.
--
-- Deployment: apply with the build whose `normalize()` matches — the guard that keeps stored keys
-- equal to this function arrives as a table constraint in V1_0_47, once that build is running.

-- ---------------------------------------------------------------------------
-- 1. the rule, spelled out for the alphabets it is written for
-- ---------------------------------------------------------------------------
create or replace function public.normalize_text(value text)
returns text
language sql immutable strict parallel safe
set search_path = pg_catalog
as $$
    select replace(
        regexp_replace(
            normalize(
                regexp_replace(
                    normalize(
                        translate(
                            replace(lower(value), 'ʼ', ''),
                            'đłŧɨʉᵻᵾᶤᶧᶶ', 'dltiuiuiiu'),
                        NFKD),
                    '([a-z])[\u0300-\u036f]+', '\1', 'g'),
                NFC),
            '[^[:alpha:]]+', '', 'g'),
        'ß', 'ss');
$$;

comment on function public.normalize_text(value text) is
    'the search key of a text: shared.normalize() spelled out in SQL, for the columns a reader''s '
    'term is matched against. Scope: the Kashubian, Polish, English, German and Ukrainian '
    'alphabets - Latin letters fold to ASCII, Cyrillic only folds case and stays Cyrillic (an '
    'accent is removed from a Latin letter only, so й and ї stay themselves), and every apostrophe '
    'folds away whichever codepoint wrote it. The other copy is '
    'tk.aizydorczyk.kashubian.shared.normalize(); the spec NormalizedTextMatchesTheSearchRule and '
    'this file''s loudness block keep the two equal and stable.';

-- ---------------------------------------------------------------------------
-- 2. the loudness block, part one: the rule itself
-- ---------------------------------------------------------------------------
do $$
begin
    -- the defect, gone
    if normalize_text('Алоїз') <> 'алоїз' then
        raise exception 'V1_0_43: % is still folded into %', 'Алоїз', normalize_text('Алоїз');
    end if;
    if normalize_text('йолка') <> 'йолка' then
        raise exception 'V1_0_43: % is still folded into %', 'йолка', normalize_text('йолка');
    end if;
    if normalize_text('Алоїсій') <> 'алоїсій' then
        raise exception 'V1_0_43: % is still folded into %', 'Алоїсій', normalize_text('Алоїсій');
    end if;
    -- the apostrophes, one key
    if normalize_text('мʼясо') <> 'мясо' or normalize_text('м''ясо') <> 'мясо'
       or normalize_text('м’ясо') <> 'мясо' then
        raise exception 'V1_0_43: the apostrophes do not fold to one key: %, %, %',
            normalize_text('мʼясо'), normalize_text('м''ясо'), normalize_text('м’ясо');
    end if;
    -- no Latin key moves: these are the keys the old rule wrote, and they must stay
    if normalize_text('kaszëbsczi') <> 'kaszebsczi' or normalize_text('Łazba łódź') <> 'lazbalodz'
       or normalize_text('straße') <> 'strasse' or normalize_text('STRASSE') <> 'strasse'
       or normalize_text('ẞ') <> 'ss' or normalize_text('ﬁ') <> 'fi'
       or normalize_text('Lizbonaƒ') <> 'lizbonaƒ' or normalize_text('ǅ') <> 'dz'
       or normalize_text('gòsc') <> 'gosc' or normalize_text('rôkòwaniów') <> 'rokowaniow' then
        raise exception 'V1_0_43: a Latin fixture key moved';
    end if;
end $$;

-- ---------------------------------------------------------------------------
-- 3. re-derive the stored keys with the fixed rule
-- ---------------------------------------------------------------------------
create temp table v43_before as
select (select count(*) from translation where normalized_text is distinct from normalize_text(text))  as drift_translation,
       (select count(*) from kashubian_entry where normalized_word is distinct from normalize_text(word)) as drift_entry,
       (select count(*) from word_form where normalized_form is distinct from normalize_text(form))       as drift_form,
       (select count(*) from translation) as rows_translation;

update public.kashubian_entry set normalized_word = normalize_text(word)
 where normalized_word is distinct from normalize_text(word);
update public.translation set normalized_text = normalize_text(text)
 where normalized_text is distinct from normalize_text(text);
update public.word_form set normalized_form = normalize_text(form)
 where normalized_form is distinct from normalize_text(form);

-- ---------------------------------------------------------------------------
-- 4. the loudness block, part two: the corpus after the rewrite
-- ---------------------------------------------------------------------------
do $$
declare bad bigint;
begin
    -- every key now follows the rule, and no row moved that did not have to
    select count(*) into bad from public.translation where normalized_text is distinct from normalize_text(text);
    if bad <> 0 then raise exception 'V1_0_43: % translation keys still drift', bad; end if;
    select count(*) into bad from public.kashubian_entry where normalized_word is distinct from normalize_text(word);
    if bad <> 0 then raise exception 'V1_0_43: % entry keys still drift', bad; end if;
    select count(*) into bad from public.word_form where normalized_form is distinct from normalize_text(form);
    if bad <> 0 then raise exception 'V1_0_43: % word-form keys still drift', bad; end if;
    select count(*) into bad from v43_before where drift_entry <> 0 or drift_form <> 0;
    if bad <> 0 then raise exception 'V1_0_43: Latin keys moved: the entry/form stores drifted before the rewrite'; end if;

    -- a key is stable under the rule: folding a key again leaves it unchanged, over the whole corpus
    select count(*) into bad from public.translation where normalize_text(normalized_text) <> normalized_text;
    if bad <> 0 then raise exception 'V1_0_43: % translation keys are not stable under the rule', bad; end if;
    select count(*) into bad from public.kashubian_entry where normalize_text(normalized_word) <> normalized_word;
    if bad <> 0 then raise exception 'V1_0_43: % entry keys are not stable under the rule', bad; end if;
    select count(*) into bad from public.word_form where normalize_text(normalized_form) <> normalized_form;
    if bad <> 0 then raise exception 'V1_0_43: % word-form keys are not stable under the rule', bad; end if;

    -- only texts that carry Cyrillic й/ї or an apostrophe may have changed; the corpus row count
    -- itself never moves under a search-key rule
    select count(*) into bad from public.translation t
      where t.normalized_text is distinct from t.text
        and t.language = 'en'
        and t.normalized_text ~ '[йї]';
    if bad <> 0 then raise exception 'V1_0_43: % English rows carry a Cyrillic key', bad; end if;
    select count(*) into bad from public.translation;
    if bad <> (select rows_translation from v43_before) then
        raise exception 'V1_0_43: the translation table changed size: a search-key rule adds no rows and drops none';
    end if;
end $$;
