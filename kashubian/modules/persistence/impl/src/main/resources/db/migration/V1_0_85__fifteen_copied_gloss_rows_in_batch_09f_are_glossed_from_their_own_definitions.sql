-- Batch 09f — copied-gloss units 401–500 of the owner-commissioned analysis's pre-adjudication
-- (batch_09b_full_dataset_adjudication_analysis.md), continues D64 under the owner's “go” (D57). EVERY
-- re-gloss was verified against the sense's own definition before applying (8 units confirmed — none needed
-- correction in this range). Decisions sheet: dictionary/db/audit/true-bleed-batch-09f-decisions.csv —
-- 92 keep-both rulings (reasons in the sheet), 8 units re-glossed (15 rows updated in place, by id): the
-- card-trick and cutlet senses of bitka get the Ukrainian взятка/биток (бійка “a fight” bled from the
-- homograph), parówka „steam bath“ separates from the sausage, depresjô „area below sea level“ from the
-- psychiatric sense, the dupa genitalia sense from buttocks and the pejorative person sense (same ruling as
-- sãda 13323, D63), gwiôzdkòwi „star-shaped“ from the Christmas sense, the Kashubian demon trón from the
-- throne, and the temporal het „very long ago“ from the spatial one. No held units in this range.
--
-- Row-level only: nothing structural changes and no definition text moves, so the same-definition class
-- must not move. Measured against this schema state (1.0.84) before writing and asserted below: exactly the
-- 15 named rows with their measured texts, each the only row of its language on its sense; the corpus is
-- 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the class is 202 groups / 208 pairs.

create temp table v85_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v85_regen (id, sense_id, language, old_text, new_text) values
    (66891, 23068, $d85$uk$d85$, $d85$битка; бійка$d85$, $d85$взятка (у картярстві)$d85$),
    (66892, 30816, $d85$uk$d85$, $d85$битка; бійка$d85$, $d85$биток (м’ясна страва)$d85$),
    (180252, 24397, $d85$de$d85$, $d85$Würstchen; Wiener Würstchen$d85$, $d85$Dampfbad; Dampfbehandlung$d85$),
    (158776, 24397, $d85$uk$d85$, $d85$сосиска$d85$, $d85$парова лазня; парова процедура$d85$),
    (94824, 26212, $d85$de$d85$, $d85$Niedergeschlagenheit; Depression$d85$, $d85$Senke; Depression (Geografie)$d85$),
    (58573, 26212, $d85$en$d85$, $d85$dejection; depression; despondency$d85$, $d85$depression (geography)$d85$),
    (76632, 26212, $d85$uk$d85$, $d85$депресія; пригніченість$d85$, $d85$депресія; западина (геогр.)$d85$),
    (96570, 26945, $d85$de$d85$, $d85$Arsch; Hintern; Idiot (vulgär)$d85$, $d85$weibliche Geschlechtsorgane (vulgär)$d85$),
    (60295, 26945, $d85$en$d85$, $d85$arse; ass; buttocks; idiot (vulgar)$d85$, $d85$female genitalia (vulgar)$d85$),
    (78382, 26945, $d85$uk$d85$, $d85$дупа; срака (вульг.)$d85$, $d85$жіночі статеві органи (вульг.)$d85$),
    (118581, 31766, $d85$de$d85$, $d85$Weihnachts-$d85$, $d85$Stern-; Sternchen-$d85$),
    (109714, 31766, $d85$uk$d85$, $d85$різдвяний$d85$, $d85$зірковий; зірочковий$d85$),
    (187950, 31899, $d85$de$d85$, $d85$Thron$d85$, $d85$böser Geist; Zerstörer (kaschubische Dämonologie)$d85$),
    (118911, 32031, $d85$de$d85$, $d85$weit weg; dort hinten$d85$, $d85$vor langer Zeit; längst$d85$),
    (110055, 32031, $d85$uk$d85$, $d85$ген; ген-ген (далеко)$d85$, $d85$дуже давно$d85$);

create temp table v85_here as
select count(*) as listed_here from v85_regen w join public.translation t on t.id = w.id;

create temp table v85_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v85_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v85_here) = 0 then
        raise notice 'v85: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v85_here) <> 15 then
        raise exception 'v85: only % of the 15 rows are here — the corpus is not the one 09f measured',
            (select listed_here from v85_here);
    end if;
    select count(*) into c from v85_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v85: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v85_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v85: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v85_class();
    if g <> 202 or p <> 208 then raise exception 'v85: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v85_state) <> 184532 or (select texts from v85_state) <> 121229
       or (select senses from v85_state) <> 44049 or (select meanings from v85_state) <> 46275 then
        raise exception 'v85: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v85_state), (select texts from v85_state),
            (select senses from v85_state), (select meanings from v85_state);
    end if;
    raise notice 'v85: 15 copied gloss rows verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v85_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v85_here) = 0 then
        raise notice 'v85: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v85_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v85: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v85_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v85: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v85_state) then raise exception 'v85: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v85_state) then raise exception 'v85: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v85_state) then raise exception 'v85: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v85_state) then raise exception 'v85: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v85_class();
    if g <> 202 or p <> 208 then
        raise exception 'v85: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v85: applied and verified: 15 copied gloss rows re-glossed from their senses'' own definitions (92 keep-both rulings recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
