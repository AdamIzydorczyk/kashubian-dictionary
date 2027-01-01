-- The twenty-four senses of the same-definition class that the owner ruled as structure, not wording
-- (D46, 2026-01-01): eighteen merge into the sense their article already states, six go because what
-- they answer is not this headword's meaning. Sheet:
-- dictionary/db/audit/same-definition-structural-questions.csv, 29 rows; the five rows the owner kept
-- apart (G4: zbiég, labas, mech, sztańda, miąszo) are not in this file — those articles really do
-- hold both meanings and their pairs stay in the class as wording work.
--
--   mònarchiô    G3  46461 → keeper 4357   shares its text with 4357   its answers go with it
--   môltëch      G1  46464 → keeper 4494   shares its text with 4494   its answers travel
--   mrëk         G2  46466 → keeper 35715  shares its text with 4621   its answers go with it
--   zdatny       G1  46475 → keeper 4900   shares its text with 4900   its answers travel
--   wej!         G1  46493 → keeper 6234   shares its text with 6234   its answers travel
--   wejle!       G1  46494 → keeper 6235   shares its text with 6235   its answers travel
--   nielusnosc   G1  46517 → keeper 7064   shares its text with 7064   its answers travel
--   nijak        G1  46521 → keeper 7391   shares its text with 7391   its answers travel
--   nizëna       G3  46523 → keeper 7484   shares its text with 7484   its answers go with it
--   òbrok        G1  46536 → keeper 8233   shares its text with 8233   its answers travel
--   włosati      G1  46541 → keeper 8436   shares its text with 8436   its answers travel
--   wòlny        G2  46546 → keeper 31660  shares its text with 8555   its answers go with it
--   wpalëc       G1  46549 → keeper 8704   shares its text with 8704   its answers travel
--   ùdór         G1  46557 → keeper 9386   shares its text with 9386   its answers travel
--   bestri       G1  46571 → keeper 10505  shares its text with 10505  its answers travel
--   përzna       G1  46593 → keeper 11294  shares its text with 11294  its answers travel
--   żôłnérz      G3  46814 → keeper 40045  shares its text with 40045  its answers go with it
--   meszati      G2  46879 → keeper 43726  shares its text with 3512   its answers travel
--   miłoscëwie   G1  46885 → keeper 4036   shares its text with 4036   its answers travel
--   nieszëkòwno  G1  46918 → keeper 7199   shares its text with 7199   its answers travel
--   nieszëkòwny  G1  46919 → keeper 7201   shares its text with 7201   its answers travel
--   niezdarnosc  G1  46924 → keeper 7337   shares its text with 7337   its answers travel
--   ùczale       G1  46945 → keeper 9332   shares its text with 9332   its answers travel
--   króm         G2  46959 → keeper 11578  shares its text with 11579  its answers go with it
--
-- Measured against production 1.0.65 before writing (queries /tmp/opencode/measure-structural.py and
-- gen-structural-sheet.py), and re-measured by the guards below:
--
--   * 23 of the 24 senses still state, byte for byte, the definition of the sibling their sheet row
--     names; in 4 of them the keeper the ruling points to is a third sense of that article, stating a
--     different text, because that is where the article already states this meaning. The one pair that does
--     not share its text is
--     `miłoscëwie` 46885/4036, separated by a wording batch: what is left there is a plain
--     duplicate-sense question — the two texts („Uprzejmie, z dobrotliwością; w sposób grzeczny i
--     łaskawy.“ and „W sposób pełen dobroci, łagodności.“) describe one adverb, and both of its
--     sentences fit either. The keeper's text is rewritten to cover both answer sets.
--   * 0 example, quotation, idiom or proverb row stands on any of the 24: every witness in
--     this class sits on the older sense, which is why a merge here cannot lose attestation. No
--     synonym, antonym or hyperonym edge touches them either.
--   * 104 answer rows sit on the 24 senses. 26 of them belong to the six senses whose answers
--     are the defect itself (króm 46959 answers the noun *pose*, `mònarchiô` 46461 *państwo*,
--     `nizëna` 46523 *niż* „than“ and a low-pressure area, `żôłnérz` 46814 *ważki* — also the genitive
--     plural of *ważka*, so the corpus matched a word form, not a meaning), and they leave with the
--     sense. Of the rows on the carried senses exactly 0 are byte-identical copies the keeper
--     already states (`mrëk` 46466 all 4, `wòlny` 46546 all 4, `króm` 46959 five of six — their
--     meanings are already stated at another position of the same article, which is what the ruling
--     found); the unique index on (sense_id, language, text) is why those may not be moved. The other
--     78 travel, with their ids: `meszati` 46879 brings the only correct answer set to the
--     properly worded sense 43726 of its own article, and 17 more bring wordings no keeper states.
--   * 25 meaning rows go and 25 articles re-densify their positions. Positions are
--     contiguous 1..n everywhere in this corpus except entry 19148, so this stays true afterwards.
--   * every merged sense carries exactly one row in localized_text — its own definition — so the text
--     leaving with the sense by the trigger of V1_0_18 is 24 definition rows.
--   * three carried answer rows state a second, wrong word inside them, and the ruling was to drop
--     that fragment: `òbrok` 46536 answers de:„Schrot (Getreide); Schrottplatz“, en:„coarse-ground
--     grain / groats (regional); scrapyard (variant of szrot)“, uk:„дерть (зерно); брухт“ — Schrottplatz,
--     scrapyard and брухт are Schrott, not the feed grain this sense defines. The rows are kept with
--     their ids and the fragment is cut.
--   * two definitions are re-worded because after the merge one sense is left holding text that does
--     not describe it: `ùczale` 9332, an adverb whose definition was adjective prose
--     („Gruntownie wykształcony w swojej dziedzinie…“), and `miłoscëwie` 4036, whose text named only
--     łagodność while the merged sense answers uprzejmość. Each new text states what the sense's own
--     answer rows and sentences state, is stated nowhere else in the corpus, and is guarded as such.
--
-- The mechanism is V1_0_58's and V1_0_50's: the keeper is always the earlier sense id, because that
-- is what the client and the event log hold. Every row id that hangs off a merged sense is captured
-- before anything moves and demanded back afterwards, by id.

