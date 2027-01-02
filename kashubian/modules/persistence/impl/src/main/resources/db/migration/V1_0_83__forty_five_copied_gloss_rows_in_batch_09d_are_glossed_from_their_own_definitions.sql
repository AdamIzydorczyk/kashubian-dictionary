-- Batch 09d — copied-gloss units 201–300 of the owner-commissioned analysis's pre-adjudication
-- (batch_09b_full_dataset_adjudication_analysis.md), continues D62 under the owner's “go” (D57). EVERY
-- re-gloss was verified against the sense's own definition before applying (26 units confirmed, none needed
-- correction in this range). Decisions sheet: dictionary/db/audit/true-bleed-batch-09d-decisions.csv —
-- 73 keep-both rulings (reasons in the sheet), 26 units re-glossed (45 rows updated in place, by id —
-- including the whole bòsy cluster: the barefoot sense 13548 keeps barfuß/barefoot/босий while the demonym
-- 31377 and the transferred senses 37298–37301 get their own glosses), 1 unit HELD: pòsobicą 12351 — its
-- definition is a stub („W określonym przypadku“) that does not match the gloss „der Reihe nach“ (which
-- stays on the ordered-sequence sense 35082) — an owner data question, rows NOT touched.
--
-- Row-level only: nothing structural changes and no definition text moves, so the same-definition class must
-- not move. Measured against this schema state (1.0.82) before writing and asserted below: exactly the 45
-- named rows with their measured texts, each the only row of its language on its sense; the corpus is
-- 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the class is 202 groups / 208 pairs.

