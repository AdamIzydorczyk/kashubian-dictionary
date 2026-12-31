-- The repairs the owner ruled before any sense of the same-definition class may be merged (D36, D37):
-- 9 answer rows have a gloss cut out of them, 7 answer rows are deleted, and one example
-- sentence is moved to the sense it actually speaks about. 5 rows of the same material are asserted
-- UNCHANGED so the boundary of the ruling is in the file. No meaning is added, no sense is merged.
--
-- Every row id, both texts and the sentence below are read from the live rows of 1.0.56
-- (/home/aiagent/work/cut.sql); the sheet is dictionary/db/audit/material-repairs.csv. What the measurement
-- showed, sense by sense:
--   cëskac 14771 („Wprawiać jakiś przedmiot w ruch, powodując jego chwilowy lot w powietrzu“, two sentences
--              about throwing) answered de:werfen; aufgeben (Rauchen) and en:to throw; to toss; to quit (a
--              habit: rzucać palenie, imperfective). Giving up a habit is not throwing, and the entry's other
--              two senses (31017, 31018) do not describe it either — it is nobody's meaning in this article.
--   tacëc 38881 („Chować coś przed kimś; chować w ziemi, zakopywać, grzebać“) answered de:verstecken;
--              begraben; aufziehen and en:…; to raise. The sibling sense 32614 („Umieszczać lub trzymać… w
--              niewidocznym lub bezpiecznym miejscu“) does not hold those words either.
--   niedobri 6831 („O człowieku: taki, który szkodzi innym, postępuje nieuczciwie i niesprawiedliwie“)
--              answered de:…; wütend (böse auf jemanden sein) and en:…; angry (być złym na kogoś…). Anger is
--              described by no definition of this entry; 29837 is the plain negation of the adjective.
--   rekrutacjô 40034 („Powołanie do wojska…“) carried tax-take-up and current-consumption glosses inside
--              three rows (de:… Erhebung (Steuern); Verbrauch (Strom), en:… collection (taxes); consumption
--              (electricity), uk:… збір; споживання (струму)). pl:pobór in its own row is KEPT: pobór also
--              means zaciąg, the draft, which is exactly this sense — only the tax/current content was ruled
--              away. There is no entry named pobór in the corpus, so those glosses have no meaning to live in.
--   tatk 40316 (a duplicate of 10487: byte-identical definition „Zdrobniale o ojcu…“, no sentence of its own)
--              answered three referents at once: roofing felt (de:Dachpappe, en:roofing felt / tar paper,
--              uk:руберойд), an out-of-use word for father (de:Papa (veraltet), en:dad (dated), uk:тато
--              (заст.)) and a face (de:Gesicht/Fresse (Slang), en:mug/gob (slang)). No kashubian_entry has
--              the word papa at all, so roofing felt and "face" have no meaning in the corpus. The three mixed
--              rows are deleted; pl:papa is KEPT, so the sense still states the father meaning its own
--              definition describes instead of becoming an empty shell. Merging it with 10487 is ruled but is
--              not performed here — that is the merge migration, with its own guards.
--   gòrączka 24453 („Stan wysokiej temperatury i dużej wilgotności powietrza“, two sentences about muggy
--              heat) carried a whole answer set about a sausage. Probed, not assumed: parówka has its own
--              entry 21572 and its sausage sense 24396 already states de:Würstchen; Wiener Würstchen,
--              pl:parówka and uk:сосиска (all three exist=1), so this is the content of another meaning.
--              All four rows are cut. That leaves 24453 with no answer row at all — measured on 1.0.56, not
--              one of the 44 085 senses is without an answer row, so this is the first such sense in the
--              corpus. It is asserted below rather than hidden. If gòrączka really means a sausage in
--              Kashubian, that is a new meaning and needs a source; none is invented here.
--   example 32447 („Wczora ògłosëlë rekrutacjã do wòjska dlô wszëtczich, co skùńczëlë 16 lat, a ni mają wiãcy jak 60.“) stands on rekrutacjô 40033 („przyjmowanie
--              kandydatów do pracy, do szkoły“) while it speaks of declaring the draft; the conscription sense
--              40034 has its own sentence #32448 („W Pòlsce je mùszowô rekrutacjô do wòjska czë
--              ji ni ma?“). That sentence stands on no other sense (measured: same_text_elsewhere=-), so it is
--              one row pointing at the wrong sense. Moving it changes no count.
--
-- What this file must NOT do: no definition, note, example text, quotation, sense, meaning, entry or word
-- form changes. 7 answer rows are removed and 9 rewritten, so the answer count goes down by
-- exactly 7 and the text count does not move.
--
-- normalized_text is written with public.normalize_text() — the SQL copy of the single rule the app uses
-- (modules/shared/…/Extensions.kt, kept equal by the spec NormalizedTextMatchesTheSearchRule). Before
-- touching anything the file proves that function still reproduces every stored value it is about to
-- overwrite; if it does not, the rule has moved and this migration is the wrong tool.
-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the row it must still find
-- ---------------------------------------------------------------------------
create temp table v57_edit (id bigint primary key, old_text text not null, new_text text not null);
insert into v57_edit (id, old_text, new_text) values
    (197001, 'schlecht; böse; wütend (böse auf jemanden sein)', 'schlecht; böse'),
    (198085, 'bad; wrong; evil; angry (być złym na kogoś, to be angry with someone)', 'bad; wrong; evil'),
    (185239, 'werfen; aufgeben (Rauchen)', 'werfen'),
    (142375, 'to throw; to toss; to quit (a habit: rzucać palenie, imperfective)', 'to throw; to toss'),
    (86950, 'verstecken; begraben; aufziehen', 'verstecken; begraben'),
    (56667, 'to hide; to stash; to bury; to raise', 'to hide; to stash; to bury'),
    (181413, 'Einberufung (Militär); Erhebung (Steuern); Verbrauch (Strom)', 'Einberufung (Militär)'),
    (138558, 'conscription / military draft; collection (taxes); consumption (electricity)', 'conscription / military draft'),
    (159942, 'призов (до війська); збір; споживання (струму)', 'призов (до війська)');