-- ---------------------------------------------------------------------------
-- 0. the ruled merges and deletions, the carried-row trims, the re-worded definitions
-- ---------------------------------------------------------------------------
create temp table v66_merge (merged bigint primary key, keeper bigint not null, sibling bigint not null,
                             carry boolean not null);
insert into v66_merge (merged, keeper, sibling, carry) values
    (46461, 4357, 4357, false),
    (46464, 4494, 4494, true),
    (46466, 35715, 4621, false),
    (46475, 4900, 4900, true),
    (46493, 6234, 6234, true),
    (46494, 6235, 6235, true),
    (46517, 7064, 7064, true),
    (46521, 7391, 7391, true),
    (46523, 7484, 7484, false),
    (46536, 8233, 8233, true),
    (46541, 8436, 8436, true),
    (46546, 31660, 8555, false),
    (46549, 8704, 8704, true),
    (46557, 9386, 9386, true),
    (46571, 10505, 10505, true),
    (46593, 11294, 11294, true),
    (46814, 40045, 40045, false),
    (46879, 43726, 3512, true),
    (46885, 4036, 4036, true),
    (46918, 7199, 7199, true),
    (46919, 7201, 7201, true),
    (46924, 7337, 7337, true),
    (46945, 9332, 9332, true),
    (46959, 11578, 11579, false);

create temp table p66_here as
select count(*) as listed_here from v66_merge m join public.sense s on s.id = m.merged;

-- carried answer rows whose text states a second, wrong word: the fragment goes, the row stays
create temp table v66_trim (id bigint primary key, sense_id bigint not null, language char(2) not null,
                            old_text text not null, new_text text not null);
insert into v66_trim (id, sense_id, language, old_text, new_text) values
    (198890, 46536, 'de', $t66$Schrot (Getreide); Schrottplatz$t66$, $t66$Schrot (Getreide)$t66$),
    (198891, 46536, 'en', $t66$coarse-ground grain / groats (regional); scrapyard (variant of szrot)$t66$, $t66$coarse-ground grain / groats (regional)$t66$),
    (198892, 46536, 'uk', $t66$дерть (зерно); брухт$t66$, $t66$дерть (зерно)$t66$);

