-- Re-wording batch 1 (owner ruling 2026-12-31, D28): 17 definitions of senses that the
-- duplicate-definition measurement left as two real senses stated with one shared sentence. The
-- audit's class 3 closed as measured, but it left 159 groups whose definition prose the source
-- repeated for convenience: `farwa` „a visual property of an object" covers both colour and a suit
-- of cards, `richtich` „such as it should be in the situation" covers three different things the
-- corpus then illustrates with three different examples. A reader of those articles cannot tell the
-- senses apart — the distinction lives only in the answers. The owner ruled (D28): re-word, drafted
-- from each sense's OWN answers and example sentences, one batch at a time, nothing written until a
-- batch is ruled. Batch 1 (dictionary/db/audit/rewording-batch-01.csv) covers 16 groups; the owner
-- applied the 8 unambiguous ones and held the other 8 (a register-only difference, or a defect in
-- the source material). This file applies what was ruled and nothing else.
--
-- Every new sentence is traceable to the row it describes; that is what makes it a repair and not a
-- rewrite:
--   farwa   2004  the colour itself, incl. plant and shop names (srébrznik „because it has a
--                  silvery colour“, the shop „Farwa“)   | 39893 a suit of cards, in poker a flush
--                  (answers: pl:kolor, de:Spielfarbe (Karten), en:flush (poker))
--   kùczer  21914 a carriage with passengers, the trade (pl:woźnica, de:Kutscher)
--                  | 27070 a cart hauling goods (pl:furman, en:carter/wagoner, de:Fuhrmann)
--   lék     2537  a prepared remedy bought in a pharmacy, on prescription (the examples name the
--                  aptéka and receptë)                  | 2539 a healing agent, home or folk (pl:
--                  lekarstwo, en:cure, de:Arznei)
--   mazac   25057 spread by rubbing, dirtying the surface; scribble (en:smear/smudge/scribble, the
--                  example spreads łoju on a hide)      | 41894 lay a layer of butter/lard/cream
--                  (pl:smarować, de:streichen/eincremen, the example spreads szmôłt on bread)
--   rechòwac 2570 compute, cost, charge (de:verlangen, en:to charge a price)
--                  | 3601 count — dated/regional, the on-fingers example
--   zberk   4820  an edge facing open space, water or a road (de:Ufer/Küste, village, table)
--                  | 36738 the outermost line of an area (pl:skraj, uk:узлісся, the woods example)
--   zelé    4976  the plant or its dried form used for healing, blessed herbs
--                  | 29928 the element of folk plant names, slang for cannabis
--   richtich 5924 what a norm or duty requires — due pay („richtich zôpłata“)
--                  | 17888 chosen for the purpose — suitable footwear („richtich òbùcé“)
--                  | 17889 matching the truth and the situation — the right words („richtich słowa“)
--
-- The same ruling fixes two pieces of evidence sitting on the wrong sense, found while reading a
-- sense against its own material. Both moves stay inside the entry, which is what the attachment
-- convention recorded below requires of an example: it belongs to the sense of the word the sentence
-- actually uses.
--   * farwa 2004 answers `(card) suit` and `масть` — that is 39893's meaning; the rows are re-
--     written without it, and the sentence „Tãga mô sédmë farwów“ (a deck has seven suits) moves to
--     39893, the sense for which `farwa` is the word being used there.
--   * Émanuél: „Pò starkù dostôł na miono Émanuél“ was attached to the Manuel sense; the sentence
--     names Émanuél, so it moves to the Émanuél sense.
-- Three more findings from the same reading ended as no-ops after measuring, and are recorded rather
-- than „fixed“:
--   * kluta: the „contradictory“ example „Na ti kluce sã wszëtkò lepi“ is in the feminine, and the
--     entry's own paradigm carries the feminine plural (nom.pl. klutowie / klutë) — the sense it
--     sits on is the feminine one (en:slob (f.), pl:brudas(ka)). The material is right; my reading
--     of it was wrong.
--   * reno: one and the same sentence stood on two senses of `reno` and looked like a duplicate. It
--     is the corpus's convention, measured: 696 of its 34 792 distinct example sentences illustrate
--     more than one sense (2 725 rows), because a sentence is attached to every word it contains —
--     that very sentence also illustrates `ferie`, `wstajac` and the particle `ale`. Deleting it
--     from either sense would take attestation away from a word that is in the sentence. No action.
--   * łapica answers `de:Pfötchen` / `en:small paw` with no sense anywhere in the corpus meaning a
--     paw: measured, no such sense exists, so the answers have no home to be moved to. Left as they
--     are; the sheet says so and the re-wording that would have to cover them is held.

