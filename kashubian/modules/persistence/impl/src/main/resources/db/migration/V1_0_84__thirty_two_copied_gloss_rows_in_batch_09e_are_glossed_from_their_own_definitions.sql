-- Batch 09e — copied-gloss units 301–400 of the owner-commissioned analysis's pre-adjudication
-- (batch_09b_full_dataset_adjudication_analysis.md), continues D63 under the owner's “go” (D57). EVERY
-- re-gloss was verified against the sense's own definition before applying (14 units confirmed; ONE
-- correction: areszt 28910 „seizure/attachment of a debtor's assets“ — the analysis kept the uk row
-- „арешт; ув’язнення“, but ув’язнення is imprisonment and belongs to the detention senses, so that row
-- is re-glossed too). Decisions sheet: dictionary/db/audit/true-bleed-batch-09e-decisions.csv —
-- 85 keep-both rulings (reasons in the sheet), 14 units re-glossed (32 rows updated in place, by id —
-- the akceleratór pair gets the car pedal and the graphics card, neither a particle accelerator; the
-- aplikacjô cluster separates legal apprenticeship / appliqué / software app; the areszt cluster keeps
-- Arrest/Haft on the two detention senses and states Beschlagnahme/Pfändung on the asset seizure;
-- the wek jar keeps its name while the preserves inside get their own gloss), 1 unit HELD: tcza
-- 21611/37388 — the greeting glosses (hallo/tschüss, hi/bye, привіт) bled from Polish „cześć!“ and fit
-- neither definition — an owner data question, rows NOT touched.
--
-- Row-level only: nothing structural changes and no definition text moves, so the same-definition class
-- must not move. Measured against this schema state (1.0.83) before writing and asserted below: exactly
-- the 32 named rows with their measured texts, each the only row of its language on its sense; the
-- corpus is 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the class is
-- 202 groups / 208 pairs.