-- one sense left holding text that does not describe it: new wording from its own answers
create temp table v66_word (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v66_word (sense_id, old_text, new_text) values
    (9332, $t66$Gruntownie wykształcony w swojej dziedzinie; poparty lub nacechowany wiedzą.$t66$, $t66$W sposób świadczący o gruntownej wiedzy w swojej dziedzinie; z erudycją, mądrze.$t66$),
    (4036, $t66$W sposób pełen dobroci, łagodności.$t66$, $t66$W sposób pełen dobroci i łagodności; uprzejmie, życzliwie.$t66$);

-- the class, counted the way it was measured: groups of >=2 senses of one article stating one definition text
create function v66_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: the ruling is still the state of this database
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    select count(*) into c from v66_merge;
    if c <> 24 then raise exception 'v66: % ruled rows, expected 24', c; end if;

    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    if (select listed_here from p66_here) = 0 then return; end if;

    -- every pair exists, the keeper is the earlier id, and no keeper is itself being merged away
    select count(*) into c from v66_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v66: % rows name a sense that no longer exists', c; end if;
    select count(*) into c from v66_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v66: % rows do not keep the earliest sense id', c; end if;
    select count(*) into c from v66_merge m where exists (select 1 from v66_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v66: % keepers are themselves being merged away', c; end if;
    select count(*) into c from v66_merge m where m.sibling = m.merged;
    if c <> 0 then raise exception 'v66: % rows name the sense itself as the sibling they share their text with', c; end if;
    select count(*) into c from v66_merge m where m.keeper <> m.sibling;
    if c <> 4 then raise exception 'v66: % rows point at a third sense instead of the sibling they share their text with, expected the 4 measured', c; end if;

    -- the definitions: 23 of the 24 still state, byte for byte, the text of the sibling the sheet names —
    -- for 4 of them that sibling is not the keeper, which is what the ruling found — and exactly the
    -- one pair the ruling measured as separated is the exception
    select count(*) into c from v66_merge m
      join public.localized_text a on a.owner_table = 'sense' and a.owner_id = m.merged
           and a.field = 'definition' and a.language = 'pl'
      join public.localized_text b on b.owner_table = 'sense' and b.owner_id = m.sibling
           and b.field = 'definition' and b.language = 'pl'
      where a.content = b.content and btrim(a.content) <> '';
    if c <> 23 then raise exception 'v66: % pairs state one identical definition, expected 23', c; end if;
    select count(*) into c from public.localized_text a, public.localized_text b
      where a.owner_table = 'sense' and a.owner_id = 46885 and a.field = 'definition' and a.language = 'pl'
        and b.owner_table = 'sense' and b.owner_id = 4036 and b.field = 'definition' and b.language = 'pl'
        and (a.content <> $t66$Uprzejmie, z dobrotliwością; w sposób grzeczny i łaskawy.$t66$ or b.content <> $t66$W sposób pełen dobroci, łagodności.$t66$);
    if c <> 0 then raise exception 'v66: the miłoscëwie pair no longer states the two texts this file reads'; end if;
    select count(*) into c from v66_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged) <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v66: % merged senses carry something besides the one definition that leaves with them', c; end if;

    -- hyperonyms: ON DELETE RESTRICT, so a merge cannot pass over one
    select count(*) into c from v66_merge m join public.sense s on s.id = m.merged where s.hyperonym_id is not null;
    if c <> 0 then raise exception 'v66: % merged senses have a hyperonym', c; end if;
    select count(*) into c from v66_merge m join public.sense s on s.hyperonym_id = m.merged;
    if c <> 0 then raise exception 'v66: % merged senses are the hyperonym of another sense', c; end if;

    -- the answers, as measured: 104 rows on the 24 senses, of which 26 belong to the six
    -- senses whose answers are the defect, and exactly 0 of the carried rows duplicate their keeper
    select count(*) into c from public.translation t join v66_merge m on m.merged = t.sense_id;
    if c <> 104 then raise exception 'v66: % answer rows on the merged senses, expected the 104 measured', c; end if;
    select count(*) into c from public.translation t join v66_merge m on m.merged = t.sense_id and not m.carry;
    if c <> 26 then raise exception 'v66: % answer rows on the senses that drop with them, expected 26', c; end if;
    select count(*) into c from public.translation t join v66_merge m on m.merged = t.sense_id and m.carry
      where exists (select 1 from public.translation k where k.sense_id = m.keeper
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v66: % carried answer rows duplicate their keeper, expected 0', c; end if;

    -- attestation and edges: none, as measured — a merge of this class may not lose any
    select count(*) into c from public.example x join v66_merge m on m.merged = x.sense_id;
    if c <> 0 then raise exception 'v66: % example sentences on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public."quote" q join v66_merge m on m.merged = q.sense_id;
    if c <> 0 then raise exception 'v66: % quotations on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.idiom i join v66_merge m on m.merged = i.sense_id;
    if c <> 0 then raise exception 'v66: % idioms on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.proverb p2 join v66_merge m on m.merged = p2.sense_id;
    if c <> 0 then raise exception 'v66: % proverbs on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.synonym y join v66_merge m on m.merged in (y.sense_id, y.synonym_id);
    if c <> 0 then raise exception 'v66: % synonym edges on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.antonym a join v66_merge m on m.merged in (a.sense_id, a.antonym_id);
    if c <> 0 then raise exception 'v66: % antonym rows on the merged senses, expected none as measured', c; end if;

    -- the claims: every article that points at a merged sense also claims its keeper, so no article
    -- loses its last meaning (V1_0_7's constraint trigger would refuse that)
    select count(*) into c from public.meaning m2 join v66_merge g on g.merged = m2.sense_id;
    if c <> 25 then raise exception 'v66: % meaning rows on the merged senses, expected the 25 measured', c; end if;
    select count(*) into c from public.meaning m2 join v66_merge g on g.merged = m2.sense_id
      where not exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 0 then raise exception 'v66: % merged senses whose article does not also claim the keeper', c; end if;

    -- the re-densifying steps aside to positions 1001.., so no touched article may reach that range
    select count(*) into c from (select entry_id, max("position") as mx from public.meaning
                                  where sense_id in (select merged from v66_merge) group by 1) x
      where x.mx >= 1000;
    if c <> 0 then raise exception 'v66: % touched articles hold positions the re-densifying would step into', c; end if;

    -- the trims and the re-wordings are still the rows this file read
    select count(*) into c from v66_trim w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v66: % of the answer rows due a fragment cut are not the measured rows', c; end if;
    select count(*) into c from v66_trim w join public.translation k
      on k.sense_id = (select keeper from v66_merge where merged = w.sense_id)
     and k.language = w.language and k.text = w.new_text;
    if c <> 0 then raise exception 'v66: % trimmed texts are already stated by their keeper', c; end if;
    select count(*) into c from v66_word w join public.localized_text lt
      on lt.owner_table = 'sense' and lt.owner_id = w.sense_id and lt.field = 'definition' and lt.language = 'pl'
     where lt.content <> w.old_text;
    if c <> 0 then raise exception 'v66: % senses due new wording do not state the text this file reads', c; end if;
    select count(*) into c from v66_word w
      join public.localized_text w2 on w2.owner_table = 'sense' and w2.field = 'definition' and w2.language = 'pl'
           and w2.content = w.new_text
      join public.meaning m2 on m2.sense_id = w2.owner_id
     where w2.owner_id <> w.sense_id;
    if c <> 0 then raise exception 'v66: % planned definition texts are already stated by another sense', c; end if;

    select groups, pairs into g, p from v66_class();
    if g <> 616 or p <> 639 then raise exception 'v66: class is % groups / % pairs, expected 616 / 639', g, p; end if;
    raise notice 'v66: 24 ruled merges verified against live rows: 104 answer rows (26 leave, 78 travel), 25 claims, no attestation, no edge, class at 616 groups / 639 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before, and the ids of everything the merge is not allowed to lose
-- ---------------------------------------------------------------------------
create temp table v66_state as
select (select count(*) from public.sense)             as senses,
       (select count(*) from public.meaning)           as meanings,
       (select count(*) from public.translation)       as answers,
       (select count(*) from public.localized_text)    as texts,
       (select count(*) from public.example)           as examples,
       (select count(*) from public."quote")           as quotes,
       (select count(*) from public.idiom)             as idioms,
       (select count(*) from public.proverb)           as proverbs,
       (select count(*) from public.synonym)           as synonyms,
       (select count(*) from public.antonym)           as antonyms,
       (select count(*) from public.kashubian_entry)   as entries,
       (select count(*) from public.word_form)         as forms;

create temp table v66_carried (tbl text not null, id bigint not null, keeper bigint not null);
insert into v66_carried
select 'translation', t.id, g.keeper from public.translation t join v66_merge g on g.merged = t.sense_id and g.carry;

create temp table v66_row as
select t.id, t.sense_id, g.keeper, t.language, t.text,
       exists (select 1 from public.translation k where k.sense_id = g.keeper
                 and k.language = t.language and k.text = t.text) as do_drop,
       (t.id in (select id from v66_trim)) as do_trim
  from public.translation t join v66_merge g on g.merged = t.sense_id and g.carry;

create temp table v66_articles as
select distinct m2.entry_id from public.meaning m2 join v66_merge g on g.merged = m2.sense_id;

-- ---------------------------------------------------------------------------
-- 3. the answers: the six wrong senses lose their rows, the keeper takes every wording it does not
--    already state, and three carried rows lose the foreign word inside them
-- ---------------------------------------------------------------------------
delete from public.translation t using v66_merge g where t.sense_id = g.merged and not g.carry;

delete from public.translation t using v66_row r where t.id = r.id and r.do_drop;

update public.translation t
   set sense_id = r.keeper
  from v66_row r
 where t.id = r.id and not r.do_drop;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v66_trim w
 where t.id = w.id;

-- ---------------------------------------------------------------------------
-- 4. the claims go; positions are re-densified as V1_0_33, V1_0_50 and V1_0_58 do
-- ---------------------------------------------------------------------------
create temp table v66_claim_removed as
select m2.id from public.meaning m2 join v66_merge g on g.merged = m2.sense_id;

delete from public.meaning m using v66_claim_removed gone where m.id = gone.id;

-- positions are re-densified in two passes. A single pass cannot do it: the unique index on
-- (entry_id, position) refuses a row taking a number another row still holds, and the check constraint
-- ck_meaning_position_positive forbids V1_0_33's detour through negative numbers. So the touched rows
-- step aside to a range no article reaches (12 is the largest number of meanings one article holds),
-- and then take their final numbers.
create temp table v66_renumber as
select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
  from public.meaning m join v66_articles a on a.entry_id = m.entry_id;

update public.meaning m set "position" = r.np + 1000 from v66_renumber r where m.id = r.id;
update public.meaning m set "position" = m."position" - 1000 from v66_renumber r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 5. the merged senses go, last: their one definition row leaves with them by V1_0_18's trigger
-- ---------------------------------------------------------------------------
delete from public.sense s using v66_merge g where s.id = g.merged;

-- ---------------------------------------------------------------------------
-- 6. the two definitions that would otherwise describe the wrong thing
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = w.new_text
  from v66_word w
 where lt.owner_table = 'sense' and lt.owner_id = w.sense_id
   and lt.field = 'definition' and lt.language = 'pl';

-- ---------------------------------------------------------------------------
-- 7. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from p66_here) = 0 then return; end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v66_state) - 24 then
        raise exception 'v66: % senses, expected % minus the 24 merged away', c, (select senses from v66_state);
    end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v66_state) - 25 then
        raise exception 'v66: % meaning rows, expected % minus the 25 claims that went',
                c, (select meanings from v66_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v66_state) - 26 - 0 then
        raise exception 'v66: % answer rows, expected % minus the 26 of the senses that drop with them '
                        'and the 0 copies their keepers already state',
                c, (select answers from v66_state);
    end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v66_state) - 24 then
        raise exception 'v66: % text rows, expected % minus the 24 definitions that left with their sense',
                c, (select texts from v66_state);
    end if;
    select count(*) into c from public.example;
    if c <> (select examples from v66_state) then raise exception 'v66: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v66_state) then raise exception 'v66: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v66_state) then raise exception 'v66: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v66_state) then raise exception 'v66: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v66_state) then raise exception 'v66: % synonym rows, expected unchanged', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v66_state) then raise exception 'v66: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v66_state) then raise exception 'v66: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v66_state) then raise exception 'v66: % word-form rows, expected unchanged', c; end if;

    -- every carried row still exists with its id, on its keeper: 78 rows, of which three carry the
    -- cut text this file names. A count cannot see a row that was replaced rather than carried.
    select count(*) into c
      from v66_carried w join public.translation t on t.id = w.id and t.sense_id = w.keeper
      join v66_row r on r.id = w.id
      where not r.do_trim and (t.text is distinct from r.text
                               or t.normalized_text is distinct from public.normalize_text(r.text));
    if c <> 0 then raise exception 'v66: % of the moved answer rows do not state the same text with the same key on the keeper', c; end if;
    select count(*) into c
      from v66_trim w join public.translation t on t.id = w.id
      join v66_merge g on g.keeper = t.sense_id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(t.text);
    if c <> 0 then raise exception 'v66: % of the three trimmed rows do not state the cut text on their keeper', c; end if;
    select count(*) into c from v66_row r where not exists (select 1 from public.translation t where t.id = r.id);
    if c <> 0 then raise exception 'v66: % carried rows disappeared, expected the 0 copies', c; end if;

    -- nothing may point at a merged sense any more
    select count(*) into c from v66_merge g
      where exists (select 1 from public.meaning m2 where m2.sense_id = g.merged)
         or exists (select 1 from public.translation t where t.sense_id = g.merged)
         or exists (select 1 from public.example x where x.sense_id = g.merged)
         or exists (select 1 from public."quote" q where q.sense_id = g.merged)
         or exists (select 1 from public.idiom i where i.sense_id = g.merged)
         or exists (select 1 from public.proverb p2 where p2.sense_id = g.merged)
         or exists (select 1 from public.localized_text lt where lt.owner_table = 'sense' and lt.owner_id = g.merged)
         or exists (select 1 from public.synonym y where g.merged in (y.sense_id, y.synonym_id))
         or exists (select 1 from public.antonym a where g.merged in (a.sense_id, a.antonym_id))
         or exists (select 1 from public.sense s where s.hyperonym_id = g.merged);
    if c <> 0 then raise exception 'v66: % merged senses still have rows pointing at them', c; end if;

    -- the touched articles hold their meanings densely from 1, and every keeper still has its claim
    select count(*) into c from (
        select m.entry_id, count(*) as n, min(m."position") as lo, max(m."position") as hi,
               count(distinct m."position") as nd
          from public.meaning m join v66_articles a on a.entry_id = m.entry_id
         group by 1) x
      where x.lo <> 1 or x.hi <> x.n or x.nd <> x.n;
    if c <> 0 then raise exception 'v66: % articles do not hold their meanings densely from 1 after the merge', c; end if;
    select count(*) into c from v66_articles a
      where not exists (select 1 from public.meaning m where m.entry_id = a.entry_id);
    if c <> 0 then raise exception 'v66: % of the touched articles lost their last meaning', c; end if;

    -- the two re-worded definitions state what was planned, once each, and no sense of that article
    -- is worded alike with another
    select count(*) into c from v66_word w join public.localized_text lt
      on lt.owner_table = 'sense' and lt.owner_id = w.sense_id and lt.field = 'definition' and lt.language = 'pl'
     where lt.content = w.new_text;
    if c <> 2 then raise exception 'v66: % of the two senses do not state the planned definition, expected 2', c; end if;
    select count(*) into c from v66_word w
      where (select count(*) from public.localized_text lt2
              where lt2.owner_table = 'sense' and lt2.field = 'definition' and lt2.language = 'pl'
                and lt2.content = w.new_text) <> 1;
    if c <> 0 then raise exception 'v66: % planned definition texts are stated more than once in the corpus', c; end if;

    -- the class, re-measured: the 24 pairs left it with their senses, nothing else did
    select groups, pairs into g, p from v66_class();
    if g <> 592 or p <> 615 then raise exception 'v66: class left at % groups / % pairs, expected 592 / 615', g, p; end if;
    raise notice 'v66: 24 senses ruled as structure are one sense or gone; the same-definition class stands at 592 groups / 615 pairs; every other row unchanged';
end
$do$;

drop function v66_class();