-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the text it must still find
-- ---------------------------------------------------------------------------
create temp table v51_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v51_def (sense_id, old_text, new_text) values
    (2004, 'Postrzegana wzrokowo właściwość przedmiotu, zależna od stopnia pochłaniania, rozpraszania lub przepuszczania promieni świetlnych.',
            'Postrzegana wzrokowo właściwość przedmiotu, zależna od stopnia pochłaniania, rozpraszania lub przepuszczania promieni świetlnych; barwa — także jako składnik nazw roślin i przedmiotów.'),
    (39893,'Postrzegana wzrokowo właściwość przedmiotu, zależna od stopnia pochłaniania, rozpraszania lub przepuszczania promieni świetlnych.',
            'Każda z grup znaków w talii kart, oznaczanych wspólnym kolorem; w pokerze także zestaw kart tej samej barwy.'),
    (21914,'Osoba powożąca zaprzęgiem konnym, także saniami; też zawód.',
            'Osoba powożąca zaprzęgiem konnym, zwykle wozem z miejscem dla pasażerów, także saniami; też ten zawód.'),
    (27070,'Osoba powożąca zaprzęgiem konnym, także saniami; też zawód.',
            'Osoba powożąca zaprzęgiem konnym przeznaczonym do przewożenia towarów; furman.'),
    (2537, 'Substancja chemiczna (lub ich zespół) stosowana w lecznictwie jako środek przeciw chorobom, bólom itp.',
            'Substancja chemiczna lub jej zespół stosowana w lecznictwie jako środek przeciw chorobom i bólom, zwykle jako gotowy preparat kupowany w aptece, także na recepcie.'),
    (2539, 'Substancja chemiczna (lub ich zespół) stosowana w lecznictwie jako środek przeciw chorobom, bólom itp.',
            'Środek leczący lub uśmierzający, także domowy i ludowy; lekarstwo.'),
    (25057,'Rozprowadzać na jakiejś powierzchni jakąś substancję.',
            'Rozprowadzać coś po powierzchni rozcierając, zwykle tak, że powierzchnia się brudzi; także pisać byle jak, bazgrać.'),
    (41894,'Rozprowadzać na jakiejś powierzchni jakąś substancję.',
            'Nakładać na powierzchnię warstwę czegoś — masła, smalcu, kremu, smaru — aby ją posmarować lub natłuścić; potocznie: dać komuś zapłatę za przysługę.'),
    (2570, 'Wykonywać działania arytmetyczne.',
            'Wykonywać działania arytmetyczne; obliczać wartość lub koszt, żądać za coś zapłaty.'),
    (3601, 'Wykonywać działania arytmetyczne.',
            'Wykonywać działania arytmetyczne (liczyć, obliczać) — dawniej i regionalnie, dziś zwłaszcza o liczeniu na palcach.'),
    (4820, 'Krańcowa część jakiejś powierzchni, jakiegoś terenu; krawędź.',
            'Krańcowa część powierzchni lub terenu od strony otwartej przestrzeni, wody albo drogi; brzeg.'),
    (36738,'Krańcowa część jakiejś powierzchni, jakiegoś terenu; krawędź.',
            'Najdalsza linia terenu, na której coś się kończy albo zza której zaczyna się inne; skraj.'),
    (4976, 'Roślina o nietrwałych, nadziemnych pędach, mająca często właściwości lecznicze.',
            'Roślina lub jej susz używane ze względu na właściwości lecznicze; ziele — także jako środek domowy i w obrzędzie święcenia ziół.'),
    (29928,'Roślina o nietrwałych, nadziemnych pędach, mająca często właściwości lecznicze.',
            'Człon zwyczajowych nazw roślin (babié zelé, kaczé zelé, kùkówczëno zelé); potocznie i slangowo: marihuana.'),
    (5924, 'Taki, jaki powinien być w danej sytuacji.',
            'Zgodny z tym, czego wymaga norma lub powinność; należyty.'),
    (17888,'Taki, jaki powinien być w danej sytuacji.',
            'Dobrany do celu i okoliczności; stosowny, pasujący.'),
    (17889,'Taki, jaki powinien być w danej sytuacji.',
            'Zgadny z prawdą i z tym, co w danej sytuacji powinno zostać powiedziane lub zrobione; właściwy, poprawny.');

-- the two answer rows that state another sense's meaning
create temp table v51_answer (sense_id bigint, language char(2), old_text text, new_text text);
insert into v51_answer (sense_id, language, old_text, new_text) values
    (2004, 'en', 'colour; hue; (card) suit', 'colour; hue'),
    (2004, 'uk', 'колір; барва; масть', 'колір; барва');