create temp table v83_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v83_regen (id, sense_id, language, old_text, new_text) values
    (188194, 44009, $d83$de$d83$, $d83$tausendster$d83$, $d83$tausendfach; sehr zahlreich$d83$),
    (166724, 44009, $d83$uk$d83$, $d83$тисячний$d83$, $d83$численний; багатотисячний$d83$),
    (180063, 10829, $d83$de$d83$, $d83$plappern; quasseln; schwatzen$d83$, $d83$ausplaudern$d83$),
    (158600, 10829, $d83$uk$d83$, $d83$базікати; торочити$d83$, $d83$вибовкувати (таємницю)$d83$),
    (124620, 27012, $d83$de$d83$, $d83$sich drehen; herumzappeln; herumlungern$d83$, $d83$sich sträuben; sich winden; ringen$d83$),
    (106893, 27012, $d83$en$d83$, $d83$to spin; to revolve; to fidget; to hang around$d83$, $d83$to struggle; to wrestle$d83$),
    (115754, 27012, $d83$uk$d83$, $d83$крутитися; обертатися; вештатися$d83$, $d83$вириватися; боротися$d83$),
    (196155, 12509, $d83$uk$d83$, $d83$середина; засіб$d83$, $d83$шматок кольорової (шовкової) тканини під корсетом$d83$),
    (84163, 36867, $d83$de$d83$, $d83$blöken; heulen$d83$, $d83$falsch singen; leiern$d83$),
    (50915, 36867, $d83$en$d83$, $d83$to bleat; to snivel$d83$, $d83$to sing out of tune; to drawl$d83$),
    (66066, 36867, $d83$uk$d83$, $d83$бекати; рюмсати$d83$, $d83$фальшиво співати; тягнути спів$d83$),
    (132514, 44891, $d83$en$d83$, $d83$piety; devoutness$d83$, $d83$reverence; respect$d83$),
    (153848, 44891, $d83$uk$d83$, $d83$побожність$d83$, $d83$шанобливість; повага$d83$),
    (96573, 13323, $d83$de$d83$, $d83$Arsch; Hintern; Idiot (vulgär)$d83$, $d83$weibliche Geschlechtsorgane (vulgär)$d83$),
    (60293, 13323, $d83$en$d83$, $d83$arse; ass; buttocks; idiot (vulgar)$d83$, $d83$female genitalia (vulgar)$d83$),
    (78381, 13323, $d83$uk$d83$, $d83$дупа; срака (вульг.)$d83$, $d83$жіночі статеві органи (вульг.)$d83$),
    (197398, 41059, $d83$de$d83$, $d83$schlürfen$d83$, $d83$hörbar Luft einziehen$d83$),
    (196502, 41059, $d83$uk$d83$, $d83$сьорбати$d83$, $d83$голосно втягувати повітря ротом$d83$),
    (197399, 41060, $d83$de$d83$, $d83$schlürfen$d83$, $d83$sich ängstigen; bangen$d83$),
    (196505, 41060, $d83$uk$d83$, $d83$сьорбати$d83$, $d83$непокоїтися; тремтіти за чиюсь долю$d83$),
    (164542, 29882, $d83$uk$d83$, $d83$сморід$d83$, $d83$шмаркач; шкет (зневажл.)$d83$),
    (85456, 31377, $d83$de$d83$, $d83$barfuß$d83$, $d83$aus Zentralpolen stammend$d83$),
    (55182, 31377, $d83$en$d83$, $d83$barefoot$d83$, $d83$from central Poland$d83$),
    (67355, 31377, $d83$uk$d83$, $d83$босий$d83$, $d83$з центральної Польщі$d83$),
    (197303, 37298, $d83$de$d83$, $d83$barfuß$d83$, $d83$unbeschlagen$d83$),
    (195510, 37298, $d83$en$d83$, $d83$barefoot$d83$, $d83$unshod$d83$),
    (196411, 37298, $d83$uk$d83$, $d83$босий$d83$, $d83$непідкований; неокований$d83$),
    (197307, 37299, $d83$de$d83$, $d83$barfuß$d83$, $d83$dümmlich; unvernünftig$d83$),
    (195509, 37299, $d83$en$d83$, $d83$barefoot$d83$, $d83$foolish; dim-witted$d83$),
    (196409, 37299, $d83$uk$d83$, $d83$босий$d83$, $d83$придуркуватий; нерозумний$d83$),
    (197306, 37300, $d83$de$d83$, $d83$barfuß$d83$, $d83$kahl; glatzköpfig$d83$),
    (195513, 37300, $d83$en$d83$, $d83$barefoot$d83$, $d83$bald$d83$),
    (196408, 37300, $d83$uk$d83$, $d83$босий$d83$, $d83$лисий$d83$),
    (197304, 37301, $d83$de$d83$, $d83$barfuß$d83$, $d83$unbewachsen; kahl$d83$),
    (195514, 37301, $d83$en$d83$, $d83$barefoot$d83$, $d83$barren; bare$d83$),
    (196410, 37301, $d83$uk$d83$, $d83$босий$d83$, $d83$непорослий; голий$d83$),
    (122655, 13597, $d83$de$d83$, $d83$nacheinander hineingelangen$d83$, $d83$nacheinander zuteilwerden$d83$),
    (122656, 13599, $d83$de$d83$, $d83$nacheinander hineingelangen$d83$, $d83$nacheinander aufgenommen werden$d83$),
    (94260, 14798, $d83$de$d83$, $d83$gehaubt; mit Schopf$d83$, $d83$gehäuft (voll)$d83$),
    (58021, 14798, $d83$en$d83$, $d83$crested; tufted$d83$, $d83$heaping; heaped$d83$),
    (76067, 14798, $d83$uk$d83$, $d83$чубатий$d83$, $d83$повний з верхом$d83$),
    (194555, 46857, $d83$de$d83$, $d83$jammern; klagen; nörgeln$d83$, $d83$schluchzen$d83$),
    (192830, 46857, $d83$en$d83$, $d83$to grumble; to complain; to moan (utyskiwać na)$d83$, $d83$to sob$d83$),
    (193673, 46857, $d83$uk$d83$, $d83$нарікати; ремствувати$d83$, $d83$схлипувати; ридати$d83$),
    (75756, 29584, $d83$uk$d83$, $d83$час$d83$, $d83$погода$d83$);

create temp table v83_here as
select count(*) as listed_here from v83_regen w join public.translation t on t.id = w.id;

create temp table v83_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v83_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v83_here) = 0 then
        raise notice 'v83: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v83_here) <> 45 then
        raise exception 'v83: only % of the 45 rows are here — the corpus is not the one 09d measured',
            (select listed_here from v83_here);
    end if;
    select count(*) into c from v83_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v83: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v83_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v83: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v83_class();
    if g <> 202 or p <> 208 then raise exception 'v83: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v83_state) <> 184532 or (select texts from v83_state) <> 121229
       or (select senses from v83_state) <> 44049 or (select meanings from v83_state) <> 46275 then
        raise exception 'v83: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v83_state), (select texts from v83_state),
            (select senses from v83_state), (select meanings from v83_state);
    end if;
    raise notice 'v83: 45 copied gloss rows verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v83_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v83_here) = 0 then
        raise notice 'v83: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v83_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v83: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v83_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v83: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v83_state) then raise exception 'v83: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v83_state) then raise exception 'v83: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v83_state) then raise exception 'v83: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v83_state) then raise exception 'v83: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v83_class();
    if g <> 202 or p <> 208 then
        raise exception 'v83: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v83: applied and verified: 45 copied gloss rows re-glossed from their senses'' own definitions (73 keep-both and 1 held data-question unit recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
