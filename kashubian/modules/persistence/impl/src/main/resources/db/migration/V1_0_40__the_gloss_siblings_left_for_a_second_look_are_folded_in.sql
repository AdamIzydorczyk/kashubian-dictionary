-- the gloss siblings left for a human second look are folded into their list now
-- (owner ruling 2026-12-31 on the item-5 surfaces, tools/mt/item5-surfaces-001.md: „Rejoin the
-- 16”, measured honestly down to the individual pair before applying). V1_0_27 rejoined the 52
-- gloss rows a comma-split had cut inside a parenthesis and left 22 balanced rows of those senses
-- alone, because the database cannot say whether the author wrote them inside or outside the
-- parenthesis. The owner's second look says: fold them in. 12 sibling rows go into 10
-- parenthetical rows, before the closing parenthesis, in the review file's order —
-- `stokrotka (pospolita, łąkowa, polna)`, `stacja (badawcza, paliw, telewizyjna, radiowa)`,
-- `nie (z czasownikami miec, mùszec, mòc)`. Left, with the reason recorded: sense 43416
-- (`walczyć z (czymś, kimś)` + `mocować się`) and 45423 (`bardzo (Cię, Was) proszę` + `proszę`)
-- are two glosses, not one list — the parenthesis there holds complements or closes mid-row; and
-- senses 3884/8704 hold siblings whose parenthetical row the owner's own sense splits moved to
-- another sense, so folding them would undo a decided split. Six further siblings are no longer
-- rows at all. Matched by text, never by id; nothing else in the corpus moves.

-- ---------------------------------------------------------------------------
-- 0. the approved folds, and the measured shape they require
-- ---------------------------------------------------------------------------
create temp table v40_fold (sense_id bigint, target_text text, sibling text, ord int);
insert into v40_fold (sense_id, target_text, sibling, ord) values
    (1380, 'stokrotka (pospolita, łąkowa)', 'polna', 0),
    (7632, 'trzeba (powinno się, należy)', 'jest wymagane', 0),
    (7754, 'nauka (m.in. przedchrzcielna, przedmałżeńska)', 'przedkomunijna', 0),
    (19958, 'kuchenka (gazowa, mikrofalowa)', 'elektryczna', 0),
    (19958, 'kuchenka (gazowa, mikrofalowa)', 'węglowa', 1),
    (35130, 'prąd (myślowy, artystyczny)', 'intelektualny', 0),
    (35811, 'nie (z czasownikami miec, mùszec)', 'mòc', 0),
    (42869, 'znak (ruch ręką, latarką itp.)', 'głową', 0),
    (44348, 'stacja (badawcza, paliw)', 'telewizyjna', 0),
    (44348, 'stacja (badawcza, paliw)', 'radiowa', 1),
    (46991, 'saradela (siewna, pastewna)', 'uprawna', 0),
    (46999, 'opinia (o czymś, o kimś)', 'reputacja', 0);

create temp table v40_tgt as
select distinct f.sense_id, t.id, t.text
  from v40_fold f
  join translation t on t.sense_id = f.sense_id and t.language = 'pl' and t.text = f.target_text;
create temp table v40_sib as
select f.sense_id, f.sibling, f.ord, t.id
  from v40_fold f
  join translation t on t.sense_id = f.sense_id and t.language = 'pl'
       and t.normalized_text = public.normalize_text(f.sibling);

create temp table v40_state as
select (select count(*) from translation where language='pl')            as rows_pl,
       (select count(*) from translation)                                as rows_all,
       (select count(*) from sense)                                      as senses,
       (select count(*) from meaning)                                    as links,
       (select count(*) from localized_text)                             as texts,
       (select count(*) from translation where language='pl'
          and (length(text)-length(replace(text,'(','')))
            <> (length(text)-length(replace(text,')',''))))             as unbalanced,
       (select count(*) from (select sense_id, language, normalized_text from translation
            group by 1,2,3 having count(*) > 1) x)                       as dup_groups;

create temp table v40_untouched as
select t.id, t.sense_id, t.language, t.text, t.normalized_text
  from translation t
  where t.id not in (select id from v40_tgt union select id from v40_sib);