-- evidence that belongs to another sense of the same entry
create temp table v51_example_move (id bigint primary key, from_sense bigint, to_sense bigint, text text);
insert into v51_example_move (id, from_sense, to_sense, text) values
    (17539, 2004, 39893, 'Tãga mô sédmë farwów.'),
    (33086, 18888, 5632, 'Pò starkù dostôł na miono Émanuél.');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    select count(*) into c from public.sense where id in (select sense_id from v51_def);
    if c = 0 then return; end if;

    -- the 17 definitions are still exactly the sentences the batch was drafted from, one row each
    select count(*) into c from v51_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;
    if c <> 17 then raise exception 'v51: % of the seventeen definitions are still the ruled-away sentences, expected all', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
          join v51_def d on d.sense_id = lt.owner_id
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v51: % senses hold the definition row more than once', c; end if;
    -- a re-wording is only a repair if it does not collide with another sense of the same article
    select count(*) into c from v51_def d join public.meaning m on m.sense_id = d.sense_id
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
      join public.meaning m2 on m2.sense_id = lt.owner_id and m2.entry_id = m.entry_id and m2.sense_id <> d.sense_id
      where lt.content = d.new_text;
    if c <> 0 then raise exception 'v51: % new definitions would repeat a wording another sense of the same article already states', c; end if;

    -- the answer rows and the example sentences are where the ruling read them
    select count(*) into c from v51_answer a
      join public.translation t on t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text;
    if c <> 2 then raise exception 'v51: % of the two answer rows matched, expected both', c; end if;
    select count(*) into c from v51_example_move e
      join public.example x on x.id = e.id and x.sense_id = e.from_sense and x.example = e.text;
    if c <> 2 then raise exception 'v51: % of the two example sentences matched where the ruling read them', c; end if;
    -- the targets of the moves must not already hold the same sentence
    select count(*) into c from v51_example_move e
      where exists (select 1 from public.example x where x.sense_id = e.to_sense and x.example = e.text);
    if c <> 0 then raise exception 'v51: % example sentences are already on the sense they would move to', c; end if;
    raise notice 'v51: seventeen definitions and five evidence rows verified against live rows as ruled';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v51_state as
select (select count(*) from public.localized_text) as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition') as defs,
       (select count(*) from public.translation)    as rows_all,
       (select count(*) from public.example)        as examples,
       (select count(*) from public.sense)          as senses,
       (select count(*) from public.meaning)        as meanings,
       (select count(*) from public.kashubian_entry) as entries,
       (select count(*) from public.word_form)      as forms;

create temp table v51_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not exists (select 1 from v51_def d
                    where d.sense_id = lt.owner_id and lt.owner_table = 'sense'
                      and lt.field = 'definition' and lt.language = 'pl');

create temp table v51_row_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from public.translation t
 where not exists (select 1 from v51_answer a
                    where a.sense_id = t.sense_id and a.language = t.language and a.old_text = t.text);

create temp table v51_example_untouched as
select x.id, x.sense_id, x.example
  from public.example x
 where not exists (select 1 from v51_example_move e where e.id = x.id);

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact sentence it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v51_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. the answers that state another sense's meaning, and the evidence on the wrong sense
-- ---------------------------------------------------------------------------
update public.translation t
   set text = a.new_text, normalized_text = public.normalize_text(a.new_text)
  from v51_answer a
 where t.sense_id = a.sense_id and t.language = a.language and t.text = a.old_text;

update public.example x set sense_id = e.to_sense
  from v51_example_move e where x.id = e.id and x.sense_id = e.from_sense;

