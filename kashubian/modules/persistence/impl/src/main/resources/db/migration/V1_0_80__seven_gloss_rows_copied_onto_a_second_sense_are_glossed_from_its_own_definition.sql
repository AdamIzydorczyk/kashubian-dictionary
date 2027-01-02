-- Batch 09a — the clean-shape true-bleed class (Q11, D47 scope ruling): two senses of one article that
-- differ in both their definitions and their answer sets yet state one byte-identical gloss row, and in the
-- listed languages that row is the ONLY row of that language on both sides — the source copied one gloss
-- onto two senses. Sheet: dictionary/db/audit/umbrella-bleed-batch-09a-decisions.csv — the first 25
-- clean-shape units, each judged from the pair's own definitions under the owner's “go” (D57) with the
-- sheet's own options: (a) keep both when the gloss really translates both readings, (b) one side keeps it
-- and the other row is re-glossed from its sense's OWN definition (the D43 rule, the same class of action
-- 11a applied), (c) an unfittable gloss on either side is an answer-quality question — none merged, none
-- structural: no sense, definition, answer or claim row is added or removed here.
--
-- Ruled KEEP (the gloss genuinely serves both readings — isomorphic polysemy): amen, akùrôt, hewò ×2,
-- żebë, jaczi ×2, jaje, jezorzësto, miono, beczka, człowiek, kanóna, kaszëbic, kaszlac, kąt, klekòt
-- (the stork-clatter pair 1195/3699), klepiskò — 18 units; their notes (including three owner
-- answer-quality notes: the jaje row carries a testicle slang gloss while entry 229 has no such sense;
-- człowiek 25700's definition is a stub; beczka's transferred sense is unglossed on both sides) are in
-- the decisions sheet.
--
-- Ruled RE-GLOSS (the copied row states the OTHER sense; 7 rows updated in place, by id):
--   row 61895 (sense 29982, en): „pharmacist; apothecary“ becomes „pharmacologist“ — the gloss states the FIRST sense (pharmacist, apothecary); this sense is the science specialist („lekoznawca“) — its own definition glosses as pharmacologist
--   row 111115 (sense 33164, uk): „стерилізувати; виснажувати (ґрунт)“ becomes „готувати корову до отелення або забою; перестати доїти“ — the gloss states the OTHER sense (sterilize/exhaust soil); this sense is „o krowie: przygotować na ocielenie albo ubój; zaprzestać doić“
--   row 82110 (sense 334, de): „Schwalben-“ becomes „Schöllkraut“ — the adjective prefix states the FIRST sense (of a swallow); this sense is the medicinal Papaveraceae plant (chelidonium majus) — Schöllkraut
--   row 111361 (sense 33285, uk): „однаковий“ becomes „однаковий; той самий“ — the half-gloss fits only „taki sam“; this sense also states „ten sam“ — its definition supplies той самий
--   row 60377 (sense 44010, en): „railway station; train station“ becomes „station building“ — the station-works gloss states the FIRST sense; this sense is „budynek kolejowy z kasami i poczekalnią“ — station building
--   row 111770 (sense 810, uk): „юдин; зрадницький“ becomes „хитрий; підступний“ — the Judas gloss states the OTHER sense; this sense is „o chytrym, podstępnym człowieku“ — хитрий, підступний
--   row 104423 (sense 1196, en): „bill-clattering (of a stork); clatter; rattle“ becomes „stork (colloquial)“ — the sound glosses state the OTHER sense; this sense is the colloquial name of the bird („potoczne określenie bociana“) — stork (colloquial); the de/uk rows of this sense still state sound glosses — answer-quality note to the owner
--
-- Measured against this schema state (1.0.79) before writing and asserted by the guards below: exactly the
-- 7 named rows stand with their measured texts, each the only row of its language on its sense; the
-- corpus is 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the same-definition class
-- is 202 groups / 208 pairs. After the replacement everything is UNCHANGED except the 7 texts (answer,
-- text, sense and meaning counts do not move; no class pair is touched — no definition text moves;
-- measured on the proof before this file was written).

-- ---------------------------------------------------------------------------
-- 0. the ruled rows: answer row id, sense, language, the measured old text, the gloss it will state
-- ---------------------------------------------------------------------------
create temp table v80_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v80_regen (id, sense_id, language, old_text, new_text) values
    (61895, 29982, $d80$en$d80$, $d80$pharmacist; apothecary$d80$, $d80$pharmacologist$d80$),
    (111115, 33164, $d80$uk$d80$, $d80$стерилізувати; виснажувати (ґрунт)$d80$, $d80$готувати корову до отелення або забою; перестати доїти$d80$),
    (82110, 334, $d80$de$d80$, $d80$Schwalben-$d80$, $d80$Schöllkraut$d80$),
    (111361, 33285, $d80$uk$d80$, $d80$однаковий$d80$, $d80$однаковий; той самий$d80$),
    (60377, 44010, $d80$en$d80$, $d80$railway station; train station$d80$, $d80$station building$d80$),
    (111770, 810, $d80$uk$d80$, $d80$юдин; зрадницький$d80$, $d80$хитрий; підступний$d80$),
    (104423, 1196, $d80$en$d80$, $d80$bill-clattering (of a stork); clatter; rattle$d80$, $d80$stork (colloquial)$d80$);

create temp table v80_here as
select count(*) as listed_here from v80_regen w join public.translation t on t.id = w.id;

create temp table v80_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

-- the class, counted the way the audit counts it (the v67…v79 function)
create function v80_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: every listed row is really the measured single row of its language
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v80_here) = 0 then
        raise notice 'v80: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v80_here) <> 7 then
        raise exception 'v80: only % of the 7 rows are here — the corpus is not the one the sheet measured',
            (select listed_here from v80_here);
    end if;
    select count(*) into c from v80_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v80: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v80_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v80: % senses hold more rows of the language than measured (the clean shape)', c; end if;
    select groups, pairs into g, p from v80_class();
    if g <> 202 or p <> 208 then raise exception 'v80: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v80_state) <> 184532 or (select texts from v80_state) <> 121229
       or (select senses from v80_state) <> 44049 or (select meanings from v80_state) <> 46275 then
        raise exception 'v80: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v80_state), (select texts from v80_state),
            (select senses from v80_state), (select meanings from v80_state);
    end if;
    raise notice 'v80: 7 copied gloss rows verified by id as the single clean-shape rows of their senses; class at 202 groups / 208 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-gloss — by id, matching the measured old text
-- ---------------------------------------------------------------------------
update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v80_regen w
  where t.id = w.id and t.text = w.old_text;

-- ---------------------------------------------------------------------------
-- 3. after: every row states its own gloss; nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v80_here) = 0 then
        raise notice 'v80: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v80_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v80: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v80_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v80: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v80_state) then raise exception 'v80: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v80_state) then raise exception 'v80: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v80_state) then raise exception 'v80: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v80_state) then raise exception 'v80: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v80_class();
    if g <> 202 or p <> 208 then
        raise exception 'v80: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v80: applied and verified: 7 copied gloss rows re-glossed from their senses'' own definitions (18 keep-both rulings recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