create temp table v57_del (id bigint primary key, text text not null);
insert into v57_del (id, text) values
    (180018, 'Dachpappe; Papa (veraltet); Gesicht/Fresse (Slang)'),
    (137171, 'roofing felt / tar paper; dad (dated); mug/gob (slang)'),
    (158549, 'руберойд; тато (заст.)'),
    (180254, 'Würstchen; Wiener Würstchen'),
    (137399, 'frankfurter; Vienna sausage; hot dog sausage'),
    (10801, 'parówka'),
    (158782, 'сосиска');

-- rows of the same material the ruling leaves alone: asserted, so the boundary is in the file
create temp table v57_keep (id bigint primary key, text text not null);
insert into v57_keep (id, text) values
    (15283, 'pobór'),
    (1127, 'papa'),
    (194784, 'Rekrutierung; Einberufung (Militär)'),
    (193221, 'enlistment / recruitment (military); draft / levy (historical)'),
    (193799, 'набір (військ.); призов');

create temp table v57_move (id bigint primary key, from_sense bigint not null, to_sense bigint not null, text text not null);
insert into v57_move (id, from_sense, to_sense, text) values
    (32447, 40033, 40034, 'Wczora ògłosëlë rekrutacjã do wòjska dlô wszëtczich, co skùńczëlë 16 lat, a ni mają wiãcy jak 60.');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these rows
    select count(*) into c from public.translation where id in (select id from v57_edit union select id from v57_del);
    if c = 0 then return; end if;

    -- every row is still exactly the text it was measured with, one row each
    select count(*) into c from v57_edit e join public.translation t on t.id = e.id and t.text = e.old_text;
    if c <> 9 then raise exception 'v57: % of the rows to be cut still hold the measured text, expected all 9', c; end if;
    select count(*) into c from v57_del d join public.translation t on t.id = d.id and t.text = d.text;
    if c <> 7 then raise exception 'v57: % of the rows to be deleted still hold the measured text, expected all 7', c; end if;
    select count(*) into c from v57_keep k join public.translation t on t.id = k.id and t.text = k.text;
    if c <> 5 then raise exception 'v57: % of the rows the ruling leaves are not the measured ones', c; end if;

    -- the search rule still reproduces every stored normalized_text this file will overwrite
    select count(*) into c from v57_edit e join public.translation t on t.id = e.id
      where t.normalized_text is distinct from public.normalize_text(t.text);
    if c <> 0 then raise exception 'v57: % rows store a normalized_text that public.normalize_text() does not reproduce — the search rule has moved since this batch was measured', c; end if;
    -- and the new texts are keys of their own: not empty, and not the same row twice for one sense
    select count(*) into c from v57_edit e where public.normalize_text(e.new_text) = '';
    if c <> 0 then raise exception 'v57: % cut texts normalize to nothing, which would make a row unsearchable', c; end if;
    select count(*) into c from (
        select t.sense_id, t.language, e.new_text from v57_edit e join public.translation t on t.id = e.id
         group by 1, 2, 3 having count(*) > 1) x;
    if c <> 0 then raise exception 'v57: % cut texts would be the same row twice for one sense and language', c; end if;
    select count(*) into c from v57_edit e join public.translation t on t.id = e.id
      join public.translation o on o.sense_id = t.sense_id and o.language = t.language and o.text = e.new_text and o.id <> e.id;
    if c <> 0 then raise exception 'v57: % cut texts would repeat an answer row the same sense already states (unique on sense, language, text)', c; end if;

    -- the sentence to move is on the sense it was measured on, and the sense it belongs to exists
    select count(*) into c from v57_move m join public.example x on x.id = m.id
      where x.sense_id = m.from_sense and x.example = m.text;
    if c <> 1 then raise exception 'v57: example % is not on sense % with the measured text', 32447, 40033; end if;
    select count(*) into c from public.sense where id = 40034;
    if c <> 1 then raise exception 'v57: sense 40034 does not exist — nowhere to move the sentence to'; end if;
    raise notice 'v57: 9 rows to shorten and 7 rows to delete verified against live rows; the 5 rows the ruling leaves are the measured ones; the search rule still reproduces their stored keys';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v57_state as
