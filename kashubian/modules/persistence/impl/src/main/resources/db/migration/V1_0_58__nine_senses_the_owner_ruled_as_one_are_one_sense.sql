-- The nine sense pairs the owner ruled as one sense in the same-definition class (D36, D37): the
-- repair half of that class went first as V1_0_57, this is the merge half. Sheet:
-- dictionary/db/audit/same-definition-pairs.csv — 9 rows carry the ruling "one sense", and they
-- collapse into eight articles because `zagrzôc sã` was ruled twice (9471/44685 and 44685/44686), so
-- those three senses are one sense and nine sense rows go.
--
--   czó(ł)! / czu(ł)!   45673 → 107      (entry 95)
--   kluta               38633 → 1314     (entry 1140)
--   zagrzôc             44684 → 3724     (entry 3263)
--   òbleczënk           43226 → 8261     (entry 7302)
--   zagrzôc sã     44685, 44686 → 9471   (entry 8301)
--   cëdôk               25294 → 14758    (entry 12889)
--   dzywnisa            28864 → 28862    (entry 25066)
--   naklejka            29747 → 29746    (entry 25749)
--
-- What the measurement of these nine pairs on live 1.0.57 shows (queries /home/aiagent/work/m58.sql,
-- d58.sql — the numbers below are that dump, not a recollection), and why every one of them is a merge
-- rather than a wording question:
--
--   * Eight of the nine pairs still state a byte-identical Polish definition. The ninth is `zagrzôc sã`
--     44686 („Stać się ciepłym lub gorącym.“, 29 characters) against 9471 („Stać się ciepłym lub
--     gorącym; rozgrzać się.“, 43): the two texts agree on the first 28 characters, where the shorter one
--     closes with „.“ and the keeper's goes on with „; rozgrzać się.” — the keeper states what the dropped
--     text states and names one more synonym for it. That is asserted as exactly one differing pair with
--     that measured relation between the texts, not hidden among eight equal ones.
--   * Neither side of any pair answers in the same words: 36 answer rows sit on the nine merged
--     senses and 0 of them are stated identically by the keeper (0 share only a search
--     key). So all 36 rows travel — a merge here adds wordings, it does not discard them. That is
--     what the ruling is for: `òbleczënk` 8261 answers `pl:ubranie, de:Kleidung, en:clothes; clothing;
--     garment, uk:одяг` and 43226 answers `pl:odzienie (słowo przestarzałe), de:Kleidung; Gewand
--     (veraltet), en:clothing; garments (dated), uk:одежа (заст.)` — one word, and the register lives on
--     as the qualifier of the answer, exactly as D31 ruled. Same for `naklejka` + `nalepka`, `cëdôk`,
--     `kluta` + `brudas(ka)`, `dzywnisa`, and the three senses of `zagrzôc sã`, which answer with
--     `ugrzać się (potocznie)`, `zagrzać się`, `rozgrzać się` — one meaning, three registers.
--   * 6 example sentences travel: one each on `cëdôk` 25294, `dzywnisa` 28864, `naklejka` 29747 and
--     `kluta` 38633 („Na ti kluce sã wszëtkò lepi.“, Sychta II, 172 — a sentence of the sense being merged
--     away, which is exactly why the merge may not simply drop it), and two on `òbleczënk` 43226 („Co za
--     piãkny òbleczënk.“, „Ni miec nic do òbleczënkù.“, Sychta III, 271). 0 of them collide with a sentence the
--     keeper already has, so none is lost and none is duplicated. No quotation, idiom or proverb stands
--     on any merged sense, and no antonym or incoming synonym edge does; one synonym edge travels
--     (`dzywnisa` 28864 → 16891 becomes 28862 → 16891) and it creates neither a self-link nor a second
--     edge to the same sense.
--   * 0 merged sense has a hyperonym and 0 is one for another sense — measured because
--     sense.hyperonym_id is ON DELETE RESTRICT, so a merge could not proceed over one.
--   * All 9 meaning rows of the merged senses are claims by an article that already claims the keeper
--     (every merged sense is claimed by exactly one article, and it is the keeper's own article —
--     `czó(ł)!` 95, `kluta` 1140, `zagrzôc` 3263, `òbleczënk` 7302, `zagrzôc sã` 8301, `cëdôk` 12889,
--     `dzywnisa` 25066, `naklejka` 25749), so those 9 rows simply go and no article loses its last
--     meaning, which the constraint trigger of V1_0_7 would refuse. Positions are re-densified as
--     V1_0_33/V1_0_50 do: entry 8301 goes from three meanings to one, the others from two to one.
--   * Every merged sense carries exactly one row in localized_text — its own definition — so the text
--     that leaves with the sense by the trigger of V1_0_18 is 9 definition rows, eight of them byte-identical
--     to the keeper's and one a prefix of it. Nothing else of any merged sense is dropped.
--
-- The mechanism is V1_0_50's, itself V1_0_34's: the keeper is always the earliest sense id, because
-- that is what the client and the event log hold. A guard this file adds on top of counting: the row
-- ids of every answer, example, quotation, idiom, proverb and synonym edge that hangs off a merged sense
-- are captured before anything moves, and each one is demanded back afterwards — a merge may not lose
-- attestation, and a count would not notice a row that was replaced by an equivalent one.
-- ---------------------------------------------------------------------------
-- 0. the ruled merges, and whether this database is the corpus the ruling read
-- ---------------------------------------------------------------------------
create temp table v58_merge (merged bigint primary key, keeper bigint not null);
insert into v58_merge (merged, keeper) values
    (25294, 14758),
    (28864, 28862),
    (29747, 29746),
    (38633, 1314),
    (43226, 8261),
    (44684, 3724),
    (44685, 9471),
    (44686, 9471),
    (45673, 107);

