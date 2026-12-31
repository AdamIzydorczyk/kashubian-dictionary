-- Sixteen name senses whose whole definition was `Imię żeńskie.`/`Imię męskie.` now state which name they
-- are. Sheet: dictionary/db/audit/rewording-batch-06-names.csv, approved by the owner as drafted (D40); the
-- class was measured per shape and ruled in D39, where the owner kept these senses two — because they answer
-- to different names — and asked for a definition that says which.
--
--    18084  Bògdana      Żeńskie imię odpowiadające formie Bogdana — pisane przez „g“, w przeciwieństwie do wariantu przez „h“.
--    18885  Bògdana      Żeńskie imię odpowiadające formie Bohdana; wariant tego imienia pisany przez „h“.
--    18514  Bògdón       Męskie imię odpowiadające formie Bogdan.
--    18886  Bògdón       Męskie imię odpowiadające formie Bohdan; wariant tego imienia pisany przez „h“.
--    18085  Bògùchwała   Żeńskie imię; tak też nazywa się miasto w województwie podkarpackim.
--    18148  Dąbrówka     Żeńskie imię; w korpusie poświadczone w zdaniu „Swòji córce dôł na miono Dąbrówka“. Jako nazwa miejscowości ma osobne znaczenie.
--    18259  Léna         Żeńskie imię, które w innych językach odpowiada formom Helena, Helen, Олена, Гелена.
--    18260  Léna         Żeńskie imię odpowiadające formie Lena; tak też nazywa się rzeka na Syberii.
--     5789  Miłosłôw     Męskie imię; tak też nazywa się miejscowość Miłosław w Polsce.
--    18838  Sylwester    Męskie imię odpowiadające formie Sylwester, Sylvester, Silvester; jako zabawa w ostatni dzień roku ma osobne znaczenie.
--    18421  Sława        Żeńskie imię; tak też nazywa się miejscowość Sława w województwie lubuskim.
--    18310  Émanuela     Żeńskie imię odpowiadające formie Manuela; żeńska postać imienia Manuel.
--     5632  Émanuél      Męskie imię odpowiadające formie Emanuel; w korpusie poświadczone w zdaniach „Émanuél to miono ò biblijnym pòchòdzenim“ i „Pò starkù dostôł na miono Émanuél“.
--    18888  Émanuél      Męskie imię odpowiadające formie Manuel.
--     8109  Òdo          Męskie imię odpowiadające formie Odo.
--    18916  Òdo          Męskie imię odpowiadające formie Odon; to samo imię w pisowni przez „n“.
--
-- What the measurement says (queries /home/aiagent/work/ph62.sql, ph63.sql, ph71.sql; the shapes sheet is
-- dictionary/db/audit/placeholder-shapes.csv):
--
--   * The class is 891 senses, and 817 of them are not a defect (D39): a kind marker with nothing competing
--     with it. These 16 are the name half of the 74 where a placeholder does compete with something — either
--     a second sense under the same headword (Bògdana, Bògdón, Léna, Émanuél, Òdo) or a second referent its
--     own answer rows name (a town: Sława, Miłosław, Boguchwała; a river: the Lena of 18260).
--   * Every draft is written from that sense's own answer rows and its own sentences, nothing else. The
--     generator refused a draft naming a foreign form the sense does not answer with, and no two senses of one
--     article end up worded alike. `Émanuél` 5632 quotes its own two sentences, `Dąbrówka` 18148 its own.
--   * All 16 currently state one of exactly two texts (`Imię żeńskie.` / `Imię męskie.`) — counted here, not
--     assumed — and each of the 16 senses states exactly one definition row.
--   * Nothing else is touched: no answer row, sentence, quotation, synonym, meaning or sense is involved, and
--     a definition row has no search key (`localized_text` has no normalized column), so this file changes 16
--     text values and nothing else can move. The loudness block hashes every text row that is not one of the
--     16 and demands the hash back.