-- ---------------------------------------------------------------------------
-- 4. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from public.sense where id in (select sense_id from v51_def)) then return; end if;

    -- a re-wording and two re-attachments change no counts: nothing here deletes a row
    select count(*) into c from public.localized_text;
    if c <> (select texts from v51_state) then
        raise exception 'v51: % text rows, expected % unchanged', c, (select texts from v51_state);
    end if;
    select count(*) into c from public.localized_text
      where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v51_state) then
        raise exception 'v51: % definition rows, expected % unchanged — a definition is re-worded, never removed',
                c, (select defs from v51_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v51_state) then raise exception 'v51: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v51_state) then raise exception 'v51: % example rows, expected unchanged — sentences are re-attached, never deleted', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v51_state) then raise exception 'v51: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v51_state) then raise exception 'v51: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v51_state) then raise exception 'v51: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v51_state) then raise exception 'v51: % word-form rows, expected unchanged', c; end if;

    -- every ruled definition now states what was ruled, and no sense lost its definition
    select count(*) into c from v51_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.new_text;
    if c <> 17 then raise exception 'v51: % of the seventeen definitions state the ruled wording, expected all', c; end if;
    select count(*) into c from v51_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl'
      where lt.content = d.old_text or btrim(lt.content) = '';
    if c <> 0 then raise exception 'v51: % definitions still state the ruled-away sentence or are blank', c; end if;
    select count(*) into c from public.sense s
      where (select count(*) from public.localized_text lt
              where lt.owner_table = 'sense' and lt.owner_id = s.id
                and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v51: % senses do not hold exactly one definition', c; end if;

    -- the two answers state their own sense's meaning now, with a key that matches
    select count(*) into c from v51_answer a
      join public.translation t on t.sense_id = a.sense_id and t.language = a.language
      where t.text = a.new_text and t.normalized_text = public.normalize_text(a.new_text);
    if c <> 2 then raise exception 'v51: % of the two re-written answers state the ruled text', c; end if;
    -- and the suit is still answered, exactly once, on the sense that means it
    select count(*) into c from public.translation where sense_id = 39893
      and language = 'en' and text = 'colour; suit (cards); flush (poker)';
    if c <> 1 then raise exception 'v51: the card-suit answer is not on the card sense as measured'; end if;
    select count(*) into c from public.translation t join v51_answer a on a.sense_id = t.sense_id and a.language = t.language
      where t.text = a.old_text;
    if c <> 0 then raise exception 'v51: % ruled-away answers remain', c; end if;

    -- the moved attestation is where it belongs
    select count(*) into c from v51_example_move e
      join public.example x on x.id = e.id and x.sense_id = e.to_sense and x.example = e.text;
    if c <> 2 then raise exception 'v51: % example sentences did not reach the sense the ruling named', c; end if;
    select count(*) into c from v51_example_move e
      where exists (select 1 from public.example x where x.id = e.id and x.sense_id = e.from_sense);
    if c <> 0 then raise exception 'v51: % example sentences still sit on the sense the ruling moved them away from', c; end if;
    -- the deck sentence and the name sentence are the only places their kind appears now
    if not exists (select 1 from public.example x join public.translation t on t.sense_id = x.sense_id
                    where x.id = 17539 and t.language = 'pl' and t.text = 'kolor') then
        raise exception 'v51: the deck sentence did not arrive at the card sense';
    end if;
    if not exists (select 1 from public.example x join public.translation t on t.sense_id = x.sense_id
                    where x.id = 33086 and t.language = 'pl' and t.text = 'Emanuel') then
        raise exception 'v51: the name sentence did not arrive at the name sense it names';
    end if;

    -- nothing outside the ruled rows changed, byte for byte (the v42/v48/v49/v50 proof)
    select count(*) into c from v51_text_untouched u join public.localized_text lt using (id)
      where lt.content is distinct from u.content or lt.owner_id is distinct from u.owner_id
         or lt.field is distinct from u.field or lt.language is distinct from u.language;
    if c <> 0 then raise exception 'v51: % text rows outside the rulings changed', c; end if;
    select count(*) into c from v51_text_untouched u
      where not exists (select 1 from public.localized_text lt where lt.id = u.id);
    if c <> 0 then raise exception 'v51: % text rows outside the rulings disappeared', c; end if;
    select count(*) into c from v51_row_untouched u join public.translation t using (id)
      where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
         or t.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v51: % answer rows outside the rulings changed', c; end if;
    select count(*) into c from v51_row_untouched u
      where not exists (select 1 from public.translation t where t.id = u.id);
    if c <> 0 then raise exception 'v51: % answer rows outside the rulings disappeared', c; end if;
    select count(*) into c from v51_example_untouched u join public.example x using (id)
      where x.example is distinct from u.example or x.sense_id is distinct from u.sense_id;
    if c <> 0 then raise exception 'v51: % example rows outside the rulings changed', c; end if;
    select count(*) into c from v51_example_untouched u
      where not exists (select 1 from public.example x where x.id = u.id);
    if c <> 0 then raise exception 'v51: % example rows outside the rulings disappeared', c; end if;

    -- the invariant V1_0_47 guards still holds after re-writing a gloss
    select count(*) into c from public.translation where normalized_text is distinct from public.normalize_text(text);
    if c <> 0 then raise exception 'v51: % answer rows carry a key that does not match their text', c; end if;

    raise notice 'v51: % definitions re-worded as ruled, % answers reduced to their own sense, % examples re-attached; texts % answers % examples % unchanged',
            17, 2, 2,
            (select count(*) from public.localized_text),
            (select count(*) from public.translation),
            (select count(*) from public.example);
end
$do$;
