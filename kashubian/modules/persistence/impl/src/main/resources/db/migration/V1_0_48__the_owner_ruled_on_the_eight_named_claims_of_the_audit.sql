-- the owner's rulings on the eight individually-named claims of the 2026-12-31 audit
-- (sheet `db/audit/audit-targeted-claims.csv`, ruled 2026-12-31 after each was re-verified
-- against the live corpus at 1.0.47 — the rulings are quoted there, and §5.1 of the audit
-- `../kashubian_dictionary_database_audit.md` is where the claims come from):
--
--   1. strzôłka (entry 19148) carries the augit mineral definition (sense 21670), which belongs
--      to no fossil: ruled "new entry, move it". The headword `augit` is stated by the sense's
--      own pl gloss (`augit`), and its en/de/uk answers (augite/Augit/авгіт) are already rows.
--   2. wilczôszk (sense 8156) means a diminutive of *wilk* but is glossed `good wolf` in every
--      language but pl: ruled "re-gloss". The en answer becomes `little wolf; wolf cub`, and the
--      de/uk answers and the pl row `dobry wilk` follow that meaning; the adjective-only rows
--      `mały` and `piękny` — leftovers of the merged pile the audit quoted — go, and `wilczek`
--      stays.
--   3. niwetka (sense 7482): the merged pile is gone and gloss matches definition — closed, no
--      action, and this file asserts it still so.
--   4. wierã (sense 7931) is defined as a particle of presumption, and its de/uk answers say
--      presumption, but its en gloss and three pl rows say certainty: ruled "the definition is
--      right". The en answer becomes `probably, I think`; `prawdziwie`, `zaiste`, `zaprawdę`
--      go, and `bodaj` — which does carry the presumption — stays.
--   5. wicczi/wicka (senses 7801 'Poprzednio…' and 7811 'Najczęściej…') each hold the *other's*
--      answers: both carry the same en, pl, de and uk rows, so each sense contradicts its own
--      definition in some language. Ruled for 7801 ("re-gloss en"); completing the ruling is the
--      symmetric half: `zazwyczaj`/`zwykle` leave 7801 (they are 7811's meaning), `dawniej`/`ongi`
--      leave 7811, 7801's en says `formerly, once`, and 7811's de/uk — which still said
--      `früher; ehemals`/`раніше; давніше` — say `meistens; gewöhnlich`/`зазвичай; звичайно`.
--   6. aplikacjô holding the fingering sense (28708): ruled "keep it" — the corpus attests the
--      use in its own example sentence („W granim na klawirze aplikacjô je jednym z wôżnëch
--      cwiczënków"), so the claim is withdrawn; pôlcowanié (17463) stays the other headword of
--      the meaning. This file only asserts the pair survives as ruled.
--   7. Ateńczik (entry 19095): the two senses are *not* identical — one is the city's inhabitant,
--      the other the ancient state's, and the entry's example sentence belongs to the ancient
--      one — so the duplicate claim is a false positive and both senses stay. The missing
--      feminine is real: ruled "add" — a new `Ateńczka` entry with one sense modelled on 21613,
--      answered pl/en/de/uk.
--   8. Agùstina (entry 15837) states two different given names: ruled "split". The headword
--      `Augustyna` gets its own entry, and sense 18884 — whose pl gloss already *is*
--      `Augustyna` — moves under it; Agùstina keeps only the Augusta sense.
--
-- The sense/entry ids above are the audit's targets, but every content change is matched by
-- (sense, language, text), never by row id, and the preconditions re-measure what was measured
-- on 2026-12-31 — the file stops if the corpus does not look as it did when it was ruled.
-- A schema that holds none of these rows (CI, a spec's Testcontainers database) matched nothing
-- and every block returns before spending anything.

-- ---------------------------------------------------------------------------
-- 0. what must be there to rule on, and the counts it must not disturb
-- ---------------------------------------------------------------------------
create temp table v48_state as
select (select count(*) from public.kashubian_entry)                as entries,
       (select count(*) from public.sense)                          as senses,
       (select count(*) from public.translation)                    as rows_all,
       (select count(*) from public.kashubian_entry
         where id in (19148, 15837, 19095))                         as target_entries,
       (select count(*) from public.sense
         where id in (21670, 8156, 7931, 7801, 7811, 18052, 18884)) as target_senses;

-- every answer row the ruling touches, matched by content as always
create temp table v48_touch (sense_id bigint, language text, text text, act text);
insert into v48_touch (sense_id, language, text, act) values
    (8156, 'en', 'good wolf',                              'rewrite'),
    (8156, 'de', 'guter Wolf',                             'rewrite'),
    (8156, 'uk', 'добрий вовк',                            'rewrite'),
    (8156, 'pl', 'dobry wilk',                             'rewrite'),
    (8156, 'pl', 'piękny',                                 'delete'),
    (8156, 'pl', 'mały',                                   'delete'),
    (7931, 'en', 'truly; verily; indeed (biblical/archaic)', 'rewrite'),
    (7931, 'pl', 'prawdziwie',                             'delete'),
    (7931, 'pl', 'zaiste',                                 'delete'),
    (7931, 'pl', 'zaprawdę',                               'delete'),
    (7801, 'en', 'usually; as a rule; normally',           'rewrite'),
    (7801, 'pl', 'zazwyczaj',                              'delete'),
    (7801, 'pl', 'zwykle',                                 'delete'),
    (7811, 'pl', 'dawniej',                                'delete'),
    (7811, 'pl', 'ongi',                                   'delete'),
    (7811, 'de', 'früher; ehemals',                        'rewrite'),
    (7811, 'uk', 'раніше; давніше',                        'rewrite');

create temp table v48_new_text (sense_text text, language text, text text);
insert into v48_new_text (sense_text, language, text) values
    ('Ateńczka', 'pl', 'ateńczka'),
    ('Ateńczka', 'en', 'Athenian woman'),
    ('Ateńczka', 'de', 'Athenerin'),
    ('Ateńczka', 'uk', 'афінянка');

-- rows the file must not disturb, byte for byte (the v42 pattern)
create temp table v48_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v48_touch x
                    where x.sense_id = t.sense_id and x.language = t.language and x.text = t.text);

do $do$
declare c bigint;
begin
    -- a schema that holds none of the ruled rows (CI, a spec's Testcontainers database):
    -- nothing was measured, nothing is ruled here
    if (select target_entries from v48_state) = 0 and (select target_senses from v48_state) = 0
        then return;
    end if;

    if (select target_entries from v48_state) <> 3
        or (select target_senses from v48_state) <> 7 then
        raise exception 'v48: the ruled corpus is not present (entries %, senses %)',
                (select target_entries from v48_state), (select target_senses from v48_state);
    end if;

    -- the targets are what the rulings were written about
    select count(*) into c from public.kashubian_entry
     where (id, word) in ((19148, 'strzôłka'), (15837, 'Agùstina'), (19095, 'Ateńczik'));
    if c <> 3 then raise exception 'v48: % target entries are not the audited words', 3 - c; end if;
    select count(*) into c from public.meaning where sense_id = 21670 and entry_id = 19148;
    if c <> 1 then raise exception 'v48: sense 21670 has % links to strzôłka, expected 1', c; end if;
    select count(*) into c from public.meaning where sense_id = 18884 and entry_id = 15837;
    if c <> 1 then raise exception 'v48: sense 18884 has % links to Agùstina, expected 1', c; end if;
    if (select count(*) from public.meaning where entry_id = 15837) <> 2 then
        raise exception 'v48: Agùstina does not hold exactly its two name senses';
    end if;
    -- the split claim and its non-duplicate: what each name sense says
    select count(*) into c from public.localized_text
     where owner_table = 'sense' and field = 'definition'
       and ((owner_id = 18052 and content like '%imienia August.%')
        or (owner_id = 18884 and content like '%imienia Augusty.%'));
    if c <> 2 then raise exception 'v48: % of the two name definitions match as measured, expected both 2', c; end if;
    -- claim 6 kept and claim 7 false-positive: the attested fingering pair and the
    -- modern/ancient Ateńczik pair stay, with the example on the ancient sense
    select count(*) into c from public.meaning m
      join public.kashubian_entry e on e.id = m.entry_id and e.word = 'aplikacjô'
     where m.sense_id = 28708;
    if c <> 1 then raise exception 'v48: sense 28708 is linked to aplikacjô % times, expected 1', c; end if;
    select count(*) into c from public.example where id = 23818 and sense_id = 28708;
    if c <> 1 then raise exception 'v48: the aplikacjô fingering example matches % rows, expected 1', c; end if;
    select count(*) into c from public.sense where id in (21613, 21614) and hyperonym_id is null;
    if c <> 2 then raise exception 'v48: % of the two Ateńczik senses are as measured, expected 2', c; end if;
    if not exists (select 1 from public.example where id = 24389 and sense_id = 21614) then
        raise exception 'v48: the ancient-Ateńczik example moved';
    end if;
    -- the niwetka claim, closed as already coherent: assert it still is
    select count(*) into c from public.translation t
     where t.sense_id = 7482 and t.language = 'en' and t.text = 'weakling; wimp (colloquial)';
    if c <> 1 then raise exception 'v48: niwetka states its ruled en answer % times, expected 1', c; end if;
    -- new headwords must be free
    select count(*) into c from public.kashubian_entry
     where normalized_word in ('augit', 'augustyna', 'atenczka');
    if c <> 0 then raise exception 'v48: % of the new headwords already exist', c; end if;

    -- every touched row exists exactly once, so the rewrite/delete sets are exact
    select count(*) into c from v48_touch x join public.translation t
        on t.sense_id = x.sense_id and t.language = x.language and t.text = x.text;
    if c <> 17 then raise exception 'v48: % of the 17 ruled answer rows matched, expected all', c; end if;
    select count(*) into c from (
        select x.sense_id, x.language, x.text from v48_touch x
        join public.translation t on t.sense_id = x.sense_id and t.language = x.language and t.text = x.text
        group by 1, 2, 3 having count(*) > 1) d;
    if c <> 0 then raise exception 'v48: % ruled answers match more than one row', c; end if;
    -- what stays of the reworded senses must be the measured remainder
    select count(*) into c from public.translation
     where sense_id = 7801 and language = 'pl' and text in ('dawniej', 'ongi');
    if c <> 2 then raise exception 'v48: 7801 holds % of the formerly pl rows, expected 2', c; end if;
    select count(*) into c from public.translation
     where sense_id = 7811 and language = 'pl' and text in ('zazwyczaj', 'zwykle');
    if c <> 2 then raise exception 'v48: 7811 holds % of the usually pl rows, expected 2', c; end if;
    raise notice 'v48: the eight claims measured against live rows as ruled';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the two new headwords that take existing senses, and the moves themselves
-- ---------------------------------------------------------------------------
do $do$
declare e_augit bigint; e_augustyna bigint;
begin
    if not exists (select 1 from public.sense where id = 21670) then return; end if;

    insert into public.kashubian_entry
        (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word,
         created_at, created_by, homograph_number)
    values (nextval('public.kashubian_entry_id_sequence'), false, 'NOUN', 'MASCULINE',
            'augit', public.normalize_text('augit'), now(), 'V1_0_48 (owner ruling)', 1)
    returning id into e_augit;

    insert into public.kashubian_entry
        (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word,
         created_at, created_by, homograph_number)
    values (nextval('public.kashubian_entry_id_sequence'), false, 'NOUN', 'FEMININE',
            'Augustyna', public.normalize_text('Augustyna'), now(), 'V1_0_48 (owner ruling)', 1)
    returning id into e_augustyna;

    -- the senses move with their meaning rows: the link keeps its id, it changes only which
    -- entry it indexes into, and it is the single meaning of the entry it goes to
    update public.meaning set entry_id = e_augit, "position" = 1 where sense_id = 21670;
    update public.meaning set entry_id = e_augustyna, "position" = 1 where sense_id = 18884;

    raise notice 'v48: augit is entry % and Augustyna is entry %; senses 21670 and 18884 moved',
            e_augit, e_augustyna;
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the reworded answers, each rewrite one statement of the ruling
-- ---------------------------------------------------------------------------
update public.translation t set text = 'little wolf; wolf cub',
                                normalized_text = public.normalize_text('little wolf; wolf cub')
 where t.sense_id = 8156 and t.language = 'en' and t.text = 'good wolf';

update public.translation t set text = 'junger Wolf; Wolfchen',
                                normalized_text = public.normalize_text('junger Wolf; Wolfchen')
 where t.sense_id = 8156 and t.language = 'de' and t.text = 'guter Wolf';

update public.translation t set text = 'малий вовк; вовченя',
                                normalized_text = public.normalize_text('малий вовк; вовченя')
 where t.sense_id = 8156 and t.language = 'uk' and t.text = 'добрий вовк';

update public.translation t set text = 'mały wilk',
                                normalized_text = public.normalize_text('mały wilk')
 where t.sense_id = 8156 and t.language = 'pl' and t.text = 'dobry wilk';

delete from public.translation t
 where t.sense_id = 8156 and t.language = 'pl' and t.text in ('piękny', 'mały');

update public.translation t set text = 'probably, I think',
                                normalized_text = public.normalize_text('probably, I think')
 where t.sense_id = 7931 and t.language = 'en'
   and t.text = 'truly; verily; indeed (biblical/archaic)';

delete from public.translation t
 where t.sense_id = 7931 and t.language = 'pl' and t.text in ('prawdziwie', 'zaiste', 'zaprawdę');

update public.translation t set text = 'formerly, once',
                                normalized_text = public.normalize_text('formerly, once')
 where t.sense_id = 7801 and t.language = 'en' and t.text = 'usually; as a rule; normally';

delete from public.translation t
 where t.sense_id = 7801 and t.language = 'pl' and t.text in ('zazwyczaj', 'zwykle');

delete from public.translation t
 where t.sense_id = 7811 and t.language = 'pl' and t.text in ('dawniej', 'ongi');

update public.translation t set text = 'meistens; gewöhnlich',
                                normalized_text = public.normalize_text('meistens; gewöhnlich')
 where t.sense_id = 7811 and t.language = 'de' and t.text = 'früher; ehemals';

update public.translation t set text = 'зазвичай; звичайно',
                                normalized_text = public.normalize_text('зазвичай; звичайно')
 where t.sense_id = 7811 and t.language = 'uk' and t.text = 'раніше; давніше';

-- ---------------------------------------------------------------------------
-- 3. the feminine of Ateńczik: a new entry, a new sense, answered in four languages
-- ---------------------------------------------------------------------------
do $do$
declare e bigint; s bigint; m bigint;
begin
    if not exists (select 1 from public.sense where id = 21613) then return; end if;

    insert into public.kashubian_entry
        (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word,
         created_at, created_by, homograph_number)
    values (nextval('public.kashubian_entry_id_sequence'), false, 'NOUN', 'FEMININE',
            'Ateńczka', public.normalize_text('Ateńczka'), now(), 'V1_0_48 (owner ruling)', 1)
    returning id into e;

    insert into public.sense (id) values (nextval('public.sense_id_sequence')) returning id into s;

    insert into public.localized_text (id, owner_table, owner_id, field, language, content)
    values (nextval('public.localized_text_id_sequence'), 'sense', s, 'definition', 'pl',
            'Mieszkanka Aten (miasta). Od 2006 będzie obowiązywała pisownia wielką literą: Ateńczka.');

    insert into public.meaning (id, entry_id, sense_id, "position")
    values (nextval('public.meaning_id_sequence'), e, s, 1) returning id into m;

    insert into public.translation (id, sense_id, language, text, normalized_text)
    select nextval('public.translation_id_sequence'), s, x.language, x.text,
           public.normalize_text(x.text)
      from (values ('pl', 'ateńczka'), ('en', 'Athenian woman'),
                   ('de', 'Athenerin'), ('uk', 'афінянка')) as x(language, text);

    raise notice 'v48: Ateńczka is entry %, its sense %, answered in four languages', e, s;
end
$do$;

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if (select target_entries from v48_state) = 0 then return; end if;

    -- the counts the rulings predict: +3 entries, +1 sense, 9 answers removed and 4 written
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v48_state) + 3 then
        raise exception 'v48: % entries, expected %', c, (select entries from v48_state) + 3;
    end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v48_state) + 1 then
        raise exception 'v48: % senses, expected %', c, (select senses from v48_state) + 1;
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v48_state) - 9 + 4 then
        raise exception 'v48: % answer rows, expected %', c, (select rows_all from v48_state) - 9 + 4;
    end if;

    -- 1: augit owns its sense now, strzôłka does not, and the sense's five answers did not move
    select count(*) into c from public.kashubian_entry
     where word = 'augit' and normalized_word = public.normalize_text('augit')
       and part_of_speech = 'NOUN' and part_of_speech_sub_type = 'MASCULINE';
    if c <> 1 then raise exception 'v48: % augit entries, expected 1', c; end if;
    select count(*) into c from public.meaning m
      join public.kashubian_entry e on e.id = m.entry_id
     where m.sense_id = 21670 and e.word = 'augit' and m."position" = 1;
    if c <> 1 then raise exception 'v48: sense 21670 is the meaning of augit % times, expected 1', c; end if;
    if exists (select 1 from public.meaning where entry_id = 19148 and sense_id = 21670) then
        raise exception 'v48: strzôłka still links the augit sense';
    end if;
    select count(*) into c from public.translation where sense_id = 21670
      and (language, text) in (('pl','augit'),('en','augite'),('de','Augit'),('uk','авгіт'));
    if c <> 4 then raise exception 'v48: % of the augit answers are as recorded, expected 4', c; end if;

    -- 2: wilczôszk says the cub in four languages and nothing else
    select count(*) into c from public.translation where sense_id = 8156
      and (language, text) in (('en','little wolf; wolf cub'),('de','junger Wolf; Wolfchen'),
                               ('uk','малий вовк; вовченя'),('pl','mały wilk'),('pl','wilczek'));
    if c <> 5 then raise exception 'v48: % wilczôszk answers are the ruled set, expected 5', c; end if;
    if exists (select 1 from public.translation where sense_id = 8156
                and text in ('good wolf','guter Wolf','dobry wilk','piękny','mały','piękny')) then
        raise exception 'v48: a reworded-away wilczôszk answer remains';
    end if;
    if (select count(*) from public.translation where sense_id = 8156) <> 5 then
        raise exception 'v48: wilczôszk holds an unrecorded answer';
    end if;

    -- 4: wierã is presumption in five languages and not certainty
    select count(*) into c from public.translation where sense_id = 7931
      and (language, text) in (('en','probably, I think'),('de','vielleicht; wenigstens'),
                               ('uk','можливо; хоча б'),('pl','bodaj'));
    if c <> 4 then raise exception 'v48: % wierã answers are the ruled set, expected 4', c; end if;
    if exists (select 1 from public.translation where sense_id = 7931
                and text in ('truly; verily; indeed (biblical/archaic)','prawdziwie','zaiste','zaprawdę')) then
        raise exception 'v48: a certainty answer remains on wierã';
    end if;
    if (select count(*) from public.translation where sense_id = 7931) <> 4 then
        raise exception 'v48: wierã holds an unrecorded answer';
    end if;

    -- 5: each wicczi sense now answers its own definition
    select count(*) into c from public.translation where sense_id = 7801
      and (language, text) in (('en','formerly, once'),('pl','dawniej'),('pl','ongi'),
                               ('de','früher; ehemals'),('uk','раніше; давніше'));
    if c <> 5 then raise exception 'v48: % 7801 answers are the formerly set, expected 5', c; end if;
    select count(*) into c from public.translation where sense_id = 7811
      and (language, text) in (('en','usually; as a rule; normally'),('pl','zazwyczaj'),
                               ('pl','zwykle'),('de','meistens; gewöhnlich'),('uk','зазвичай; звичайно'));
    if c <> 5 then raise exception 'v48: % 7811 answers are the usually set, expected 5', c; end if;
    if exists (select 1 from public.translation
                where (sense_id = 7801 and text in ('zazwyczaj','zwykle'))
                   or (sense_id = 7811 and text in ('dawniej','ongi'))) then
        raise exception 'v48: a wicczi answer still sits on the wrong sense';
    end if;
    if (select count(*) from public.translation where sense_id = 7801) <> 5
       or (select count(*) from public.translation where sense_id = 7811) <> 5 then
        raise exception 'v48: a wicczi sense holds an unrecorded answer';
    end if;

    -- 6 and 7's no-actions: the pairs ruled to stay are untouched
    if (select count(*) from public.meaning where entry_id = 19095) <> 2 then
        raise exception 'v48: the Ateńczik entry lost a meaning it was ruled to keep';
    end if;
    if (select count(*) from public.meaning where entry_id = 18818 and sense_id = 28708) <> 1 then
        raise exception 'v48: aplikacjô lost the sense it was ruled to keep';
    end if;

    -- 7's action: Ateńczka answers its own definition in four languages
    select count(*) into c from public.kashubian_entry
     where word = 'Ateńczka' and normalized_word = public.normalize_text('Ateńczka');
    if c <> 1 then raise exception 'v48: % Ateńczka entries, expected 1', c; end if;
    select count(*) into c from v48_new_text x
      join public.kashubian_entry e on e.word = 'Ateńczka'
      join public.meaning m on m.entry_id = e.id
      join public.translation t on t.sense_id = m.sense_id
      join public.localized_text d on d.owner_table = 'sense' and d.owner_id = m.sense_id
                                  and d.field = 'definition' and d.language = 'pl'
     where t.language = x.language and t.text = x.text
       and t.normalized_text = public.normalize_text(x.text)
       and d.content like '%Mieszkanka Aten%';
    if c <> 4 then raise exception 'v48: Ateńczka is not the ruled entry, got %', c; end if;

    -- 8: Augustyna owns its name now, and Agùstina states one name
    select count(*) into c from public.meaning m
      join public.kashubian_entry e on e.id = m.entry_id
     where m.sense_id = 18884 and e.word = 'Augustyna' and m."position" = 1;
    if c <> 1 then raise exception 'v48: sense 18884 is the meaning of Augustyna % times, expected 1', c; end if;
    if exists (select 1 from public.meaning where entry_id = 15837 and sense_id = 18884) then
        raise exception 'v48: Agùstina still links Augustyna';
    end if;
    if (select count(*) from public.meaning where entry_id = 15837) <> 1 then
        raise exception 'v48: Agùstina does not keep exactly the Augusta sense';
    end if;

    -- nothing outside the ruled rows changed, byte for byte (the v42 proof)
    select count(*) into c from v48_untouched u join public.translation t using (id)
     where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
        or t.sense_id is distinct from u.sense_id or t.language is distinct from u.language;
    if c <> 0 then raise exception 'v48: % answer rows outside the rulings changed', c; end if;
    select count(*) into c from v48_untouched u
     where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v48: % answer rows outside the rulings disappeared', c; end if;

    raise notice 'v48: owner rulings applied: 2 headwords took their senses, 1 feminine entry added, 8 answers reworded, 9 removed, 4 written; entries % senses % answers %',
            (select count(*) from public.kashubian_entry),
            (select count(*) from public.sense),
            (select count(*) from public.translation);
end
$do$;