-- ---------------------------------------------------------------------------
-- 0. the approved re-wordings, and whether this database is the corpus they were drafted from
-- ---------------------------------------------------------------------------
create temp table v59_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v59_def (sense_id, old_text, new_text) values
    (18084, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię odpowiadające formie Bogdana — pisane przez „g“, w przeciwieństwie do wariantu przez „h“.$d59$),
    (18885, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię odpowiadające formie Bohdana; wariant tego imienia pisany przez „h“.$d59$),
    (18514, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Bogdan.$d59$),
    (18886, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Bohdan; wariant tego imienia pisany przez „h“.$d59$),
    (18085, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię; tak też nazywa się miasto w województwie podkarpackim.$d59$),
    (18148, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię; w korpusie poświadczone w zdaniu „Swòji córce dôł na miono Dąbrówka“. Jako nazwa miejscowości ma osobne znaczenie.$d59$),
    (18259, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię, które w innych językach odpowiada formom Helena, Helen, Олена, Гелена.$d59$),
    (18260, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię odpowiadające formie Lena; tak też nazywa się rzeka na Syberii.$d59$),
    (5789, $d59$Imię męskie.$d59$, $d59$Męskie imię; tak też nazywa się miejscowość Miłosław w Polsce.$d59$),
    (18838, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Sylwester, Sylvester, Silvester; jako zabawa w ostatni dzień roku ma osobne znaczenie.$d59$),
    (18421, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię; tak też nazywa się miejscowość Sława w województwie lubuskim.$d59$),
    (18310, $d59$Imię żeńskie.$d59$, $d59$Żeńskie imię odpowiadające formie Manuela; żeńska postać imienia Manuel.$d59$),
    (5632, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Emanuel; w korpusie poświadczone w zdaniach „Émanuél to miono ò biblijnym pòchòdzenim“ i „Pò starkù dostôł na miono Émanuél“.$d59$),
    (18888, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Manuel.$d59$),
    (8109, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Odo.$d59$),
    (18916, $d59$Imię męskie.$d59$, $d59$Męskie imię odpowiadające formie Odon; to samo imię w pisowni przez „n“.$d59$);

create temp table p59_here as
select count(*) as listed_here from v59_def d join public.sense s on s.id = d.sense_id;

do $do$
declare c bigint;
begin
    select count(*) into c from v59_def;
    if c <> 16 then raise exception 'v59: % approved re-wordings, expected 16', c; end if;

    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    if (select listed_here from p59_here) = 0 then return; end if;

    -- every sense is here, states exactly one Polish definition, and states exactly the text the sheet read
    select count(*) into c from v59_def d
      where not exists (select 1 from public.localized_text lt
                          where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
                            and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text);
    if c <> 0 then raise exception 'v59: % senses do not state the text this batch was drafted against', c; end if;
    select count(*) into c from (
        select d.sense_id from v59_def d join public.localized_text lt
               on lt.owner_table = 'sense' and lt.owner_id = d.sense_id and lt.field = 'definition'
         group by 1 having count(*) <> 1) x;
    if c <> 0 then raise exception 'v59: % senses do not state exactly one definition', c; end if;

    -- the two texts the class states, counted rather than trusted
    select count(*) into c from v59_def d
      where d.old_text in ('Imię żeńskie.', 'Imię męskie.');
    if c <> 16 then raise exception 'v59: % of the 16 senses state one of the two kind markers, expected all 16', c; end if;

    -- no draft is empty, shorter than the kind marker it replaces, or a copy of another sense's draft
    select count(*) into c from v59_def d where btrim(d.new_text) = '' or length(d.new_text) <= length(d.old_text);
    if c <> 0 then raise exception 'v59: % drafts do not state more than the kind marker they replace', c; end if;
    select count(*) into c from (
        select m.sense_id, n.sense_id from v59_def m, v59_def n
         where m.sense_id < n.sense_id and m.new_text = n.new_text
           and exists (select 1 from public.meaning a, public.meaning b
                        where a.sense_id = m.sense_id and b.sense_id = n.sense_id and a.entry_id = b.entry_id)) x;
    if c <> 0 then raise exception 'v59: % pairs of senses under one headword would be worded alike', c; end if;

    -- what the batch says about the senses it does not touch: the neighbours it distinguishes itself from
    select count(*) into c from public.sense s
      where s.id in (18084, 18885, 18514, 18886, 18259, 18260, 5632, 18888, 8109, 18916,
                     18148, 18838, 18310, 18085, 5789, 18421);
    if c <> 16 then raise exception 'v59: % of the 16 senses exist, expected 16', c; end if;
    select count(*) into c from public.meaning m
      where m.sense_id in (select sense_id from v59_def);
    if c <> 16 then raise exception 'v59: % meaning rows over the 16 senses, expected one each', c; end if;
    raise notice 'v59: 16 name senses verified against live rows, each stating the kind marker this batch replaces';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, and every text row this file is not allowed to reach
