-- Batch 09g — copied-gloss units 501–600 of the owner-commissioned analysis's pre-adjudication
-- (batch_09b_full_dataset_adjudication_analysis.md), continues D65 under the owner's “go” (D57). EVERY
-- re-gloss was verified against the sense's own definition before applying (10 units confirmed, none needed
-- correction in this range; unit 560 letkawi is the same sense pair as unit 33, already re-glossed by
-- V1_0_81). Decisions sheet: dictionary/db/audit/true-bleed-batch-09g-decisions.csv — 87 keep-both
-- rulings (reasons in the sheet), 10 units re-glossed (13 rows updated in place, by id), 2 units HELD as
-- owner data questions: sapérka 40330/40332 (the uk gloss саперна лопатка matches neither the soldier nor
-- the boots sense — possibly an undocumented third sense) and lësëc 42350/42351 (every gloss says „to
-- arrive“, unrelated to sniffing and stalking) — their rows are NOT touched.
--
-- Row-level only: nothing structural changes and no definition text moves, so the same-definition class
-- must not move. Measured against this schema state (1.0.85) before writing and asserted below: exactly the
-- 13 named rows with their measured texts, each the only row of its language on its sense; the corpus is
-- 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the class is 202 groups / 208 pairs.

create temp table v86_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v86_regen (id, sense_id, language, old_text, new_text) values
    (183671, 35447, $d86$de$d86$, $d86$dämpfen (Geräusch)$d86$, $d86$dämpfen (Gefühle)$d86$),
    (183676, 35448, $d86$de$d86$, $d86$dämpfen (Geräusch)$d86$, $d86$überwuchern; ersticken (Pflanzen)$d86$),
    (155319, 46083, $d86$uk$d86$, $d86$наріст$d86$, $d86$епіфіт$d86$),
    (125190, 37777, $d86$de$d86$, $d86$Verbreiten; Fördern$d86$, $d86$Bestockung (Botanik)$d86$),
    (107461, 37777, $d86$en$d86$, $d86$propagating; disseminating; fostering$d86$, $d86$tillering; vigorous growth (botany)$d86$),
    (116323, 37777, $d86$uk$d86$, $d86$поширення; плекання$d86$, $d86$кущіння (ботаніка)$d86$),
    (125861, 38429, $d86$de$d86$, $d86$Mondviertel$d86$, $d86$Dreibandstoß (Billard)$d86$),
    (142633, 38555, $d86$en$d86$, $d86$sesame (Sesamum)$d86$, $d86$treasure trove; Sesame (fairytale)$d86$),
    (197331, 38847, $d86$de$d86$, $d86$schaukeln; wiegen$d86$, $d86$im Sitzen einnicken; dösen$d86$),
    (196436, 38847, $d86$uk$d86$, $d86$гойдати; колисати$d86$, $d86$дрімати сидячи$d86$),
    (196448, 39211, $d86$uk$d86$, $d86$трупик$d86$, $d86$суха, відмерла гілка$d86$),
    (196486, 40323, $d86$uk$d86$, $d86$вітряк; вентилятор$d86$, $d86$вітрова дошка (на даху)$d86$),
    (152502, 42931, $d86$uk$d86$, $d86$мінор (муз.)$d86$, $d86$мінор (мат.)$d86$);

create temp table v86_here as
select count(*) as listed_here from v86_regen w join public.translation t on t.id = w.id;

create temp table v86_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v86_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v86_here) = 0 then
        raise notice 'v86: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v86_here) <> 13 then
        raise exception 'v86: only % of the 13 rows are here — the corpus is not the one 09g measured',
            (select listed_here from v86_here);
    end if;
    select count(*) into c from v86_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v86: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v86_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v86: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v86_class();
    if g <> 202 or p <> 208 then raise exception 'v86: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v86_state) <> 184532 or (select texts from v86_state) <> 121229
       or (select senses from v86_state) <> 44049 or (select meanings from v86_state) <> 46275 then
        raise exception 'v86: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v86_state), (select texts from v86_state),
            (select senses from v86_state), (select meanings from v86_state);
    end if;
    raise notice 'v86: 13 copied gloss rows verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v86_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v86_here) = 0 then
        raise notice 'v86: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v86_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v86: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v86_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v86: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v86_state) then raise exception 'v86: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v86_state) then raise exception 'v86: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v86_state) then raise exception 'v86: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v86_state) then raise exception 'v86: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v86_class();
    if g <> 202 or p <> 208 then
        raise exception 'v86: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v86: applied and verified: 13 copied gloss rows re-glossed from their senses'' own definitions (87 keep-both and 2 held data-question units recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