do $do$
declare c bigint;
begin
  -- the matched rows are the owner's review of gloss rows read out of the corpus; a schema that
  -- holds none of them (CI, a spec's Testcontainers database) matched nothing, and the counts
  -- below are the counts of that review
  if (select count(*) from v40_tgt) = 0 and (select count(*) from v40_sib) = 0 then return; end if;

  select count(*) into c from v40_tgt;
  if c <> 10 then raise exception 'v40: % parenthetical rows matched, expected 10', c; end if;
  select count(*) into c from v40_sib;
  if c <> 12 then raise exception 'v40: % sibling rows matched, expected 12', c; end if;
  -- each approved target is the only parenthetical row on its sense, balanced, and ends in ')'
  select count(*) into c from (select sense_id from v40_tgt group by 1 having count(*) > 1) x;
  if c <> 0 then raise exception 'v40: % senses carry two of the approved target rows', c; end if;
  select count(*) into c from v40_tgt
    where right(text,1) <> ')'
       or (length(text)-length(replace(text,'(','')))
        <> (length(text)-length(replace(text,')','')));
  if c <> 0 then raise exception 'v40: % target rows are not a closing parenthesis shape', c; end if;
  select count(*) into c from v40_sib where sibling like '%(%' or sibling like '%)%';
  if c <> 0 then raise exception 'v40: % sibling rows carry parentheses themselves', c; end if;
  -- the joined text may not duplicate another gloss of the same sense under any wording
  select count(*) into c from (
      select t.id, t.sense_id,
             left(t.text, length(t.text)-1) || ', '
               || string_agg(s.sibling, ', ' order by s.ord) || ')' as newtext
        from v40_tgt t join v40_sib s on s.sense_id = t.sense_id
       group by t.id, t.sense_id, t.text
    ) j
    join translation t2 on t2.sense_id = j.sense_id and t2.language = 'pl' and t2.id <> j.id
       and t2.normalized_text = public.normalize_text(j.newtext);
  if c <> 0 then raise exception 'v40: % joined glosses would duplicate an existing row', c; end if;
  raise notice 'v40: % sibling rows on % senses matched the measured shape', 12, 10;
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. fold: the parenthetical row stands with its list completed, the sibling rows go
-- ---------------------------------------------------------------------------
create temp table v40_new as
select t.id, t.sense_id, t.text as old_text,
       left(t.text, length(t.text)-1) || ', ' || string_agg(s.sibling, ', ' order by s.ord) || ')' as new_text
  from v40_tgt t join v40_sib s on s.sense_id = t.sense_id
 group by t.id, t.sense_id, t.text;

update translation t
   set text = n.new_text, normalized_text = public.normalize_text(n.new_text)
  from v40_new n where t.id = n.id;

delete from translation t using v40_sib s where t.id = s.id;

-- ---------------------------------------------------------------------------
-- 2. loudness: every claim this file makes is re-checked
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
  -- the same note as above: the arithmetic below is the arithmetic of the twelve rows this file
  -- folded away, and it is only askable where the review matched rows to fold
  if (select count(*) from v40_sib) = 0 then return; end if;

  select count(*) into c from translation where language='pl';
  if c <> (select rows_pl from v40_state) - 12 then
    raise exception 'v40: pl rows are %, expected % minus 12', c, (select rows_pl from v40_state);
  end if;
  select count(*) into c from translation;
  if c <> (select rows_all from v40_state) - 12 then raise exception 'v40: % rows in total', c; end if;
  if (select count(*) from sense) <> (select senses from v40_state) then raise exception 'v40: a sense moved'; end if;
  if (select count(*) from meaning) <> (select links from v40_state) then raise exception 'v40: a link moved'; end if;
  if (select count(*) from localized_text) <> (select texts from v40_state) then raise exception 'v40: a text block moved'; end if;

  -- the 10 standing rows say exactly the approved text, with the key the same rule writes
  select count(*) into c from translation t join v40_new n on t.id = n.id
    where t.text <> n.new_text or t.normalized_text <> public.normalize_text(n.new_text);
  if c <> 0 then raise exception 'v40: % joined rows are not the approved text/key', c; end if;
  select count(*) into c from v40_new n where not exists (select 1 from translation t where t.id = n.id);
  if c <> 0 then raise exception 'v40: % joined rows missing', c; end if;
  -- and every sibling row is gone from its sense
  select count(*) into c from v40_sib s where exists (select 1 from translation t where t.id = s.id);
  if c <> 0 then raise exception 'v40: % sibling rows still exist', c; end if;

  -- nothing else in the corpus changed, byte for byte
  select count(*) into c from v40_untouched u join translation t using (id)
    where t.text is distinct from u.text or t.normalized_text is distinct from u.normalized_text
       or t.sense_id is distinct from u.sense_id or t.language is distinct from u.language;
  if c <> 0 then raise exception 'v40: % rows outside the fold changed', c; end if;
  select count(*) into c from v40_untouched u where not exists (select 1 from translation t where t.id = u.id);
  if c <> 0 then raise exception 'v40: % rows outside the fold disappeared', c; end if;

  -- V1_0_27's invariant still holds: no gloss row keeps an unclosed parenthesis
  select count(*) into c from translation where language='pl'
    and (length(text)-length(replace(text,'(',''))) <> (length(text)-length(replace(text,')','')));
  if c <> (select unbalanced from v40_state) then raise exception 'v40: unbalanced parenthesis rows: %', c; end if;

  -- no row now duplicates a joined gloss under any wording (the corpus holds a few
  -- case/whitespace twins already — the unique key is the raw text — so the count is not the
  -- claim; what is claimed is that this file creates no new twin of a text it wrote)
  select count(*) into c from translation t join v40_new n on t.sense_id = n.sense_id
    and t.language='pl' and t.id <> n.id
    and t.normalized_text = public.normalize_text(n.new_text);
  if c <> 0 then raise exception 'v40: % rows duplicate a joined gloss', c; end if;

  raise notice 'v40: % sibling gloss rows folded into % parenthetical rows, pl rows %, gloss duplicate groups % -> %',
    12, 10, (select count(*) from translation where language='pl'),
    (select dup_groups from v40_state),
    (select count(*) from (select sense_id, language, normalized_text from translation
        group by 1,2,3 having count(*) > 1) x);
end
$do$;
