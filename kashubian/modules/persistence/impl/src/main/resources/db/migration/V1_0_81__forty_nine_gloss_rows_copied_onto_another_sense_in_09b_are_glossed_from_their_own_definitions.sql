-- Batch 09b — the copied-gloss (true-bleed clean-shape) queue, first 100 units (continues D60 under the
-- owner's “go”, D57; the units were pre-adjudicated by the owner's external analysis
-- (batch_09b_full_dataset_adjudication_analysis.md) and EVERY re-gloss below was verified against the sense's
-- own definition before applying — two corrections to the analysis are marked in the decisions sheet
-- (sense 11113 is wood decaying to crumb, so its gloss states decay, not brittleness; and the bird sense
-- 1196 also gets its Polish row corrected, since with de/uk stating the stork the sound word „klekot“ cannot
-- stay). Decision sheet: dictionary/db/audit/true-bleed-batch-09b-decisions.csv — 54 keep-both rulings (the
-- gloss really serves both readings), 45 units re-glossed (49 rows updated in place, by id), 1 unit HELD:
-- mùlarstwò 4678/43790 — the definition of 4678 is corrupted (a dekarstwo passage pasted into a masonry
-- definition), an owner data question; its rows are NOT touched here.
--
-- Row-level only, exactly as V1_0_80: no sense, text, example or claim row is added or removed; no definition
-- text moves, so the same-definition class must not move.
--
-- Measured against this schema state (1.0.80) before writing and asserted by the guards below: exactly the 49
-- named rows stand with their measured texts, each the only row of its language on its sense; the corpus is
-- 184 532 answers / 121 229 texts / 44 049 senses / 46 275 meanings; the class is 202 groups / 208 pairs.
-- After the replacement everything is unchanged except the 49 texts (no row count moves; measured on the
-- proof before this file was written).

create temp table v81_regen (id bigint primary key, sense_id bigint not null, language char(2) not null,
                             old_text text not null, new_text text not null);
insert into v81_regen (id, sense_id, language, old_text, new_text) values
    (122137, 1196, $d81$de$d81$, $d81$Klappern (Storch); Geklapper; Rattern$d81$, $d81$Storch (umgangssprachlich)$d81$),
    (113273, 1196, $d81$uk$d81$, $d81$клекіт (лелеки); торохтіння$d81$, $d81$лелека (розм.)$d81$),
    (15180, 1196, $d81$pl$d81$, $d81$klekot$d81$, $d81$bocian (potocznie)$d81$),
    (122428, 35483, $d81$de$d81$, $d81$Spankorb; Beerenkorb$d81$, $d81$Deckelkorb (aus Span oder Weide)$d81$),
    (122427, 35484, $d81$de$d81$, $d81$Spankorb; Beerenkorb$d81$, $d81$Deckelkorb (aus Span lub Weide)$d81$),
    (115465, 36916, $d81$uk$d81$, $d81$краяти; різати$d81$, $d81$оперувати (хірургічно)$d81$),
    (124887, 1910, $d81$de$d81$, $d81$spröde; brüchig; Mürbe- (Teig)$d81$, $d81$spröde; brüchig$d81$),
    (107161, 1910, $d81$en$d81$, $d81$brittle; fragile; crisp/shortcrust (ciasto kruche)$d81$, $d81$brittle; fragile$d81$),
    (116027, 1910, $d81$uk$d81$, $d81$крихкий; ламкий; пісочний (про тісто)$d81$, $d81$крихкий; ламкий$d81$),
    (124888, 11113, $d81$de$d81$, $d81$spröde; brüchig; Mürbe- (Teig)$d81$, $d81$morsch; brüchig$d81$),
    (107167, 11113, $d81$en$d81$, $d81$brittle; fragile; crisp/shortcrust (ciasto kruche)$d81$, $d81$decaying; crumbling$d81$),
    (116028, 11113, $d81$uk$d81$, $d81$крихкий; ламкий; пісочний (про тісто)$d81$, $d81$трухлявий; крихкий від гниття$d81$),
    (198035, 24854, $d81$en$d81$, $d81$brittle; fragile; crisp/shortcrust (ciasto kruche)$d81$, $d81$crisp; tender (easy to chew)$d81$),
    (124879, 24881, $d81$de$d81$, $d81$Sprödigkeit; Brüchigkeit; Mürbheit$d81$, $d81$Zerbrechlichkeit; Empfindlichkeit$d81$),
    (107159, 24881, $d81$en$d81$, $d81$fragility; brittleness; crumbliness$d81$, $d81$fragility; delicacy; sensitivity$d81$),
    (116013, 24881, $d81$uk$d81$, $d81$крихкість; ламкість$d81$, $d81$крихкість; вразливість; делікатність$d81$),
    (57805, 11586, $d81$en$d81$, $d81$sweet cherry; wild cherry (tree)$d81$, $d81$sweet cherry; wild cherry (fruit)$d81$),
    (125525, 2206, $d81$de$d81$, $d81$rollen; kugeln (regional)$d81$, $d81$entwischende gefangene Fische stehlen$d81$),
    (107805, 2206, $d81$en$d81$, $d81$to roll (Greater Poland / Silesian / Kashubian regionalism)$d81$, $d81$to steal escaping caught fish$d81$),
    (116664, 2206, $d81$uk$d81$, $d81$котити (діал.)$d81$, $d81$красти спійману рибу, що вислизає$d81$),
    (94737, 2506, $d81$de$d81$, $d81$sanft; zart; feinfühlig$d81$, $d81$leicht; geschmeidig; flink$d81$),
    (198034, 2506, $d81$en$d81$, $d81$gentle; delicate; tactful$d81$, $d81$light; nimble; agile$d81$),
    (76549, 2506, $d81$uk$d81$, $d81$делікатний; ніжний$d81$, $d81$легкий; вправний$d81$),
    (196452, 39252, $d81$uk$d81$, $d81$лівий$d81$, $d81$низький; басовий (про голос)$d81$),
    (126768, 44232, $d81$de$d81$, $d81$dürftig; erbärmlich; schäbig; schlecht$d81$, $d81$einen bösen Blick werfend$d81$),
    (117902, 44232, $d81$uk$d81$, $d81$поганий; убогий; мізерний$d81$, $d81$зурочливий (про очі)$d81$),
    (126747, 28239, $d81$de$d81$, $d81$Teufel; Unheil; Pech$d81$, $d81$ungerade Zahl$d81$),
    (109019, 28239, $d81$en$d81$, $d81$evil spirit; devil; misfortune (licho nie śpi)$d81$, $d81$odd number$d81$),
    (117881, 28239, $d81$uk$d81$, $d81$лихо; чорт$d81$, $d81$непарне число$d81$),
    (170635, 2711, $d81$de$d81$, $d81$lockern; lösen; abschalten$d81$, $d81$in den Leerlauf schalten$d81$),
    (198044, 2711, $d81$en$d81$, $d81$to loosen; to slacken; to chill out (colloquial)$d81$, $d81$to shift into neutral$d81$),
    (197427, 42508, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$flache Leitersprosse$d81$),
    (197428, 42509, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$flache Speiche (eines Schubkarrenrades)$d81$),
    (197430, 42510, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$senkrechtes Brettchen im Joch$d81$),
    (197426, 42511, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$schwertförmiges Werkzeug zum Reinigen von Flachs$d81$),
    (197432, 42512, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$Querlatte im Zaun$d81$),
    (197429, 42513, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$Brettchen am Windbrett des Strohdachs$d81$),
    (173400, 3768, $d81$de$d81$, $d81$Schwert (Waffe; Segelboot)$d81$, $d81$oberer Querbalken einer Egge$d81$),
    (174977, 4687, $d81$de$d81$, $d81$Maurer$d81$, $d81$Freimaurer$d81$),
    (153508, 4687, $d81$uk$d81$, $d81$муляр$d81$, $d81$масон$d81$),
    (174985, 4688, $d81$de$d81$, $d81$Maurer$d81$, $d81$Maultiertreiber$d81$),
    (153516, 4688, $d81$uk$d81$, $d81$муляр$d81$, $d81$погонич мулів$d81$),
    (174987, 4689, $d81$de$d81$, $d81$Maurer$d81$, $d81$Kohlenschlamm-Arbeiter$d81$),
    (153515, 4689, $d81$uk$d81$, $d81$муляр$d81$, $d81$робітник з видобутку вугільного мулу$d81$),
    (199811, 46843, $d81$de$d81$, $d81$vollstopfen; einpressen$d81$, $d81$einprägen; einstempeln (Daten)$d81$),
    (177122, 46367, $d81$de$d81$, $d81$vollstopfen; einpressen$d81$, $d81$prägen; einprägen (Muster)$d81$),
    (177124, 46368, $d81$de$d81$, $d81$vollstopfen; einpressen$d81$, $d81$sich aufdrängen (Gedanken)$d81$),
    (196512, 41296, $d81$uk$d81$, $d81$джерело$d81$, $d81$гній (у ранах)$d81$),
    (196514, 41297, $d81$uk$d81$, $d81$джерело$d81$, $d81$вир (в озері)$d81$);

create temp table v81_here as
select count(*) as listed_here from v81_regen w join public.translation t on t.id = w.id;

create temp table v81_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings;

create function v81_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v81_here) = 0 then
        raise notice 'v81: no listed row here — unseeded schema, nothing to re-gloss';
        return;
    end if;
    if (select listed_here from v81_here) <> 49 then
        raise exception 'v81: only % of the 49 rows are here — the corpus is not the one 09b measured',
            (select listed_here from v81_here);
    end if;
    select count(*) into c from v81_regen w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_text;
    if c <> 0 then raise exception 'v81: % of the listed rows are not the measured rows', c; end if;
    select count(*) into c from v81_regen w
      where (select count(*) from public.translation t where t.sense_id = w.sense_id and t.language = w.language) <> 1;
    if c <> 0 then raise exception 'v81: % senses hold more rows of the language than the clean shape allows', c; end if;
    select groups, pairs into g, p from v81_class();
    if g <> 202 or p <> 208 then raise exception 'v81: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v81_state) <> 184532 or (select texts from v81_state) <> 121229
       or (select senses from v81_state) <> 44049 or (select meanings from v81_state) <> 46275 then
        raise exception 'v81: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v81_state), (select texts from v81_state),
            (select senses from v81_state), (select meanings from v81_state);
    end if;
    raise notice 'v81: 49 copied gloss rows verified by id as the measured single rows of their senses; class at 202 groups / 208 pairs';
