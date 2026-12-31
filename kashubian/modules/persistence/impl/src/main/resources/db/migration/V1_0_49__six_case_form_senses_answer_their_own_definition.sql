-- six senses that were stating one word and answering another, ruled on one by one by the owner
-- (class 2 of the 2026-12-31 audit, `db/audit/case-forms-stored-as-lemmas.csv`; the rulings are
-- recorded in that sheet's verdict column and §5.1 of the audit is where the class comes from).
--
-- The class claim itself did not survive measuring it, and this file changes none of what it
-- claimed. It said 101 entries are inflected case forms stored as lemmas. Measured against the
-- live corpus, each of those entries is what the source dictionary deliberately stores: 30 are
-- possessive adjectives (`kanoników` „należący do kanonika", `tatów`, `sënów`, `Jelžczin` — a real
-- Kashubian lexeme class, and the schema has the POS `INFLECTIV_ADJECTIVE` exactly for it), 13 are
-- frozen instrumental adverbs and prepositions (`zëmą`, `drogą`, `nocą`, `górą`), 6 are the names
-- of the cases themselves (`winowôcz`, `dôwôcz`, `rodzôcz`, `môlnik`, `nôrzãdzôcz` — the „case"
-- wording in their glosses is the meaning), 6 are pronoun forms, 6 are phrases (`brat ze sostrą`),
-- and the rest are separate words that merely look like a form. The form records the claim saw are
-- also already stored where forms belong: 19 of the headwords are registered in `word_form` under
-- their lemma, which is why searching the form finds the lemma today. Two sub-claims died the same
-- way: the 47 `(genitive … of X)` notes name the *Polish pivot* word (`bydło`, `papieros`, `śnieg`,
-- `żołnierz`), not the Kashubian headword — they are the source dictionary's grammar notes; and
-- `SUSPECT_POLISH_INSTRUMENTAL_TYPO_ON_NOUN` is answered by the corpus's own convention, 4023
-- feminine instrumental forms ending in `-ą` against 42 in `-ã`.
--
-- What measuring the class did find was six senses whose answer rows describe a *different* word
-- from the one their own definition defines — a real lexeme with a form record of a homophonous
-- word merged into one sense. The owner ruled on each of the six (2026-12-31):
--
--   1. `klapsa` (entry 29527, sense 34611) is defined as a variety of pear and attested by its own
--      example („Pòsadzôł w ògrodze klapsë"), but answered with Polish *klaps* (a slap) in its
--      genitive: ruled „re-answer with the pear variety".
--   2. `kòta` (entry 30981, sense 36809) is defined as the height of a point on a map and answered
--      with Polish *kota* (cat, genitive/accusative, plus the idiom *mieć kota*): ruled „re-answer
--      with the altitude". The wording was then corrected mid-ruling: „wysokość bezwzględna (n.p.m.)"
--      was rejected because the definition says *nad przyjętym punktem odniesienia* — an assumed
--      reference point, of which sea level is only one instance — and the answer now comes from the
--      definition's own words, which already name the Polish term *rzędna*.
--   3. `rodzëca` (entry 9134, sense 10432) is defined as „Matka dla dziecka" and carries two
--      attested examples („Bòga Rodzëca", „Mòja rodzëca mia wnetkã 40 lat…"), but was answered with
--      Polish *rodzica* in its genitive: ruled „keep the definition, answer mother/parent".
--   4. `czechla` (entry 25712, sense 29698) is a word of its own, from the verb *czechlac* (to
--      rub), with an example („Wejle, co ta czechla sã tak czechli"); its pl answers (`bydle`,
--      `koń lub świnia`) match the definition, only the en row carried a Polish form note: ruled
--      „keep the entry, fix the en wording".
--   5. `kòtczi` (entry 15483, sense 17617) is willow catkins, attested in an Easter-basket example.
--      Its `pl:bazie` and `uk:котику` are deliberately in the same case as the headword — an answer
--      in the form the dictionary is being asked about — and are kept: ruled „keep, drop only the
--      note". (Its `word_form` hit is `kôtka` „a small wooden building", an unrelated meaning.)
--   6. `kłosë` (entry 29651, sense 34770) is the one entry of the class that states no meaning its
--      lemma does not: its definition is the meaning of `kłos` (1183). Ruled „move the sense under
--      `kłos`" — it becomes `kłos`'s second sense, keeping the collective/poetic labels its answers
--      already carry, its example („Kłosë latos piãkno ùrosłë") follows the sense, and the entry goes.
--      Stripping `; locative of kłos` from its en row is the symmetric half of ruling 5: under
--      `kłos` that note would refer to its own headword.
--
-- Deleting entry 29651 costs no content and no searchable form, and this file asserts both: every
-- one of its paradigm rows (`kłosë`, `kłosóm`, `kłosów`, `kłosama`, `kłosach`) already exists under
-- `kłos`, and nothing else in the corpus refers to it. The other five entries keep their headword,
-- definition, examples and paradigms; only their answer rows change.
--
-- As in every data migration since `9a3419f`: content is matched by (sense, language, text), never
-- by row id; the preconditions re-measure what was measured on 2026-12-31 and the file stops if the
-- corpus does not look as it did when it was ruled; a schema holding none of these rows (CI, a
-- spec's Testcontainers database) matched nothing and every block returns before spending anything.

-- ---------------------------------------------------------------------------
-- 0. the six senses, the fifteen rows, and what must be true to rule on them
-- ---------------------------------------------------------------------------
create temp table v49_sense (sense_id bigint, entry_id bigint, word text);
insert into v49_sense (sense_id, entry_id, word) values
    (34611, 29527, 'klapsa'),
    (36809, 30981, 'kòta'),
    (10432,  9134, 'rodzëca'),
    (29698, 25712, 'czechla'),
    (17617, 15483, 'kòtczi'),
    (34770, 29651, 'kłosë');

-- what the ruled answers are now, and what each ruling said they must say
create temp table v49_gloss (sense_id bigint, language text, old_text text, new_text text);
insert into v49_gloss (sense_id, language, old_text, new_text) values
    -- 1. klapsa: the pear, in four languages
    (34611, 'de', 'Klaps (Genitiv/Akkusativ)',
            'Klapsa (Birnensorte)'),
    (34611, 'en', 'genitive/accusative singular of klaps (a spank)',
            'Klapsa (a variety of pear)'),
    (34611, 'pl', 'klapsa',
            'klapsa (odmiana gruszy)'),
    (34611, 'uk', 'ляпаса (род./знах. відм. від klaps)',
            'Клапса (сорт груш)'),
    -- 2. kòta: the height on the map, in the definition's own words
    (36809, 'de', 'Katze (Genitiv/Akkusativ); Tick/Spleen (mieć kota)',
            'Höhe (Höhenangabe auf einer Karte)'),
    (36809, 'en', 'genitive/accusative singular of kot (cat); craze/obsession (mieć kota)',
            'altitude; elevation (a height shown on a map)'),
    (36809, 'pl', 'kota',
            'wysokość (na mapie); rzędna wysokości'),
    (36809, 'uk', 'кота (род./знах. відм. від kot)',
            'висота (на карті); відмітка висоти'),
    -- 3. rodzëca: mother, and the parent sense of rodzëc kept as its own word
    (10432, 'de', 'Elternteil (Genitiv/Akkusativ)',
            'Mutter; Elternteil'),
    (10432, 'en', 'parent (genitive/accusative singular of rodzic)',
            'mother; parent'),
    (10432, 'pl', 'rodzica',
            'matka; rodzicielka'),
    (10432, 'uk', 'одного з батьків',
            'матір; батько'),
    -- 4. czechla: what the definition says, not the Polish form
    (29698, 'en', 'cattle (locative singular of bydło)',
            'an animal that rubs itself against things (cattle, horse or pig)'),
    -- 5. kòtczi: only the note goes; the answers-in-the-same-case stay as ruled
    (17617, 'en', 'catkin (dative/locative)',
            'catkins; pussy willow'),
    -- 6. kłosë: the note would refer to its own headword once the sense moves under kłos
    (34770, 'en', 'ears of grain (collective, archaic/poetic); locative of kłos',
            'ears of grain (collective, archaic/poetic)');

-- the counts this file must leave, and every answer row it must leave byte for byte
create temp table v49_state as
select (select count(*) from public.kashubian_entry)     as entries,
       (select count(*) from public.sense)               as senses,
       (select count(*) from public.translation)         as rows_all,
       (select count(*) from public.word_form)           as forms,
       (select count(*) from public.word_form where kashubian_entry_id = 29651) as klose_forms,
       (select count(*) from public.meaning)             as meanings;

create temp table v49_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v49_gloss g
                    where g.sense_id = t.sense_id and g.language = t.language and g.old_text = t.text);

do $do$
declare c bigint;
begin
    -- a schema that holds none of the ruled senses (CI, a spec's Testcontainers database):
    -- nothing was measured, nothing is ruled here
    if not exists (select 1 from public.sense where id in (select sense_id from v49_sense))
        then return;
    end if;

    -- the six senses are under the entries the rulings were written about, as their single meaning
    select count(*) into c from v49_sense x
      join public.meaning m on m.sense_id = x.sense_id and m.entry_id = x.entry_id and m."position" = 1
      join public.kashubian_entry e on e.id = x.entry_id and e.word = x.word;
    if c <> 6 then raise exception 'v49: % of the six ruled senses sit as measured under their entry, expected 6', c; end if;

    -- what each ruled sense is defined as, because the ruling answered *that* definition
    select count(*) into c from public.localized_text lt
      join v49_sense x on x.sense_id = lt.owner_id
     where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
       and ((lt.owner_id = 34611 and lt.content like '%Odmiana gruszy%')
         or (lt.owner_id = 36809 and lt.content like '%wysokość punktu nad przyjętym punktem%')
         or (lt.owner_id = 10432 and lt.content like '%Matka dla dziecka%')
         or (lt.owner_id = 29698 and lt.content like '%Bydle, koń lub świnia%')
         or (lt.owner_id = 17617 and lt.content like '%Gałązki wierzby%')
         or (lt.owner_id = 34770 and lt.content like '%Kłosy, rzadziej pojedynczy kłos%'));
    if c <> 6 then raise exception 'v49: % of the six ruled definitions are the measured ones, expected 6', c; end if;

    -- all fifteen ruled answers exist, each exactly once, so the rewrite set is exact
    select count(*) into c from v49_gloss g
      join public.translation t on t.sense_id = g.sense_id and t.language = g.language and t.text = g.old_text;
    if c <> 15 then raise exception 'v49: % of the fifteen ruled answer rows matched, expected all', c; end if;
    select count(*) into c from (
        select g.sense_id, g.language, g.old_text from v49_gloss g
        join public.translation t on t.sense_id = g.sense_id and t.language = g.language and t.text = g.old_text
        group by 1, 2, 3 having count(*) > 1) d;
    if c <> 0 then raise exception 'v49: % ruled answers match more than one row', c; end if;
    -- an answer must not be re-written into a text the sense already holds
    select count(*) into c from v49_gloss g join public.translation t
        on t.sense_id = g.sense_id and t.language = g.language and t.text = g.new_text;
    if c <> 0 then raise exception 'v49: % of the new answers are already on the sense', c; end if;

    -- 6 needs its target and its guarantee: kłos holds one meaning, holds every form kłosë holds,
    -- and nothing else in the corpus refers to the entry being removed
    select count(*) into c from public.kashubian_entry e
      join public.meaning m on m.entry_id = e.id and m."position" = 1 and m.sense_id = 1363
     where e.id = 1183 and e.word = 'kłos';
    if c <> 1 then raise exception 'v49: kłos (1183) is not the single-meaning entry the move was measured against (% rows matched)', c; end if;
    if (select count(*) from public.meaning where entry_id = 1183) <> 1 then
        raise exception 'v49: kłos no longer holds exactly one meaning';
    end if;
    select count(*) into c from public.word_form d
     where d.kashubian_entry_id = 29651 and d.slot <> 'word'
       and not exists (select 1 from public.word_form k
                        where k.kashubian_entry_id = 1183 and k.slot = d.slot and k.form = d.form);
    if c <> 0 then raise exception 'v49: % of kłosë''s forms are not already recorded under kłos, so removing the entry would lose them', c; end if;
    select count(*) into c from public.kashubian_entry where base_id = 29651;
    if c <> 0 then raise exception 'v49: % entries are built on kłosë', c; end if;
    select count(*) into c from public.other where kashubian_entry_id = 29651;
    if c <> 0 then raise exception 'v49: % other-word rows point at kłosë', c; end if;
    select count(*) into c from public.sound_file where kashubian_entry_id = 29651;
    if c <> 0 then raise exception 'v49: % sound files belong to kłosë', c; end if;
    select count(*) into c from public.synonym s
     where s.sense_id = 34770 or s.synonym_id = 34770;
    if c <> 0 then raise exception 'v49: % synonym rows involve the sense being moved', c; end if;
    select count(*) into c from public.antonym a
     where a.sense_id = 34770 or a.antonym_id = 34770;
    if c <> 0 then raise exception 'v49: % antonym rows involve the sense being moved', c; end if;
    select count(*) into c from public.sense where hyperonym_id = 34770;
    if c <> 0 then raise exception 'v49: % senses hang their hyperonym on the sense being moved', c; end if;
    -- the example sentence is part of the sense and must travel with it
    if not exists (select 1 from public.example where id = 37831 and sense_id = 34770) then
        raise exception 'v49: the kłosë example sentence moved before the move';
    end if;
    -- the five kept entries must keep what they are: their own paradigm rows
    select count(*) into c from (select x.entry_id from v49_sense x
                                 join public.word_form w on w.kashubian_entry_id = x.entry_id
                                where x.entry_id <> 29651 group by 1 having count(*) >= 1) k;
    if c <> 5 then raise exception 'v49: % of the five kept entries still hold their own word forms, expected 5', c; end if;
    raise notice 'v49: six case-form senses measured against live rows as ruled';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the answers that state the meaning their own definition defines
-- ---------------------------------------------------------------------------
update public.translation t
   set text = g.new_text, normalized_text = public.normalize_text(g.new_text)
  from v49_gloss g
 where t.sense_id = g.sense_id and t.language = g.language and t.text = g.old_text;

-- ---------------------------------------------------------------------------
-- 2. kłosë stops being a headword: its sense becomes kłos's second meaning
-- ---------------------------------------------------------------------------
do $do$
begin
    if not exists (select 1 from public.kashubian_entry where id = 29651) then return; end if;

    -- the meaning row keeps its id and travels; it is not a second copy of the sense
    update public.meaning set entry_id = 1183, "position" = 2
     where sense_id = 34770 and entry_id = 29651;

    if (select count(*) from public.meaning where entry_id = 29651) <> 0 then
        raise exception 'v49: kłosë still holds a meaning after the move';
    end if;
    delete from public.kashubian_entry where id = 29651;

    raise notice 'v49: kłosë is no longer an entry; its sense 34770 is now kłos''s second meaning';
end
$do$;

-- ---------------------------------------------------------------------------
-- 3. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from v49_sense x join public.sense s on s.id = x.sense_id) then return; end if;

    -- the counts the rulings predict: one headword less, no sense or answer lost, only its forms
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v49_state) - 1 then
        raise exception 'v49: % entries, expected %', c, (select entries from v49_state) - 1;
    end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v49_state) then
        raise exception 'v49: % senses, expected % unchanged', c, (select senses from v49_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v49_state) then
        raise exception 'v49: % answer rows, expected % unchanged', c, (select rows_all from v49_state);
    end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v49_state) then
        raise exception 'v49: % meaning rows, expected % unchanged', c, (select meanings from v49_state);
    end if;
    select count(*) into c from public.word_form;
    if c <> (select forms - klose_forms from v49_state) then
        raise exception 'v49: % word-form rows, expected % — the % rows of the removed headword and no others',
                c, (select forms - klose_forms from v49_state), (select klose_forms from v49_state);
    end if;

    -- every ruled answer now says what was ruled, with a key that matches it
    select count(*) into c from v49_gloss g
      join public.translation t on t.sense_id = g.sense_id and t.language = g.language
     where t.text = g.new_text and t.normalized_text = public.normalize_text(g.new_text);
    if c <> 15 then raise exception 'v49: % of the fifteen answers state the ruled text, expected all', c; end if;
    select count(*) into c from public.translation t join v49_gloss g
        on t.sense_id = g.sense_id and t.language = g.language and t.text = g.old_text;
    if c <> 0 then raise exception 'v49: % ruled-away answers remain on their sense', c; end if;

    -- the senses the rulings kept are still the entries they were, with their definitions
    select count(*) into c from v49_sense x
      join public.kashubian_entry e on e.id = x.entry_id and e.word = x.word
      join public.meaning m on m.entry_id = e.id and m.sense_id = x.sense_id
     where x.entry_id <> 29651;
    if c <> 5 then raise exception 'v49: % of the five kept entries are still there as ruled, expected 5', c; end if;
    select count(*) into c from public.localized_text lt
      join v49_sense x on x.sense_id = lt.owner_id
     where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl';
    if c <> 6 then raise exception 'v49: % of the six senses still state their definition, expected 6', c; end if;

    -- 4 and 5's no-actions: the answers-in-the-same-case the owner ruled to keep are untouched
    select count(*) into c from public.translation where sense_id = 17617
      and (language, text) in (('de','Kätzchen'),('pl','bazie'),('uk','котику'));
    if c <> 3 then raise exception 'v49: % of the kòtczi same-case answers survive as ruled, expected 3', c; end if;
    select count(*) into c from public.translation where sense_id = 29698
      and (language, text) in (('de','Vieh'),('pl','bydle'),('pl','koń lub świnia'),('uk','худоба'));
    if c <> 4 then raise exception 'v49: % of the czechla answers survive as ruled, expected 4', c; end if;

    -- 1 and 2 keep the content that proves the words are real: their example sentences
    if not exists (select 1 from public.example where id = 37741 and sense_id = 34611) then
        raise exception 'v49: the klapsa example moved';
    end if;
    if (select count(*) from public.example where sense_id = 10432) <> 2 then
        raise exception 'v49: the rodzëca examples moved';
    end if;

    -- 6: kłos now owns the collective sense, in the order the move put it in
    select count(*) into c from public.meaning
     where entry_id = 1183 and (sense_id, "position") in ((1363, 1), (34770, 2));
    if c <> 2 then raise exception 'v49: kłos does not hold its own sense and the collective one, got %', c; end if;
    if exists (select 1 from public.kashubian_entry where id = 29651) then
        raise exception 'v49: the kłosë entry survived the ruling that removed it';
    end if;
    if exists (select 1 from public.word_form where kashubian_entry_id = 29651) then
        raise exception 'v49: kłosë still has word-form rows of its own';
    end if;
    -- the search route the claim said would be lost is measured and still there, exactly the three
    -- plural forms it was before: kłosë as nominative, accusative and vocative plural
    select count(*) into c from public.word_form
     where kashubian_entry_id = 1183 and normalized_form = public.normalize_text('kłosë');
    if c <> 3 then raise exception 'v49: kłos answers % forms of kłosë, expected the 3 it held before', c; end if;
    if not exists (select 1 from public.example x
                     join public.meaning m on m.sense_id = x.sense_id and m.entry_id = 1183
                    where x.id = 37831) then
        raise exception 'v49: the kłosë example did not travel with the sense to kłos';
    end if;

    -- nothing outside the ruled rows changed, byte for byte (the v42 and v48 proof)
    select count(*) into c from v49_untouched u join public.translation t using (id)
     where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
        or t.sense_id is distinct from u.sense_id or t.language is distinct from u.language;
    if c <> 0 then raise exception 'v49: % answer rows outside the rulings changed', c; end if;
    select count(*) into c from v49_untouched u
     where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v49: % answer rows outside the rulings disappeared', c; end if;

    raise notice 'v49: six ruled senses re-answered in fifteen rows, kłosë moved under kłos and its redundant headword removed; entries % senses % answers % forms %',
            (select count(*) from public.kashubian_entry),
            (select count(*) from public.sense),
            (select count(*) from public.translation),
            (select count(*) from public.word_form);
end
$do$;