select (select count(*) from public.translation)     as answers,
       (select count(*) from public.localized_text)  as texts,
       (select count(*) from public.example)         as examples,
       (select count(*) from public."quote")         as quotes,
       (select count(*) from public.sense)           as senses,
       (select count(*) from public.meaning)         as meanings,
       (select count(*) from public.kashubian_entry) as entries,
       (select count(*) from public.word_form)       as forms,
       (select md5(string_agg(t.language || '/' || t.text || '/' || coalesce(t.normalized_text, '<null>'), ',' order by t.id))
          from public.translation t
          where t.id not in (select id from v57_edit union select id from v57_del)) as answers_untouched,
       (select count(*) from public.translation t
          where t.id not in (select id from v57_edit union select id from v57_del)) as answers_untouched_n,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt) as texts_all,
       (select count(*) from public.sense s
          where not exists (select 1 from public.translation t where t.sense_id = s.id)) as senses_without_answers;

-- ---------------------------------------------------------------------------
-- 2. the cuts, matched by the row id and the exact text it states
-- ---------------------------------------------------------------------------
update public.translation t
   set text = e.new_text, normalized_text = public.normalize_text(e.new_text)
  from v57_edit e
 where t.id = e.id and t.text = e.old_text;

delete from public.translation t using v57_del d where t.id = d.id and t.text = d.text;

update public.example x
   set sense_id = m.to_sense
  from v57_move m
 where x.id = m.id and x.sense_id = m.from_sense and x.example = m.text;