end
$do$;

update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v81_regen w
  where t.id = w.id and t.text = w.old_text;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v81_here) = 0 then
        raise notice 'v81: unseeded schema — nothing was re-glossed, guards stand down';
        return;
    end if;
    select count(*) into c from v81_regen w join public.translation t on t.id = w.id
      where t.text <> w.new_text or t.normalized_text <> public.normalize_text(w.new_text);
    if c <> 0 then raise exception 'v81: % re-glossed rows do not state their new gloss with a fresh key', c; end if;
    select count(*) into c from public.translation t
      where t.id in (select id from v81_regen)
        and exists (select 1 from public.translation k where k.sense_id = t.sense_id and k.id <> t.id
                      and k.language = t.language and k.text = t.text);
    if c <> 0 then raise exception 'v81: % senses now state the same answer twice', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v81_state) then raise exception 'v81: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v81_state) then raise exception 'v81: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v81_state) then raise exception 'v81: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v81_state) then raise exception 'v81: % meanings, unchanged expected', c; end if;
    select groups, pairs into g, p from v81_class();
    if g <> 202 or p <> 208 then
        raise exception 'v81: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v81: applied and verified: 49 copied gloss rows re-glossed from their senses'' own definitions (54 keep-both and 1 held data question recorded in the sheet), class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
