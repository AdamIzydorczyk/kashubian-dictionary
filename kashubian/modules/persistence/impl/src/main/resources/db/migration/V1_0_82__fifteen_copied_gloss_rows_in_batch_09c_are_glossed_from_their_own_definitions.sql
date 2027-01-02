-- Batch 09c — the copied-gloss queue, units 101–200 of the owner-commissioned analysis's pre-adjudication
-- (batch_09b_full_dataset_adjudication_analysis.md), continues D61 under the owner's “go” (D57). EVERY
-- re-gloss below was verified against the sense's own definition before applying (all 9 units confirmed —
-- none needed correction in this range). Decisions sheet:
-- dictionary/db/audit/true-bleed-batch-09c-decisions.csv — 87 keep-both rulings (reasons in the sheet),
-- 9 units re-glossed (15 rows updated in place, by id), 4 units HELD: the `nen` pronoun 6756–6759 — its
-- de row states a feminine-only gloss („jene (Femininum von ów)“) while the senses are general/masculine
-- (6759 is explicitly „dawniej: on“) — an owner data question, rows NOT touched here.
--
-- Row-level only, exactly as V1_0_80/V1_0_81: nothing structural changes and no definition text moves, so
-- the same-definition class must not move. Measured against this schema state (1.0.81) before writing and
-- asserted below: exactly the 15 named rows stand with their measured texts, each the only row of its
-- language on its sense; the corpus is 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings;
-- the class is 202 groups / 208 pairs. After the replacement only the 15 texts change.

create temp table v82_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v82_regen (id, sense_id, language, old_text, new_text) values
    (176213, 45613, $d82$de$d82$, $d82$viel schneiden / aufschneiden$d82$, $d82$einschneiden; einen Schnitt machen$d82$),
    (154741, 45613, $d82$uk$d82$, $d82$нарізати$d82$, $d82$надрізати$d82$),
    (155027, 6252, $d82$uk$d82$, $d82$напастися$d82$, $d82$відгодуватися; розжиріти$d82$),
    (155390, 46147, $d82$uk$d82$, $d82$нарізати$d82$, $d82$зарізати (багато тварин, людей)$d82$),
    (197402, 41070, $d82$de$d82$, $d82$auskotzen; erbrechen (derb)$d82$, $d82$jemandem die Wahrheit ins Gesicht sagen$d82$),
    (196504, 41070, $d82$uk$d82$, $d82$виблювати (груб.)$d82$, $d82$різанути комусь правду$d82$),
    (196113, 7997, $d82$uk$d82$, $d82$облізти$d82$, $d82$обліпити; обсісти (про комах)$d82$),
    (157639, 9588, $d82$uk$d82$, $d82$зомліти; знепритомніти$d82$, $d82$ослабнути; знесилитися$d82$),
    (198193, 9606, $d82$en$d82$, $d82$to get a tan; to sunbathe (perfective)$d82$, $d82$to get singed; to be scorched (by fire)$d82$),
    (157667, 9606, $d82$uk$d82$, $d82$засмагнути$d82$, $d82$обпалитися; обсмалитися (вогнем)$d82$),
    (94301, 9617, $d82$de$d82$, $d82$wachen; Wache halten$d82$, $d82$beachten; einhalten$d82$),
    (58059, 9617, $d82$en$d82$, $d82$to keep vigil; to watch over$d82$, $d82$to observe; to pay special attention to$d82$),
    (197036, 10494, $d82$de$d82$, $d82$Regenbogen$d82$, $d82$Platzregen; Regenschauer$d82$),
    (195253, 10494, $d82$en$d82$, $d82$rainbow$d82$, $d82$passing downpour$d82$),
    (196142, 10494, $d82$uk$d82$, $d82$веселка; райдуга$d82$, $d82$злива; проливний дощ$d82$);

create temp table v82_here as
select count(*) as listed_here from v82_regen w join public.translation t on t.id = w.id;

create temp table v82_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v82_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v82_here) = 0 then
        raise notice 'v82: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v82_here) <> 15 then
        raise exception 'v82: only % of the 15 rows are here — the corpus is not the one 09c measured',
            (select listed_here from v82_here);
    end if;
    select count(*) into c from v82_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v82: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v82_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v82: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v82_class();
    if g <> 202 or p <> 208 then raise exception 'v82: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v82_state) <> 184532 or (select texts from v82_state) <> 121229
       or (select senses from v82_state) <> 44049 or (select meanings from v82_state) <> 46275 then
        raise exception 'v82: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v82_state), (select texts from v82_state),
            (select senses from v82_state), (select meanings from v82_state);
    end if;
    raise notice 'v82: 15 copied gloss rows verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v82_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v82_here) = 0 then
        raise notice 'v82: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v82_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v82: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v82_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v82: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v82_state) then raise exception 'v82: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v82_state) then raise exception 'v82: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v82_state) then raise exception 'v82: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v82_state) then raise exception 'v82: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v82_class();
    if g <> 202 or p <> 208 then
        raise exception 'v82: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v82: applied and verified: 15 copied gloss rows re-glossed from their senses'' own definitions (87 keep-both and 4 held data-question units recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