create temp table p58_here as
select count(*) as listed_here from v58_merge m join public.sense s on s.id = m.merged;

do $do$
declare c bigint;
begin
    select count(*) into c from v58_merge;
    if c <> 9 then raise exception 'v58: % ruled pairs, expected 9', c; end if;

    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    if (select listed_here from p58_here) = 0 then return; end if;

    -- both senses of every pair exist, the keeper is the earlier id, and no keeper is itself merged
    select count(*) into c from v58_merge m
      where not exists (select 1 from public.sense s where s.id = m.merged)
         or not exists (select 1 from public.sense s where s.id = m.keeper);
    if c <> 0 then raise exception 'v58: % pairs name a sense that no longer exists', c; end if;
    select count(*) into c from v58_merge m where m.keeper >= m.merged;
    if c <> 0 then raise exception 'v58: % pairs do not keep the earliest sense id', c; end if;
    select count(*) into c from v58_merge m where exists (select 1 from v58_merge k where k.merged = m.keeper);
    if c <> 0 then raise exception 'v58: % keepers are themselves being merged away', c; end if;

    -- the definitions: eight pairs identical on one row each, and exactly the one differing pair this
    -- file describes, whose merged text is a prefix of what the keeper already states
    select count(*) into c from v58_merge m
      join public.localized_text a on a.owner_table = 'sense' and a.owner_id = m.merged
           and a.field = 'definition' and a.language = 'pl'
      join public.localized_text b on b.owner_table = 'sense' and b.owner_id = m.keeper
           and b.field = 'definition' and b.language = 'pl'
      where a.content = b.content and btrim(a.content) <> '';
    if c <> 8 then raise exception 'v58: % pairs still state one identical definition, expected 8', c; end if;
    select count(*) into c from v58_merge m
      where exists (select 1 from public.localized_text a
                      where a.owner_table = 'sense' and a.owner_id = m.merged and a.field = 'definition' and a.language = 'pl')
        and exists (select 1 from public.localized_text b
                      where b.owner_table = 'sense' and b.owner_id = m.keeper and b.field = 'definition' and b.language = 'pl')
        and not exists (select 1 from public.localized_text a, public.localized_text b
                         where a.owner_table = 'sense' and a.owner_id = m.merged and a.field = 'definition' and a.language = 'pl'
                           and b.owner_table = 'sense' and b.owner_id = m.keeper and b.field = 'definition' and b.language = 'pl'
                           and a.content = b.content);
    if c <> 1 then raise exception 'v58: % pairs differ in their definition, expected exactly the one measured', c; end if;
    select count(*) into c from public.localized_text a, public.localized_text b
      where a.owner_table = 'sense' and a.owner_id = 44686 and a.field = 'definition' and a.language = 'pl'
        and b.owner_table = 'sense' and b.owner_id = 9471 and b.field = 'definition' and b.language = 'pl'
        and (length(a.content) = 0
             or left(a.content, length(a.content) - 1) <> left(b.content, length(a.content) - 1)
             or length(b.content) <= length(a.content)
             or substr(b.content, length(a.content), 1) <> ';');
    if c <> 0 then raise exception 'v58: the definition of 44686 is no longer the truncated form of 9471''s — this file may not drop a text the keeper does not state'; end if;
    select count(*) into c from v58_merge m
      where (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged) <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.merged and lt.field = 'definition' and lt.language = 'pl') <> 1
         or (select count(*) from public.localized_text lt where lt.owner_table = 'sense'
               and lt.owner_id = m.keeper and lt.field = 'definition' and lt.language = 'pl') <> 1;
    if c <> 0 then raise exception 'v58: % merged senses carry something besides the one definition that leaves with them', c; end if;

    -- hyperonyms: ON DELETE RESTRICT, so a merge cannot pass over one
    select count(*) into c from v58_merge m join public.sense s on s.id = m.merged where s.hyperonym_id is not null;
    if c <> 0 then raise exception 'v58: % merged senses have a hyperonym — the merge would drop it', c; end if;
    select count(*) into c from v58_merge m join public.sense s on s.hyperonym_id = m.merged;
    if c <> 0 then raise exception 'v58: % merged senses are the hyperonym of another sense', c; end if;

    -- the answers, as measured: 36 rows on the merged senses, 0 of them stated identically by the keeper,
    -- 0 sharing only a search key. If that has moved, the merge is not what was ruled.
    select count(*) into c from public.translation t join v58_merge m on m.merged = t.sense_id;
    if c <> 36 then raise exception 'v58: % answer rows on the merged senses, expected the 36 measured', c; end if;
    select count(*) into c from public.translation t join v58_merge m on m.merged = t.sense_id
      where exists (select 1 from public.translation k where k.sense_id = m.keeper
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v58: % answer rows are copies the keeper already states, expected 0', c; end if;
    select count(*) into c from public.translation t join v58_merge m on m.merged = t.sense_id
      where exists (select 1 from public.translation k where k.sense_id = m.keeper
                      and k.language = t.language and k.normalized_text = t.normalized_text and k.text <> t.text);
    if c <> 0 then raise exception 'v58: % answer rows would share a search key with one of the keeper''s, expected 0', c; end if;

    -- the attestation and the edges, as measured
    select count(*) into c from public.example x join v58_merge m on m.merged = x.sense_id;
    if c <> 6 then raise exception 'v58: % example rows on the merged senses, expected the 6 measured', c; end if;
    select count(*) into c from public.example x join v58_merge m on m.merged = x.sense_id
      where exists (select 1 from public.example k where k.sense_id = m.keeper and k.example = x.example);
    if c <> 0 then raise exception 'v58: % example rows the keeper already has, expected 0', c; end if;
    select count(*) into c from public."quote" q join v58_merge m on m.merged = q.sense_id;
    if c <> 0 then raise exception 'v58: % quotations on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.idiom i join v58_merge m on m.merged = i.sense_id;
    if c <> 0 then raise exception 'v58: % idioms on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.proverb p join v58_merge m on m.merged = p.sense_id;
    if c <> 0 then raise exception 'v58: % proverbs on the merged senses, expected none as measured', c; end if;
    select count(*) into c from public.synonym y join v58_merge m on m.merged = y.sense_id;
    if c <> 1 then raise exception 'v58: % synonym edges out of the merged senses, expected 1', c; end if;
    select count(*) into c from public.synonym y join v58_merge m on m.merged = y.synonym_id;
    if c <> 0 then raise exception 'v58: % synonym edges into the merged senses, expected 0', c; end if;
    select count(*) into c from public.antonym a join v58_merge m on m.merged in (a.sense_id, a.antonym_id);
    if c <> 0 then raise exception 'v58: % antonym rows on the merged senses, expected 0', c; end if;

    -- the claims: all 9 are made by an article that already claims the keeper, so no article loses its
    -- last meaning (V1_0_7's constraint trigger would refuse that) and no position is left to the keeper twice
    select count(*) into c from public.meaning m2 join v58_merge g on g.merged = m2.sense_id;
    if c <> 9 then raise exception 'v58: % meaning rows on the merged senses, expected 9', c; end if;
    select count(*) into c from public.meaning m2 join v58_merge g on g.merged = m2.sense_id
      where exists (select 1 from public.meaning k where k.entry_id = m2.entry_id and k.sense_id = g.keeper);
    if c <> 9 then raise exception 'v58: % of those articles do not also claim the keeper, expected 9 of them to claim it', c; end if;
    select count(*) into c from v58_merge g
      where not exists (select 1 from public.meaning k where k.entry_id in
                          (select m2.entry_id from public.meaning m2 where m2.sense_id = g.merged)
                        and k.sense_id = g.keeper);
    if c <> 0 then raise exception 'v58: % merged senses whose article does not keep a meaning after the merge', c; end if;
    raise notice 'v58: 9 ruled merges verified against live rows: 36 answer rows to move, 6 example sentences, 9 duplicate claims, no hyperonym, no colliding wording';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, and the ids of everything the merge is not allowed to lose
-- ---------------------------------------------------------------------------
create temp table v58_state as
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

-- every row that hangs off a merged sense, by id: afterwards each one must still exist, on the keeper
create temp table v58_carried (tbl text not null, id bigint not null, keeper bigint not null);
insert into v58_carried
select 'translation', t.id, g.keeper from public.translation t join v58_merge g on g.merged = t.sense_id;
insert into v58_carried
select 'example', x.id, g.keeper from public.example x join v58_merge g on g.merged = x.sense_id;
insert into v58_carried
select 'quote', q.id, g.keeper from public."quote" q join v58_merge g on g.merged = q.sense_id;
insert into v58_carried
select 'idiom', i.id, g.keeper from public.idiom i join v58_merge g on g.merged = i.sense_id;
insert into v58_carried
select 'proverb', p.id, g.keeper from public.proverb p join v58_merge g on g.merged = p.sense_id;
insert into v58_carried
select 'synonym', y.id, g.keeper from public.synonym y join v58_merge g on g.merged in (y.sense_id, y.synonym_id);
insert into v58_carried
select 'antonym', a.id, g.keeper from public.antonym a join v58_merge g on g.merged in (a.sense_id, a.antonym_id);

-- the answer rows with the work each is due: `drop` only when the keeper already states that very text
create temp table v58_row as
select t.id, t.sense_id, g.keeper, t.language, t.text,
       exists (select 1 from public.translation k where k.sense_id = g.keeper
                 and k.language = t.language and k.text = t.text) as do_drop
  from public.translation t join v58_merge g on g.merged = t.sense_id;

-- the articles whose claims change: their positions are re-densified afterwards
create temp table v58_articles as
select distinct m2.entry_id from public.meaning m2 join v58_merge g on g.merged = m2.sense_id;

-- ---------------------------------------------------------------------------
-- 2. the answers: the keeper takes every wording it does not already state
-- ---------------------------------------------------------------------------
delete from public.translation t using v58_row r where t.id = r.id and r.do_drop;

update public.translation t
   set sense_id = r.keeper
  from v58_row r
 where t.id = r.id and not r.do_drop;

-- ---------------------------------------------------------------------------
-- 3. the attestation and the edges travel. Nothing here duplicates: measured 0 collisions, and the
--    self-link / same-pair cleanup below is scoped to the senses this merge touched.
-- ---------------------------------------------------------------------------
update public.example   x set sense_id = g.keeper from v58_merge g where x.sense_id = g.merged;
update public.idiom     i set sense_id = g.keeper from v58_merge g where i.sense_id = g.merged;
update public.proverb   p set sense_id = g.keeper from v58_merge g where p.sense_id = g.merged;
update public."quote"   q set sense_id = g.keeper from v58_merge g where q.sense_id = g.merged;
update public.synonym   y set sense_id  = g.keeper from v58_merge g where y.sense_id  = g.merged;
update public.synonym   y set synonym_id = g.keeper from v58_merge g where y.synonym_id = g.merged;
update public.antonym   a set sense_id  = g.keeper from v58_merge g where a.sense_id  = g.merged;
update public.antonym   a set antonym_id = g.keeper from v58_merge g where a.antonym_id = g.merged;

delete from public.synonym y using public.synonym k
 where y.id > k.id and y.sense_id = k.sense_id and y.synonym_id = k.synonym_id
   and y.id in (select id from v58_carried where tbl = 'synonym');
delete from public.synonym y where y.sense_id = y.synonym_id
   and y.id in (select id from v58_carried where tbl = 'synonym');
delete from public.antonym a using public.antonym k
 where a.id > k.id and a.sense_id = k.sense_id and a.antonym_id = k.antonym_id
   and a.id in (select id from v58_carried where tbl = 'antonym');
delete from public.antonym a where a.sense_id = a.antonym_id
   and a.id in (select id from v58_carried where tbl = 'antonym');

-- ---------------------------------------------------------------------------
-- 4. the claims: every article that pointed at a merged sense already points at its keeper, so the
--    duplicate claim goes and the article keeps its meaning; positions are re-densified as V1_0_33
--    and V1_0_50 do
-- ---------------------------------------------------------------------------
create temp table v58_claim_gone as
select m2.id, m2.entry_id, m2.sense_id, g.keeper
  from public.meaning m2 join v58_merge g on g.merged = m2.sense_id;

delete from public.meaning m
 using v58_claim_gone gone
 where m.id = gone.id
   and exists (select 1 from public.meaning earlier
                where earlier.entry_id = gone.entry_id and earlier.sense_id = gone.keeper);

create temp table v58_claim_removed as
select g.id from v58_claim_gone g
 where not exists (select 1 from public.meaning m where m.id = g.id);

with ranked as (
    select m.id, row_number() over (partition by m.entry_id order by m."position", m.id) as np
      from public.meaning m join v58_articles a on a.entry_id = m.entry_id
)
update public.meaning m set "position" = r.np from ranked r where m.id = r.id;

-- ---------------------------------------------------------------------------
-- 5. the merged senses go, last: their one definition row leaves with them by V1_0_18's trigger,
--    and nothing else refers to them — everything above was moved off them first
-- ---------------------------------------------------------------------------
delete from public.sense s using v58_merge g where s.id = g.merged;

-- ---------------------------------------------------------------------------
-- 6. loudness: every claim this file makes is re-checked; any failure aborts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if (select listed_here from p58_here) = 0 then return; end if;

    select count(*) into c from public.sense;
    if c <> (select senses from v58_state) - 9 then
        raise exception 'v58: % senses, expected % minus the 9 merged away', c, (select senses from v58_state);
    end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v58_state) - (select count(*) from v58_claim_removed) then
        raise exception 'v58: % meaning rows, expected % minus the % duplicate claims',
                c, (select meanings from v58_state), (select count(*) from v58_claim_removed);
    end if;
    select count(*) into c from v58_claim_removed;
    if c <> 9 then raise exception 'v58: % duplicate claims removed, expected the 9 measured', c; end if;

    -- 36 answer rows moved and none was a copy, so the answer count does not move
    select count(*) into c from public.translation;
    if c <> (select answers from v58_state) - (select count(*) from v58_row where do_drop) then
        raise exception 'v58: % answer rows, expected the % that were there minus the % copies the keeper already stated',
                c, (select answers from v58_state), (select count(*) from v58_row where do_drop);
    end if;
    select count(*) into c from v58_row where do_drop;
    if c <> 0 then raise exception 'v58: % answer rows turned out to be copies; the ruling measured 0', c; end if;

    -- the definition text of a merged sense leaves with it: exactly one row per merged sense
    select count(*) into c from public.localized_text;
    if c <> (select texts from v58_state) - 9 then
        raise exception 'v58: % text rows, expected % minus the 9 definitions that left with their sense',
                c, (select texts from v58_state);
    end if;
    -- attestation and edges are not allowed to move in count
    select count(*) into c from public.example;
    if c <> (select examples from v58_state) then raise exception 'v58: % example rows, expected unchanged — a merge may not lose attestation', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v58_state) then raise exception 'v58: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.idiom;
    if c <> (select idioms from v58_state) then raise exception 'v58: % idiom rows, expected unchanged', c; end if;
    select count(*) into c from public.proverb;
    if c <> (select proverbs from v58_state) then raise exception 'v58: % proverb rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v58_state) then raise exception 'v58: % synonym rows, expected unchanged — no edge of a merged sense collided', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v58_state) then raise exception 'v58: % antonym rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v58_state) then raise exception 'v58: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v58_state) then raise exception 'v58: % word-form rows, expected unchanged', c; end if;

    -- every row the merge touched still exists, now on the keeper, with its text and search key intact.
    -- This is the guard a count cannot give: it fails if a row was replaced rather than carried.
    select count(*) into c
      from v58_carried w join public.translation t on t.id = w.id and t.sense_id = w.keeper
      join v58_row r on r.id = w.id
      where t.text is distinct from r.text or t.normalized_text is distinct from public.normalize_text(r.text);
    if c <> 0 then raise exception 'v58: % of the moved answer rows do not state the same text with the same key on the keeper', c; end if;
    select count(*) into c from v58_carried w join public.example x on x.id = w.id where x.sense_id = w.keeper;
    if c <> (select count(*) from v58_carried where tbl = 'example') then raise exception 'v58: % of the carried example sentences did not travel to the keeper, expected all %', c,
            (select count(*) from v58_carried where tbl = 'example'); end if;
    select count(*) into c from v58_carried w join public."quote" q on q.id = w.id where q.sense_id = w.keeper;
    if c <> (select count(*) from v58_carried where tbl = 'quote') then raise exception 'v58: % of the carried quotations did not travel, expected all %', c,
            (select count(*) from v58_carried where tbl = 'quote'); end if;
    select count(*) into c from v58_carried w join public.idiom i on i.id = w.id where i.sense_id = w.keeper;
    if c <> (select count(*) from v58_carried where tbl = 'idiom') then raise exception 'v58: % of the carried idioms did not travel, expected all %', c,
            (select count(*) from v58_carried where tbl = 'idiom'); end if;
    select count(*) into c from v58_carried w join public.proverb p on p.id = w.id where p.sense_id = w.keeper;
    if c <> (select count(*) from v58_carried where tbl = 'proverb') then raise exception 'v58: % of the carried proverbs did not travel, expected all %', c,
            (select count(*) from v58_carried where tbl = 'proverb'); end if;
    select count(*) into c from v58_carried w join public.synonym y on y.id = w.id
      where w.keeper in (y.sense_id, y.synonym_id) and y.sense_id <> y.synonym_id;
    if c <> (select count(*) from v58_carried where tbl = 'synonym') then raise exception 'v58: % of the carried synonym edges did not travel or became a self-link, expected all %', c,
            (select count(*) from v58_carried where tbl = 'synonym'); end if;
    select count(*) into c from v58_carried w join public.antonym a on a.id = w.id
      where w.keeper in (a.sense_id, a.antonym_id) and a.sense_id <> a.antonym_id;
    if c <> (select count(*) from v58_carried where tbl = 'antonym') then raise exception 'v58: % of the carried antonym edges did not travel, expected all %', c,
            (select count(*) from v58_carried where tbl = 'antonym'); end if;

    -- the nine keepers are now the whole article: one meaning, positions dense from 1, one definition
    select count(*) into c from (
        select m.entry_id, count(*) as n, min(m."position") as lo, max(m."position") as hi,
               count(distinct m."position") as nd
          from public.meaning m join v58_articles a on a.entry_id = m.entry_id
         group by 1) x
      where x.lo <> 1 or x.hi <> x.n or x.nd <> x.n;
    if c <> 0 then raise exception 'v58: % articles do not hold their meanings densely from 1 after the merge', c; end if;
    select count(*) into c from v58_merge g
      where exists (select 1 from public.meaning m2 where m2.sense_id = g.merged)
         or exists (select 1 from public.translation t where t.sense_id = g.merged)
         or exists (select 1 from public.example x where x.sense_id = g.merged)
         or exists (select 1 from public."quote" q where q.sense_id = g.merged)
         or exists (select 1 from public.idiom i where i.sense_id = g.merged)
         or exists (select 1 from public.proverb p where p.sense_id = g.merged)
         or exists (select 1 from public.localized_text lt where lt.owner_table = 'sense' and lt.owner_id = g.merged)
         or exists (select 1 from public.sense s where s.id = g.merged);
    if c <> 0 then raise exception 'v58: % merged senses still hold a row or still exist', c; end if;
    -- distinct keepers: one sense of the merge list is a keeper twice (9471 takes two merged senses),
    -- and a joined text row must not be counted twice for that
    select count(*) into c from (
        select k.keeper, count(lt.id) as n
          from (select distinct keeper from v58_merge) k
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.keeper
               and lt.field = 'definition' and lt.language = 'pl'
         group by 1) x
      where x.n <> 1;
    if c <> 0 then raise exception 'v58: % keepers do not state exactly one definition', c; end if;
    select count(*) into c from (
        select t.sense_id, t.language, t.text, count(*) from public.translation t
         where t.sense_id in (select keeper from v58_merge)
         group by 1,2,3 having count(*) > 1) x;
    if c <> 0 then raise exception 'v58: % keepers state one answer twice after the merge', c; end if;
    raise notice 'v58: 9 senses merged into 8 keepers, 36 answer rows and 6 example sentences carried, 9 duplicate claims removed, positions re-densified, nothing else moved';
end
$do$;