-- ---------------------------------------------------------------------------
-- 3. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; h text;
begin
    if not exists (select 1 from public.translation where id in (select id from v57_edit union select id from v57_del)) then return; end if;

    -- every answer row this file does not address is byte-identical, text and key together
    select count(*) into c from public.translation;
    if c <> (select answers - 7 from v57_state) then
        raise exception 'v57: % answer rows, expected % — only the % ruled rows may be removed', c, (select answers - 7 from v57_state), 7;
    end if;
    select md5(string_agg(t.language || '/' || t.text || '/' || coalesce(t.normalized_text, '<null>'), ',' order by t.id)) into h
      from public.translation t where t.id not in (select id from v57_edit union select id from v57_del);
    if h is distinct from (select answers_untouched from v57_state) then
        raise exception 'v57: the % answer rows this file does not address are not byte-identical', (select answers_untouched_n from v57_state);
    end if;
    -- nothing else in the corpus moves at all
    select count(*) into c from public.localized_text;
    if c <> (select texts from v57_state) then raise exception 'v57: % text rows, expected unchanged — no definition or note is touched here', c; end if;
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language || '/' || lt.content, ',' order by lt.id)) into h
      from public.localized_text lt;
    if h is distinct from (select texts_all from v57_state) then raise exception 'v57: some localized_text content changed — this file does not edit definitions or notes'; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v57_state) then raise exception 'v57: % example rows, expected unchanged — one is re-pointed, none added or removed', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v57_state) then raise exception 'v57: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v57_state) then raise exception 'v57: % senses, expected unchanged — this file does not merge senses', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v57_state) then raise exception 'v57: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v57_state) then raise exception 'v57: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v57_state) then raise exception 'v57: % word-form rows, expected unchanged', c; end if;

    -- the cuts landed as ruled, and none of the ruled-away texts is left
    select count(*) into c from v57_edit e join public.translation t on t.id = e.id and t.text = e.new_text
      where t.normalized_text = public.normalize_text(e.new_text);
    if c <> 9 then raise exception 'v57: % of the cut rows do not state the shortened text with a key the search rule reproduces', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v57_edit) and t.text in (select old_text from v57_edit);
    if c <> 0 then raise exception 'v57: % rows still state the ruled-away gloss', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v57_del);
    if c <> 0 then raise exception 'v57: % of the deleted answer rows are still there', c; end if;
    select count(*) into c from v57_keep k join public.translation t on t.id = k.id and t.text = k.text;
    if c <> 5 then raise exception 'v57: % rows the ruling leaves unchanged were changed', c; end if;
    -- the sentence now stands on the sense it speaks about, and on no other
    select count(*) into c from public.example x join v57_move m on m.id = x.id where x.sense_id = m.to_sense;
    if c <> 1 then raise exception 'v57: example % was not moved to sense %', 32447, 40034; end if;
    select count(*) into c from public.example x join v57_move m on m.id = x.id where x.sense_id = m.from_sense;
    if c <> 0 then raise exception 'v57: example % still stands on sense %', 32447, 40033; end if;

    -- gòrączka 24453 is now the first sense in the corpus with no answer row: stated, not discovered.
    -- On the state before this file there were none, and only that one sense may appear.
    select count(*) into c from public.sense s
      where not exists (select 1 from public.translation t where t.sense_id = s.id);
    if c <> (select senses_without_answers + 1 from v57_state) then
        raise exception 'v57: % senses without an answer row, expected the % that had none before plus exactly gòrączka 24453', c, (select senses_without_answers from v57_state);
    end if;
    select count(*) into c from public.sense s
      where s.id in (6831, 14771, 24453, 38881, 40034, 40316) and not exists (select 1 from public.translation t where t.sense_id = s.id)
        and s.id <> 24453;
    if c <> 0 then raise exception 'v57: % senses besides gòrączka 24453 lost every answer row — tatk 40316 must keep pl:papa', c; end if;
    -- every sense read here still states exactly one definition
    select count(*) into c from (
        select s.id from public.sense s
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = s.id
               and lt.field = 'definition' and lt.language = 'pl'
         where s.id in (6831, 14771, 24453, 38881, 40034, 40316) group by 1 having count(lt.id) <> 1) x;
    if c <> 0 then raise exception 'v57: % senses do not state exactly one definition', c; end if;
    raise notice 'v57: 9 answer rows shortened, 7 deleted, 5 left exactly as measured, example 32447 moved to sense 40034; 7 fewer answer rows and nothing else moved';
end
$do$;
