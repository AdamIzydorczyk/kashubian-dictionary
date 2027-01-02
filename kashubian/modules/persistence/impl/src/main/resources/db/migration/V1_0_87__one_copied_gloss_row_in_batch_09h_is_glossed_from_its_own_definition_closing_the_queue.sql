-- Batch 09h — the FINAL copied-gloss units (601–643) of the owner-commissioned analysis's
-- pre-adjudication (batch_09b_full_dataset_adjudication_analysis.md); closes the queue opened by D47 and
-- worked through D60–D66 under the owner's “go” (D57). The one actionable re-gloss was verified against the
-- definition (confirmed, no correction): nasztopac sã 45843 „przybyć w bardzo dużej liczbie, tak że jest
-- ciasno“ gets its own gloss, while eating one’s full 45845 keeps sich vollstopfen. Units 619 (czesc) and
-- 643 (lësowac*) carry the SAME sense pairs as the already-HELD tcza 21611/37388 (D64) and lësëc
-- 42350/42351 (D66) owner data questions — rows untouched. Decisions sheet:
-- dictionary/db/audit/true-bleed-batch-09h-decisions.csv — 40 keep-both rulings (reasons in the sheet).
--
-- Row-level only: nothing structural changes and no definition text moves, so the same-definition class
-- must not move. Measured against this schema state (1.0.86) before writing and asserted below: the named
-- row with its measured text, the only row of its language on its sense; the corpus is 184 532 answers /
-- 121 229 texts / 44 049 senses / 46 275 meanings; the class is 202 groups / 208 pairs.

create temp table v87_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v87_regen (id, sense_id, language, old_text, new_text) values
    (176515, 45843, $d87$de$d87$, $d87$sich vollstopfen$d87$, $d87$sich dicht drängen; sich vollpacken (Menge)$d87$);

create temp table v87_here as
select count(*) as listed_here from v87_regen w join public.translation t on t.id = w.id;

create temp table v87_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v87_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v87_here) = 0 then
        raise notice 'v87: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v87_here) <> 1 then
        raise exception 'v87: only % of the 1 row is here — the corpus is not the one 09h measured',
            (select listed_here from v87_here);
    end if;
    select count(*) into c from v87_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v87: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v87_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v87: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v87_class();
    if g <> 202 or p <> 208 then raise exception 'v87: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v87_state) <> 184532 or (select texts from v87_state) <> 121229
       or (select senses from v87_state) <> 44049 or (select meanings from v87_state) <> 46275 then
        raise exception 'v87: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v87_state), (select texts from v87_state),
            (select senses from v87_state), (select meanings from v87_state);
    end if;
    raise notice 'v87: 1 copied gloss row verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v87_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v87_here) = 0 then
        raise notice 'v87: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v87_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v87: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v87_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v87: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v87_state) then raise exception 'v87: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v87_state) then raise exception 'v87: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v87_state) then raise exception 'v87: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v87_state) then raise exception 'v87: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v87_class();
    if g <> 202 or p <> 208 then
        raise exception 'v87: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v87: applied and verified: 1 copied gloss row re-glossed from its own definition (40 keep-both and 2 already-held data-question units recorded in the sheet — the copied-gloss queue is closed), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