create temp table v84_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v84_regen (id, sense_id, language, old_text, new_text) values
    (196585, 44763, $d84$uk$d84$, $d84$глухий$d84$, $d84$порожній; пустий (про колос)$d84$),
    (197387, 40624, $d84$de$d84$, $d84$Pilz$d84$, $d84$alter Mann (übertragen)$d84$),
    (196492, 40624, $d84$uk$d84$, $d84$гриб$d84$, $d84$старий чоловік; дід (перен.)$d84$),
    (181157, 18039, $d84$de$d84$, $d84$Schriftstellerin$d84$, $d84$Schreiberin; Kanzlistin (veraltet)$d84$),
    (159687, 18039, $d84$uk$d84$, $d84$письменниця$d84$, $d84$писарка; канцеляристка (заст.)$d84$),
    (186683, 18286, $d84$de$d84$, $d84$Schießsport$d84$, $d84$Schießen; Schießwesen$d84$),
    (82410, 27530, $d84$de$d84$, $d84$Beschleuniger; Teilchenbeschleuniger$d84$, $d84$Gaspedal$d84$),
    (49169, 27530, $d84$en$d84$, $d84$accelerator; particle accelerator$d84$, $d84$accelerator (pedal)$d84$),
    (64308, 27530, $d84$uk$d84$, $d84$прискорювач; акселератор$d84$, $d84$педаль газу; акселератор$d84$),
    (82409, 27531, $d84$de$d84$, $d84$Beschleuniger; Teilchenbeschleuniger$d84$, $d84$Grafikbeschleuniger$d84$),
    (49168, 27531, $d84$en$d84$, $d84$accelerator; particle accelerator$d84$, $d84$graphics accelerator$d84$),
    (64311, 27531, $d84$uk$d84$, $d84$прискорювач; акселератор$d84$, $d84$графічний прискорювач$d84$),
    (122534, 20883, $d84$de$d84$, $d84$assoziieren; verknüpfen; kennen/einordnen (umgangssprachlich)$d84$, $d84$verbinden; verknüpfen; vereinigen$d84$),
    (104815, 20883, $d84$en$d84$, $d84$to associate; to recognize/place (someone); to pair/mate$d84$, $d84$to join; to connect; to unite$d84$),
    (113676, 20883, $d84$uk$d84$, $d84$асоціювати; пригадувати; поєднувати$d84$, $d84$з'єднувати; поєднувати$d84$),
    (82666, 27753, $d84$de$d84$, $d84$Seminarist; Zögling$d84$, $d84$Alumnus; Absolvent$d84$),
    (49423, 27753, $d84$en$d84$, $d84$seminarian; boarding student$d84$, $d84$alumnus; graduate$d84$),
    (64567, 27753, $d84$uk$d84$, $d84$алумн; семінарист$d84$, $d84$випускник; алумн$d84$),
    (49490, 26789, $d84$en$d84$, $d84$pulpit$d84$, $d84$hunting stand; high seat$d84$),
    (64632, 26789, $d84$uk$d84$, $d84$амвон; кафедра$d84$, $d84$мисливська вишка$d84$),
    (83043, 28707, $d84$de$d84$, $d84$Referendariat; Ausbildung$d84$, $d84$Applikation (Textil)$d84$),
    (49802, 28707, $d84$en$d84$, $d84$articles; legal apprenticeship$d84$, $d84$appliqué$d84$),
    (64945, 28707, $d84$uk$d84$, $d84$юридичне стажування; аплікація$d84$, $d84$аплікація$d84$),
    (83047, 28709, $d84$de$d84$, $d84$Referendariat; Ausbildung$d84$, $d84$Anwendung; App$d84$),
    (49801, 28709, $d84$en$d84$, $d84$articles; legal apprenticeship$d84$, $d84$application; app$d84$),
    (64944, 28709, $d84$uk$d84$, $d84$юридичне стажування; аплікація$d84$, $d84$програма; застосунок$d84$),
    (83193, 28910, $d84$de$d84$, $d84$Arrest; Haft$d84$, $d84$Beschlagnahme; Pfändung$d84$),
    (49953, 28910, $d84$en$d84$, $d84$arrest; detention; jail$d84$, $d84$seizure; attachment (of assets)$d84$),
    (65093, 28910, $d84$uk$d84$, $d84$арешт; ув’язнення$d84$, $d84$арешт (майна); стягнення$d84$),
    (66031, 22098, $d84$uk$d84$, $d84$вкритий пухирями$d84$, $d84$пухироподібний$d84$),
    (189087, 37582, $d84$de$d84$, $d84$Einmachglas; Weckglas$d84$, $d84$Eingemachtes (im Weckglas)$d84$),
    (167620, 37582, $d84$uk$d84$, $d84$банка для консервації$d84$, $d84$консерви (у банці)$d84$);

create temp table v84_here as
select count(*) as listed_here from v84_regen w join public.translation t on t.id = w.id;

create temp table v84_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v84_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v84_here) = 0 then
        raise notice 'v84: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v84_here) <> 32 then
        raise exception 'v84: only % of the 32 rows are here — the corpus is not the one 09e measured',
            (select listed_here from v84_here);
    end if;
    select count(*) into c from v84_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v84: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v84_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v84: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v84_class();
    if g <> 202 or p <> 208 then raise exception 'v84: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v84_state) <> 184532 or (select texts from v84_state) <> 121229
       or (select senses from v84_state) <> 44049 or (select meanings from v84_state) <> 46275 then
        raise exception 'v84: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v84_state), (select texts from v84_state),
            (select senses from v84_state), (select meanings from v84_state);
    end if;
    raise notice 'v84: 32 copied gloss rows verified by id; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v84_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v84_here) = 0 then
        raise notice 'v84: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v84_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v84: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v84_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v84: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v84_state) then raise exception 'v84: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v84_state) then raise exception 'v84: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v84_state) then raise exception 'v84: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v84_state) then raise exception 'v84: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v84_class();
    if g <> 202 or p <> 208 then
        raise exception 'v84: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v84: applied and verified: 32 copied gloss rows re-glossed from their senses'' own definitions (85 keep-both and 1 held data-question unit recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