-- ---------------------------------------------------------------------------
create temp table v59_state as
select (select count(*) from public.localized_text)                     as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition')          as defs,
       (select count(*) from public.translation)                        as answers,
       (select count(*) from public.example)                            as examples,
       (select count(*) from public."quote")                            as quotes,
       (select count(*) from public.idiom)                              as idioms,
       (select count(*) from public.proverb)                            as proverbs,
       (select count(*) from public.sense)                              as senses,
       (select count(*) from public.meaning)                            as meanings,
       (select count(*) from public.synonym)                            as synonyms,
       (select count(*) from public.antonym)                            as antonyms,
       (select count(*) from public.kashubian_entry)                    as entries,
       (select count(*) from public.word_form)                          as forms,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language
                              || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt
         where not (lt.owner_table = 'sense' and lt.field = 'definition'
                    and lt.owner_id in (select sense_id from v59_def))) as untouched_texts;

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact text it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v59_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. loudness: everything this file claims about what it changed and left alone
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; h text;
begin
    if (select listed_here from p59_here) = 0 then return; end if;

    -- exactly 16 rows changed, and each of them now states its approved text
    select count(*) into c from public.localized_text lt join v59_def d
      on d.sense_id = lt.owner_id and lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl';
    if c <> 16 then raise exception 'v59: % definition rows over the 16 senses, expected 16', c; end if;
    select count(*) into c from public.localized_text lt join v59_def d
      on d.sense_id = lt.owner_id and lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
     where lt.content = d.new_text;
    if c <> 16 then raise exception 'v59: % of the 16 senses do not state the text the owner approved', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
        and lt.content in ('Imię żeńskie.', 'Imię męskie.')
        and lt.owner_id in (select sense_id from v59_def);
    if c <> 0 then raise exception 'v59: % of the 16 senses still state a bare kind marker', c; end if;

    -- no count moves anywhere: a definition is re-worded, no row is added or removed
    select count(*) into c from public.localized_text;
    if c <> (select texts from v59_state) then raise exception 'v59: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v59_state) then raise exception 'v59: % definition rows, expected unchanged', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v59_state) then raise exception 'v59: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v59_state) then raise exception 'v59: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v59_state) then raise exception 'v59: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v59_state) then raise exception 'v59: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v59_state) then raise exception 'v59: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v59_state) then raise exception 'v59: % senses, expected unchanged — this file merges nothing', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v59_state) then raise exception 'v59: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v59_state) then raise exception 'v59: % synonym rows, expected unchanged', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v59_state) then raise exception 'v59: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v59_state) then raise exception 'v59: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v59_state) then raise exception 'v59: % word-form rows, expected unchanged', c; end if;

    -- and the text of every row this file does not address is byte-for-byte what it was
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language
                          || '/' || lt.content, ',' order by lt.id))
      into h
      from public.localized_text lt
     where not (lt.owner_table = 'sense' and lt.field = 'definition'
                and lt.owner_id in (select sense_id from v59_def));
    if h is distinct from (select untouched_texts from v59_state) then
        raise exception 'v59: some localized_text row outside the 16 changed — this file re-words 16 definitions and nothing else';
    end if;
    raise notice 'v59: 16 name definitions re-worded from their own answer rows and sentences; every other text row byte-for-byte unchanged, no count moved';
end
$do$;
