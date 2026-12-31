-- Re-wording batch 2 (owner ruling 2026-12-31, D29): eleven definitions of senses that share one
-- article with a sibling sense and are stated by a sentence describing only that sibling.
--
-- The class was measured and keyed by the SENSE, not by the article: 20 of the remaining polysemy
-- sets are carried by more than one headword (`darmò`/`darmôk`/`za darmôka` hold ONE pair of
-- senses; `nôrząd`/`òrgan`; `doniczëzna`/`nidoczëzna`), so one re-wording serves several articles —
-- the "159 groups" of the audit counted (article, definition) pairs and overstated the units.
-- dictionary/db/audit/rewording-batch-02.csv is the sheet: per sense it records the sentence
-- production states (verified byte-for-byte, 33/33) and one of three verdicts. The owner took
-- **keep** for 15 senses — the shared sentence describes them, so it stays and only the sense it
-- does not describe is re-worded — and **re-word** for these 11. The other 5 drafts in the sheet
-- (snôżo, doniczëzna, naszińc, tuńce ×2) were held: their only difference is how one language
-- words a synonym, which is the near-duplicate shape now being measured as a class of its own.
--
-- Every new sentence is traceable to the rows of the sense it describes:
--   bëniel   43217  a bachelor, a suitor, a knight of an order (pl:kawaler, de:Junggeselle;
--                    Kavalier; Ritter (eines Ordens), „Wrëjów bëńlów z Miasta òna mia ju dosc“)
--                    — 4227 (młodzieniec, a youth) keeps the old sentence, which describes it
--   szpédżel 16774  any reflecting surface, literary, in physics (pl:zwierciadło, de:Spiegel
--                    (gehoben/Physik: Wasserspiegel), „Przëzerac sã w zdrzadle“); 11652 keeps lustro
--   lësati   42348  of a person and their hair, red-haired (pl:rudy, de:rothaarig, „lësatô białka“)
--                    — 42347 keeps the colour-of-things sentence (lisowaty torf, lësaté włosë)
--   drãdżi   28134  hurting, giving pain (pl:dotkliwy, en:severe; painful; „zamklë gò za dotklëwé
--                    pòbicé“) — 16464 keeps „trudny do zniesienia" (a week, an experience)
--   sztót    27917  an instant whose edges cannot be pointed at; in physics a moment of force
--                    (pl:moment, de:Drehmoment) — 21146 keeps the while/moment of duration
--                    („Pòżdôjta sztót“, „Za jaczis sztót òn przëszed nazôd“). The physics clause is
--                    in the definition because the sense answers it; the corpus never uses it, which
--                    is an open finding in the sheet, not a ruling.
--   richtich 17890  actually, as a matter of fact (pl:właściwie, de:eigentlich, „Jô nie jem gwës,
--                    jeżbë to bëło richtich“)
--            17891  suitably, in a way that fits the people and the occasion (pl:stosownie,
--                    de:angemessen; entsprechend, „Òna to jima richtich rzekła“) — 5925 (duly) keeps
--                    the old sentence; this is the adverb mirror of the adjective set V1_0_51 ruled
--   dba      30628  an opinion stated or held by others, a reputation, a review (pl:opinia,
--                    de:Meinung; Ansicht; Ruf; Gutachten) — 14119 (a belief of one's own, „To je
--                    mòja ùdba“) keeps its sentence
--   nôrząd   32379  an institution or a body, also a newspaper playing that role (pl:organ,
--                    de:Organ (Behörde; Zeitung)) — 32378 keeps the anatomical definition, which is
--                    an Encyklopedia PWN text and includes plants
--   szczëpka 12066  a handful, measured with the whole hand; a small group (pl:garść, garstka,
--                    de:Handvoll, „Dała mie le szczëpkã“). Note which way this went: the shared
--                    sentence („odmierzona palcami") describes the PINCH (40271), so it stays there
--                    and the handful is what gets new words
--   żups!    40194  the sound of something falling into water, a splash, also sudden rain
--                    (pl:chlup, de:platsch!, en:splash!, „…żups i deszcz tam béł“) — 40193 keeps
--                    the thud (bęc, buch, „żups i jô leżôł na zemi“)
--
-- The same ruling fixes five pieces of source material that were sitting in the wrong place, each
-- found by reading a sense against its own material and then measured on production:
--   * dba 14119 answers `Satz (Grammatik)`, `sentence (grammar)`, `речення (грам.)` although its
--     definition states a belief and all three of its examples state a belief („To je mòja ùdba“,
--     „Jem ti ùdbë, že…“, „wnet kòżdi je dbë, že…“). The Polish word `zdanie` carries both
--     meanings and crossed over onto Kashubian `ùdba`; the grammar part leaves, `pl:zdanie` stays
--     (mieć zdanie = to have an opinion of one's own).
--   * one byte-identical answer block — `Pfötchen; Falle (Mausefalle); Fliegenklatsche` / `small
--     paw; trap (łapka na myszy); flyswatter` / `pl:łapka` / `лапка; мишоловка; мухобійка` — was
--     measured standing on exactly two senses, `łapica` 2788 and `szczëpka` 40271, and no sense
--     anywhere in the corpus means a paw. For `szczëpka` (a pinch) the whole block is foreign and
--     goes; for `łapica` (a trap) the trap part stays and the paw and flyswatter part goes.
--   * `darmò` 15827 answers `vergeblich` and `in vain`, which its own entry states properly on
--     sense 43142 (`pl:daremnie; na próżno`, „Niepotrzebnie, bo bez żadnych rezultatów“); the two
--     words leave 15827.
--   * the question „Jaczé znajesz òrganë òddichaniô ù roscënów?“ (what breathing organs do plants
--     have) sat on the institution sense; it moves to the anatomical one.

-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the text it must still find
-- ---------------------------------------------------------------------------
create temp table v52_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v52_def (sense_id, old_text, new_text) values
    (43217, 'Młody mężczyzna.',
            'Młody mężczyzna nieżonaty, starający się o czyjąś rękę; kawaler; też członek zakonu lub orderu (rycerz).'),
    (16774, 'Tafla szkła pokrytego na spodniej powierzchni warstwą srebra lub aluminium, mająca właściwość odbijania znajdujących się przed nią przedmiotów.',
            'Każda powierzchnia odbijająca, także woda; książowo o przedmiocie do oglądania w sobie odbicia; zwierciadło.'),
    (42348, 'Podobny do kudłów lisa (barwą).',
            'O człowieku i o jego włosach: mający rude włosy; rudy.'),
    (28134, 'Trudny do zniesienia.',
            'Sprawiający ból albo przykre wrażenie, dający się we znaki; dotkliwy.'),
    (27917, 'Bardzo krótki odcinek czasu.',
            'Chwila tak krótka, że nie sposób wskazać jej granic; mgnienie; w fizyce: moment siły.'),
    (17890, 'Tak, jak powinno to być zrobione w danej sytuacji.',
            'W rzeczy samej, tak jak jest w istocie; właściwie.'),
    (17891, 'Tak, jak powinno to być zrobione w danej sytuacji.',
            'W sposób odpowiedni do osób i okoliczności, zgodny z tym, co w danej sytuacji wypada; stosownie.'),
    (30628, 'Przekonanie, sąd o czymś, czasem mało uzasadnione lub nieprawdziwe.',
            'Sąd o czymś wypowiedziany lub uznawany przez otoczenie; opinia, pogląd; też to, co inni o kimś mówią, i wystawiona czyjaś opinia (ocena).'),
    (32379, 'Wyodrębniona morfologicznie część organizmu wielokomórkowego (zwierzęcia, rośliny lub grzyba), zbudowana wg określonego planu z jednej lub kilku tkanek i spełniająca charakterystyczne funkcje (np. wątroba, nerka); w odniesieniu do roślin częściej jest używany termin organ. (Encyklopedia PWN)',
            'Instytucja albo ciało powołane do spełniania określonych zadań (państwowe, samorządowe); też pismo pełniące taką rolę.'),
    (12066, 'Bardzo mała ilość czegoś sypkiego odmierzona przez wzięcie tego palcami.',
            'Ilość czegoś wzięta i odmierzona całą dłonią; garść, garstka; przenośnie: niewielu ludzi, mała grupa.'),
    (40194, 'Wykrzyknik naśladujący coś nagłego, np. przewrócenie się, nagłe schwytanie, nagły deszcz.',
            'Wykrzyknik naśladujący coś, co wpada do wody albo uderza o wodę lub mokrą powierzchnię; chlup, plusk (także o nagłym deszczu).');

-- senses whose shared sentence describes them and therefore keeps it, asserted unchanged
create temp table v52_keep (sense_id bigint primary key, text text not null);
insert into v52_keep (sense_id, text) values
    (4227, 'Młody mężczyzna.'),
    (13415, 'W sposób oceniany przez mówiącego jako bardzo ładny pod względem wyglądu lub bardzo przyjemny pod względem innych wrażeń zmysłowych.'),
    (15827, 'Nie płacąc lub nie żądając opłaty.'),
    (11652, 'Tafla szkła pokrytego na spodniej powierzchni warstwą srebra lub aluminium, mająca właściwość odbijania znajdujących się przed nią przedmiotów.'),
    (28523, 'Mieć na tyle umiejętności, siły, środków lub jakiejś zdolności, żeby coś zrobić.'),
    (42347, 'Podobny do kudłów lisa (barwą).'),
    (5925, 'Tak, jak powinno to być zrobione w danej sytuacji.'),
    (16464, 'Trudny do zniesienia.'),
    (21146, 'Bardzo krótki odcinek czasu.'),
    (14119, 'Przekonanie, sąd o czymś, czasem mało uzasadnione lub nieprawdziwe.'),
    (32378, 'Wyodrębniona morfologicznie część organizmu wielokomórkowego (zwierzęcia, rośliny lub grzyba), zbudowana wg określonego planu z jednej lub kilku tkanek i spełniająca charakterystyczne funkcje (np. wątroba, nerka); w odniesieniu do roślin częściej jest używany termin organ. (Encyklopedia PWN)'),
    (40271, 'Bardzo mała ilość czegoś sypkiego odmierzona przez wzięcie tego palcami.'),
    (40193, 'Wykrzyknik naśladujący coś nagłego, np. przewrócenie się, nagłe schwytanie, nagły deszcz.'),
    (28607, 'Coś, co zdaniem mówiącego jest bardzo niskiej jakości lub w ogóle do niczego się nie nadaje, jest bezwartościowe; barachło.'),
    (36938, 'Ktoś pochodzący z tego samego kraju, z tej samej okolicy lub miejscowości.');

-- answer rows stating another sense's meaning, or copied in from an unrelated entry: a new text,
-- or NULL where the row has nothing to do with the sense carrying it
create temp table v52_answer (sense_id bigint, language char(2), old_text text, new_text text);
insert into v52_answer (sense_id, language, old_text, new_text) values
    (14119, 'de', 'Satz (Grammatik); Meinung (meiner Meinung nach)', 'Meinung (meiner Meinung nach)'),
    (14119, 'en', 'sentence (grammar); opinion (moim zdaniem, in my opinion)', 'opinion (moim zdaniem, in my opinion)'),
    (14119, 'uk', 'речення (грам.); думка', 'думка'),
    (2788, 'de', 'Pfötchen; Falle (Mausefalle); Fliegenklatsche', 'Falle (Mausefalle)'),
    (2788, 'en', 'small paw; trap (łapka na myszy); flyswatter', 'trap (łapka na myszy)'),
    (2788, 'uk', 'лапка; мишоловка; мухобійка', 'мишоловка'),
    (15827, 'de', 'umsonst; gratis; vergeblich', 'umsonst; gratis'),
    (15827, 'en', 'free; gratis; in vain', 'free; gratis'),
    (40271, 'de', 'Pfötchen; Falle (Mausefalle); Fliegenklatsche', NULL),
    (40271, 'en', 'small paw; trap (łapka na myszy); flyswatter', NULL),
    (40271, 'pl', 'łapka', NULL),
    (40271, 'uk', 'лапка; мишоловка; мухобійка', NULL);

create temp table v52_example_move (id bigint primary key, from_sense bigint, to_sense bigint, text text);
insert into v52_example_move (id, from_sense, to_sense, text) values
    (27664, 32379, 32378, 'Jaczé znajesz òrganë òddichaniô ù roscënów?');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    select count(*) into c from public.sense where id in (select sense_id from v52_def);
    if c = 0 then return; end if;

    -- 11 definitions are still exactly the sentences the batch was drafted from, one row each
    select count(*) into c from v52_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;
    if c <> 11 then raise exception 'v52: % of the re-worded definitions are still the ruled-away sentences, expected all', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
          join v52_def d on d.sense_id = lt.owner_id
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v52: % senses hold the definition row more than once', c; end if;
    -- the senses the owner marked keep do hold the sentence the sheet quoted
    select count(*) into c from v52_keep k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 15 then raise exception 'v52: % kept definitions are not the sentences the sheet quoted, expected all', c; end if;
    -- a re-wording is only a repair if it does not repeat what another sense of the same article says
    select count(*) into c from v52_def d join public.meaning m on m.sense_id = d.sense_id
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
      join public.meaning m2 on m2.sense_id = lt.owner_id and m2.entry_id = m.entry_id and m2.sense_id <> d.sense_id
      where lt.content = d.new_text;
    if c <> 0 then raise exception 'v52: % new definitions would repeat a wording another sense of the same article already states', c; end if;

    -- the answer rows are where the ruling read them, and what survives does not collide
    select count(*) into c from v52_answer a
      join public.translation t on t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text;
    if c <> 12 then raise exception 'v52: % of the answer rows matched, expected all', c; end if;
    select count(*) into c from v52_answer a where a.new_text is not null
      and exists (select 1 from public.translation t
                   where t.sense_id = a.sense_id and t.language = a.language and t.text = a.new_text);
    if c <> 0 then raise exception 'v52: % re-written answers would duplicate a row the sense already states', c; end if;

    -- the example sentence is on the sense the ruling moved it away from, and not yet on its target
    select count(*) into c from v52_example_move e
      join public.example x on x.id = e.id and x.sense_id = e.from_sense and x.example = e.text;
    if c <> 1 then raise exception 'v52: % example sentences matched where the ruling read them', c; end if;
    select count(*) into c from v52_example_move e
      where exists (select 1 from public.example x where x.sense_id = e.to_sense and x.example = e.text);
    if c <> 0 then raise exception 'v52: % example sentences are already on the sense they would move to', c; end if;
    raise notice 'v52: 11 definitions and 15 kept ones and 12 answer rows and 1 example sentences verified against live rows as ruled';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v52_state as
select (select count(*) from public.localized_text) as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition') as defs,
       (select count(*) from public.translation)    as rows_all,
       (select count(*) from public.example)        as examples,
       (select count(*) from public.sense)          as senses,
       (select count(*) from public.meaning)        as meanings,
       (select count(*) from public.kashubian_entry) as entries,
       (select count(*) from public.word_form)      as forms;

create temp table v52_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not exists (select 1 from v52_def d
                    where d.sense_id = lt.owner_id and lt.owner_table = 'sense'
                      and lt.field = 'definition' and lt.language = 'pl');

create temp table v52_row_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v52_answer a
                    where a.sense_id = t.sense_id and a.language = t.language and a.old_text = t.text);

create temp table v52_example_untouched as
select x.id, x.sense_id, x.example
  from public.example x
 where not exists (select 1 from v52_example_move e where e.id = x.id);

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact sentence it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v52_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. the answers that state another sense's meaning, and the sentence on the wrong sense
-- ---------------------------------------------------------------------------
update public.translation t
   set text = a.new_text, normalized_text = public.normalize_text(a.new_text)
  from v52_answer a
 where t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text
   and a.new_text is not null;

delete from public.translation t
 using v52_answer a
 where t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text
   and a.new_text is null;

update public.example x set sense_id = e.to_sense
  from v52_example_move e where x.id = e.id and x.sense_id = e.from_sense;

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from public.sense where id in (select sense_id from v52_def)) then return; end if;

    -- a re-wording changes no counts; the only rows that leave are the answers a sense has no use for
    select count(*) into c from public.translation;
    if c <> (select rows_all from v52_state) - 4 then
        raise exception 'v52: % answer rows, expected % minus the % copied from another entry',
                c, (select rows_all from v52_state), 4;
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v52_state) then raise exception 'v52: % text rows, expected % unchanged', c, (select texts from v52_state); end if;
    select count(*) into c from public.localized_text
      where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v52_state) then
        raise exception 'v52: % definition rows, expected % unchanged — a definition is re-worded, never removed',
                c, (select defs from v52_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v52_state) then raise exception 'v52: % example rows, expected unchanged — sentences are re-attached, never deleted', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v52_state) then raise exception 'v52: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v52_state) then raise exception 'v52: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v52_state) then raise exception 'v52: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v52_state) then raise exception 'v52: % word-form rows, expected unchanged', c; end if;

    -- every ruled definition now states what was ruled, and none of the ruled-away sentences is left
    select count(*) into c from v52_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.new_text;
    if c <> 11 then raise exception 'v52: % of the definitions state the ruled wording, expected all', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
        and lt.content in (select old_text from v52_def)
        and lt.owner_id in (select sense_id from v52_def);
    if c <> 0 then raise exception 'v52: % definitions still state the ruled-away sentence', c; end if;
    -- and the senses the owner kept still state exactly the sentence the sheet quoted
    select count(*) into c from v52_keep k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 15 then raise exception 'v52: % kept definitions changed, expected none to', c; end if;
    select count(*) into c from public.sense s
      where (select count(*) from public.localized_text lt
              where lt.owner_table = 'sense' and lt.owner_id = s.id
                and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v52: % senses do not hold exactly one definition', c; end if;

    -- the re-written answers state their own sense's meaning with a key that matches
    select count(*) into c from v52_answer a
      join public.translation t on t.sense_id = a.sense_id and t.language = a.language
      where a.new_text is not null and t.text = a.new_text
        and t.normalized_text = public.normalize_text(a.new_text);
    if c <> 8 then raise exception 'v52: % of the re-written answers state the ruled text', c; end if;
    select count(*) into c from v52_answer a
      where exists (select 1 from public.translation t
                     where t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text);
    if c <> 0 then raise exception 'v52: % ruled-away answers remain', c; end if;
    -- what a sense keeps after a foreign block is stripped: the trap sense keeps its trap, the
    -- pinch sense keeps its pinch
    if not exists (select 1 from public.translation where sense_id = 2788 and language = 'pl'
                   and text = 'łapka') then raise exception 'v52: the trap answer left the trap sense'; end if;
    if not exists (select 1 from public.translation where sense_id = 40271 and language = 'pl'
                   and text = 'szczypta') then raise exception 'v52: the pinch answer left the pinch sense'; end if;
    -- and the block that was copied between unrelated entries is gone from the corpus: it stood on
    -- exactly two senses (measured), both of which are fixed here
    select count(*) into c from public.translation where text like '%Pfötchen%' or text like '%small paw%';
    if c <> 0 then raise exception 'v52: % rows still carry the block copied between unrelated entries', c; end if;

    -- the moved attestation is where it belongs
    select count(*) into c from v52_example_move e
      join public.example x on x.id = e.id and x.sense_id = e.to_sense and x.example = e.text;
    if c <> 1 then raise exception 'v52: % example sentences did not reach the sense the ruling named', c; end if;
    select count(*) into c from v52_example_move e
      where exists (select 1 from public.example x where x.id = e.id and x.sense_id = e.from_sense);
    if c <> 0 then raise exception 'v52: % example sentences still sit on the sense the ruling moved them away from', c; end if;
    -- the plant question now sits where plants are defined
    if not exists (select 1 from public.translation where sense_id = 32378 and language = 'pl'
                   and text = 'narząd') then raise exception 'v52: the anatomy sense no longer answers narząd'; end if;

    -- nothing outside the ruled rows changed, byte for byte (the v42/v48/v49/v50/v51 proof)
    select count(*) into c from v52_text_untouched u join public.localized_text lt using (id)
      where lt.content is distinct from u.content or lt.owner_id is distinct from u.owner_id
         or lt.field is distinct from u.field or lt.language is distinct from u.language;
    if c <> 0 then raise exception 'v52: % text rows outside the rulings changed', c; end if;
    select count(*) into c from v52_text_untouched u
      where not exists (select 1 from public.localized_text lt where lt.id = u.id);
    if c <> 0 then raise exception 'v52: % text rows outside the rulings disappeared', c; end if;
    select count(*) into c from v52_row_untouched u join public.translation t using (id)
      where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
         or t.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v52: % answer rows outside the rulings changed', c; end if;
    select count(*) into c from v52_row_untouched u
      where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v52: % answer rows outside the rulings disappeared', c; end if;
    select count(*) into c from v52_example_untouched u join public.example x using (id)
      where x.example is distinct from u.example or x.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v52: % example rows outside the rulings changed', c; end if;
    select count(*) into c from v52_example_untouched u
      where not exists (select 1 from public.example x where x.id = u.id);
    if c <> 0 then raise exception 'v52: % example rows outside the rulings disappeared', c; end if;

    -- the invariant V1_0_47 guards still holds after re-writing a gloss
    select count(*) into c from public.translation where normalized_text is distinct from public.normalize_text(text);
    if c <> 0 then raise exception 'v52: % answer rows carry a key that does not match their text', c; end if;

    raise notice 'v52: % definitions re-worded as ruled, % left untouched as ruled, % answers re-written, % answers removed, % examples re-attached; texts % answers % examples %',
            11, 15, 8, 4, 1,
            (select count(*) from public.localized_text),
            (select count(*) from public.translation),
            (select count(*) from public.example);
end
$do$;
