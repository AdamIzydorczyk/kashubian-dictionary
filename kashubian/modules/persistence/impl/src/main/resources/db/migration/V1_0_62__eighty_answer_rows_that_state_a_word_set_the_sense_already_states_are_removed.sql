-- Eighty answer rows are removed. Each is a second row on ONE sense in ONE language that states a set of words the
-- sense already states. Sheet: dictionary/db/audit/answer-row-duplicates.csv, ruled by the owner 2026-12-31 (D42)
-- as merge-all: keep the earliest row id, delete the other. This is the duplicate class that plain text dedup never
-- caught — none of the 80 pairs is byte-identical. Every group is exactly two rows and they differ only by CASE, by
-- the ORDER of the same synonyms, or by where a bracketed qualifier sits.
--
--   * 19 pairs share a normalized_text, so the second row is a search no-op: `ziemia`/`Ziemia`, `ces`/`Ces`,
--     `B`/`b`, `baker's peel; bread shovel` vs `baker's peel / bread shovel`. Deleting one is lossless by
--     construction — the surviving row produces the very same search key.
--   * 61 pairs differ only in word order or qualifier position: `pst!; still!` vs `still!; pst!` (de),
--     `lieb; nett` vs `nett; lieb` (de), `домашній сир (кисломолочний)` vs `домашній (кисломолочний) сир` (uk),
--     `to enchant; to charm; to captivate` vs `to charm; to enchant; to captivate` (en). The two sorted token
--     multisets are equal. The owner ruled that a synonym set typed in two orders is one answer, not two: the second
--     row is not a query surface, search tokenises both the same way.
--
-- Measured against production 1.0.61 before writing, and re-measured by the guards below:
--   * 80 groups of exactly 2 rows over 75 senses; 0 byte-identical pairs; by language uk 25, pl 22, en 17,
--     de 16 (de 16 en 17 pl 22 uk 25 deleted here).
--   * No trigger and no foreign key references `translation`, so removing an answer row cascades to nothing
--     (pg_trigger on 'translation': none; pg_constraint with confrelid = translation: none).
--   * No sense loses its answers: the earliest-id row is always the keeper, and no group has a third row. The guard
--     asserts that per sense by row id, not by counting rows.
--   * After the removal the whole corpus contains 0 such pairs: the class is measured before and after inside the
--     file, so it cannot leave the duplicate behind under another row id.
--
-- Nothing else moves: no sense, meaning, entry, word form, text, example or quotation row is touched, and every
-- surviving answer row is byte-for-byte what it was (their hash is taken before and re-taken after, with the 80
-- removed ids excluded from both).

-- ---------------------------------------------------------------------------
-- 0. the rows to remove, and the row of the same sense and language that stays
-- ---------------------------------------------------------------------------
-- columns: drop_id, sense_id, language, drop_text, keep_id, keep_text
create temp table v62_dup (drop_id bigint primary key, sense_id bigint not null, language text not null,
                           drop_text text not null, keep_id bigint not null, keep_text text not null);
insert into v62_dup (drop_id, sense_id, language, drop_text, keep_id, keep_text) values
    (4696, 20172, 'pl', $d62$disis$d62$, 3411, $d62$Disis$d62$),
    (9749, 20171, 'pl', $d62$dis$d62$, 1452, $d62$Dis$d62$),
    (13750, 20160, 'pl', $d62$des$d62$, 4104, $d62$Des$d62$),
    (14184, 20162, 'pl', $d62$deses$d62$, 5659, $d62$Deses$d62$),
    (15162, 11088, 'pl', $d62$truś$d62$, 14676, $d62$truś!$d62$),
    (16678, 20103, 'pl', $d62$Ces$d62$, 8815, $d62$ces$d62$),
    (21402, 44872, 'pl', $d62$mieć wzgląd$d62$, 16967, $d62$wzgląd mieć$d62$),
    (21493, 20307, 'pl', $d62$fis$d62$, 529, $d62$Fis$d62$),
    (22301, 20153, 'pl', $d62$d$d62$, 2069, $d62$D$d62$),
    (23365, 20105, 'pl', $d62$ceses$d62$, 12500, $d62$Ceses$d62$),
    (24169, 20303, 'pl', $d62$Fes$d62$, 19247, $d62$fes$d62$),
    (25622, 20309, 'pl', $d62$fisis$d62$, 6383, $d62$Fisis$d62$),
    (25822, 20277, 'pl', $d62$eis$d62$, 20048, $d62$Eis$d62$),
    (32910, 20278, 'pl', $d62$eisis$d62$, 28035, $d62$Eisis$d62$),
    (32970, 32178, 'pl', $d62$tryb rozkazujący$d62$, 29406, $d62$rozkazujący tryb$d62$),
    (42632, 19815, 'pl', $d62$b$d62$, 42519, $d62$B$d62$),
    (43046, 20274, 'pl', $d62$e$d62$, 34408, $d62$E$d62$),
    (44147, 32177, 'pl', $d62$tryb orzekający (oznajmujący)$d62$, 33860, $d62$oznajmujący (orzekający) tryb$d62$),
    (45341, 4988, 'pl', $d62$Ziemia$d62$, 30643, $d62$ziemia$d62$),
    (47564, 44195, 'pl', $d62$strona czynna$d62$, 33308, $d62$czynna strona$d62$),
    (48771, 11741, 'pl', $d62$Gwiazdka$d62$, 11059, $d62$gwiazdka$d62$),
    (48803, 46872, 'pl', $d62$Łyska$d62$, 33814, $d62$łyska$d62$),
    (87882, 107, 'de', $d62$pst!; still!$d62$, 87323, $d62$still!; pst!$d62$),
    (100319, 15314, 'en', $d62$to wobble; to shake; to rock$d62$, 56910, $d62$to rock; to shake; to wobble$d62$),
    (100453, 17279, 'uk', $d62$гнобитель; мучитель$d62$, 78103, $d62$мучитель; гнобитель$d62$),
    (100461, 21559, 'uk', $d62$казка; байка$d62$, 65653, $d62$байка; казка$d62$),
    (100494, 36123, 'uk', $d62$охота; бажання$d62$, 68599, $d62$бажання; охота$d62$),
    (100532, 13337, 'de', $d62$Brustdrüse; Milchdrüse$d62$, 100207, $d62$Milchdrüse; Brustdrüse$d62$),
    (127302, 296, 'uk', $d62$ялівка; телиця$d62$, 111114, $d62$телиця; ялівка$d62$),
    (138220, 18469, 'en', $d62$female boxer$d62$, 55069, $d62$boxer (female)$d62$),
    (145403, 9832, 'en', $d62$feast; banquet$d62$, 50640, $d62$banquet; feast$d62$),
    (145531, 11624, 'en', $d62$diagonal; oblique; slanted$d62$, 142884, $d62$slanted; diagonal; oblique$d62$),
    (164980, 45957, 'uk', $d62$стародавній; античний$d62$, 64867, $d62$античний; стародавній$d62$),
    (186421, 44237, 'de', $d62$BH; Büstenhalter$d62$, 85021, $d62$Büstenhalter; BH$d62$),
    (186423, 23085, 'de', $d62$BH; Büstenhalter$d62$, 85016, $d62$Büstenhalter; BH$d62$),
    (191802, 3077, 'en', $d62$very small; tiny; little (diminutive)$d62$, 128925, $d62$tiny; very small; little (diminutive)$d62$),
    (191835, 3418, 'en', $d62$to charm; to enchant; to captivate (perfective)$d62$, 135459, $d62$to enchant; to charm; to captivate (perfective)$d62$),
    (191930, 4491, 'en', $d62$here and there; in places$d62$, 130672, $d62$in places; here and there$d62$),
    (192043, 5913, 'en', $d62$to get complicated / tangled (perfective)$d62$, 139002, $d62$to get tangled / complicated (perfective)$d62$),
    (192263, 7720, 'en', $d62$persistently; stubbornly; doggedly$d62$, 145665, $d62$stubbornly; persistently; doggedly$d62$),
    (192630, 11661, 'en', $d62$gap; crack; slit; crevice$d62$, 144105, $d62$crack; slit; crevice; gap$d62$),
    (192727, 12836, 'en', $d62$tablet; pill (medicine)$d62$, 138224, $d62$pill; tablet (medicine)$d62$),
    (192843, 16925, 'en', $d62$baker's peel / bread shovel$d62$, 128265, $d62$baker's peel; bread shovel$d62$),
    (192850, 18330, 'en', $d62$table tennis; ping-pong$d62$, 138270, $d62$ping-pong; table tennis$d62$),
    (193172, 35477, 'en', $d62$sweltering heat; scorching heat$d62$, 142973, $d62$scorching heat; sweltering heat$d62$),
    (193177, 35687, 'en', $d62$spelling; orthography$d62$, 136438, $d62$orthography; spelling$d62$),
    (193251, 42136, 'en', $d62$crack; slit; crevice; gap$d62$, 193250, $d62$gap; crack; slit; crevice$d62$),
    (193269, 44086, 'en', $d62$suspicious; distrustful; wary$d62$, 134802, $d62$distrustful; suspicious; wary$d62$),
    (193306, 1822, 'uk', $d62$домашній (кисломолочний) сир$d62$, 164016, $d62$домашній сир (кисломолочний)$d62$),
    (193356, 4907, 'uk', $d62$задушити; придушити$d62$, 170060, $d62$придушити; задушити$d62$),
    (193375, 5904, 'uk', $d62$завзятий; запеклий$d62$, 169296, $d62$запеклий; завзятий$d62$),
    (193390, 6265, 'uk', $d62$насамперед; спочатку$d62$, 154606, $d62$спочатку; насамперед$d62$),
    (193442, 7155, 'uk', $d62$гамір; галас; гомін$d62$, 168272, $d62$галас; гамір; гомін$d62$),
    (193460, 7671, 'uk', $d62$охолодити; вистудити$d62$, 168985, $d62$вистудити; охолодити$d62$),
    (193464, 7720, 'uk', $d62$наполегливо; вперто$d62$, 167095, $d62$вперто; наполегливо$d62$),
    (193607, 12178, 'uk', $d62$сльота; негода$d62$, 193606, $d62$негода; сльота$d62$),
    (193621, 12648, 'uk', $d62$струснути; потрясти$d62$, 161037, $d62$потрясти; струснути$d62$),
    (193626, 12731, 'uk', $d62$страшний; жахливий$d62$, 157561, $d62$жахливий; страшний$d62$),
    (193629, 12734, 'uk', $d62$страшний; жахливий$d62$, 165130, $d62$жахливий; страшний$d62$),
    (193631, 12836, 'uk', $d62$таблетка; пігулка$d62$, 159608, $d62$пігулка; таблетка$d62$),
    (193642, 13226, 'uk', $d62$сполоснути; змити$d62$, 164721, $d62$змити; сполоснути$d62$),
    (193648, 13373, 'uk', $d62$сад (фруктовий)$d62$, 157422, $d62$фруктовий сад$d62$),
    (193665, 13823, 'uk', $d62$ховати; приховувати$d62$, 164338, $d62$приховувати; ховати$d62$),
    (193684, 18911, 'uk', $d62$малюнок; картина$d62$, 150271, $d62$картина; малюнок$d62$),
    (193725, 25783, 'uk', $d62$ницість; підлість$d62$, 155964, $d62$підлість; ницість$d62$),
    (193768, 32418, 'uk', $d62$електронна поштова скринька$d62$, 151373, $d62$поштова скринька (електронна)$d62$),
    (193769, 30735, 'uk', $d62$дехто; деякі$d62$, 155975, $d62$деякі; дехто$d62$),
    (193796, 38247, 'uk', $d62$порядок; лад$d62$, 149220, $d62$лад; порядок$d62$),
    (193836, 1008, 'de', $d62$Ansichtskarte; Postkarte$d62$, 181511, $d62$Postkarte; Ansichtskarte$d62$),
    (193901, 4031, 'de', $d62$nett; lieb$d62$, 173807, $d62$lieb; nett$d62$),
    (193935, 4491, 'de', $d62$hier und da; stellenweise$d62$, 173473, $d62$stellenweise; hier und da$d62$),
    (194022, 5912, 'de', $d62$verwirren; verkomplizieren; verwickeln$d62$, 182588, $d62$verwickeln; verkomplizieren; verwirren$d62$),
    (194050, 6244, 'de', $d62$sich hineinzwängen; sich hineindrängen$d62$, 189040, $d62$sich hineindrängen; sich hineinzwängen$d62$),
    (194177, 7716, 'de', $d62$gewöhnt an; gewohnt$d62$, 183990, $d62$gewohnt; gewöhnt an$d62$),
    (194466, 12648, 'de', $d62$erschüttern; schütteln$d62$, 182516, $d62$schütteln; erschüttern$d62$),
    (194582, 19286, 'de', $d62$vertreiben; verjagen$d62$, 183164, $d62$verjagen; vertreiben$d62$),
    (194590, 19445, 'de', $d62$vertreiben; verjagen$d62$, 183167, $d62$verjagen; vertreiben$d62$),
    (194695, 27902, 'de', $d62$langsam; gemächlich$d62$, 177574, $d62$gemächlich; langsam$d62$),
    (194727, 30735, 'de', $d62$manche; einige$d62$, 177446, $d62$einige; manche$d62$),
    (194819, 44924, 'de', $d62$Konflikt; Streit; Auseinandersetzung$d62$, 186286, $d62$Streit; Auseinandersetzung; Konflikt$d62$);

-- is this database the corpus the sheet was read from? an unseeded schema (CI, a spec's Testcontainers database)
-- holds none of these ids, and the rest of the file must then stay out of the way.
create temp table v62_here as
select count(*) as listed_here from v62_dup d
  join public.translation t on t.id = d.drop_id
  join public.translation k on k.id = d.keep_id;

-- the token multiset the audit used to recognise these duplicates: lowercased word runs, sorted, so parentheses,
-- commas, case and word order all normalise away
create function v62_multiset(t text) returns text
  language sql immutable as
$$select string_agg(tok, ' ' order by tok)
      from unnest(array_remove(regexp_split_to_array(lower(btrim(t)), '[^[:alnum:]_]+'), '')) tok$$;

-- ---------------------------------------------------------------------------
-- 1. before: every listed row is where the sheet read it, and is a real duplicate of its keeper
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    select count(*) into c from v62_dup;
    if c <> 80 then raise exception 'v62: % duplicate pairs listed, expected 80', c; end if;

    if (select listed_here from v62_here) = 0 then
        raise notice 'v62: no listed answer row here — unseeded schema, nothing to remove';
        return;
    end if;
    if (select listed_here from v62_here) <> 80 then
        raise exception 'v62: only % of the 80 pairs are present here — the corpus is not the one the owner ruled on',
            (select listed_here from v62_here);
    end if;

    -- each removed row exists, on the sense and language the sheet names, stating exactly the text it read
    select count(*) into c from v62_dup d
      where not exists (select 1 from public.translation t
                          where t.id = d.drop_id and t.sense_id = d.sense_id
                            and t.language = d.language and t.text = d.drop_text);
    if c <> 0 then raise exception 'v62: % removed rows are not where the sheet read them', c; end if;

    -- and so does its keeper
    select count(*) into c from v62_dup d
      where not exists (select 1 from public.translation k
                          where k.id = d.keep_id and k.sense_id = d.sense_id
                            and k.language = d.language and k.text = d.keep_text);
    if c <> 0 then raise exception 'v62: % keeper rows are not where the sheet read them', c; end if;

    -- the class really is a duplicate class: the removed row states the same word multiset as its keeper
    select count(*) into c from v62_dup d
      where v62_multiset(d.drop_text) is distinct from v62_multiset(d.keep_text);
    if c <> 0 then raise exception 'v62: % removed rows do not duplicate their keeper', c; end if;

    -- and the class really is pairs: exactly two rows of that multiset on that sense and language, no third
    select count(*) into c from v62_dup d
      where (select count(*) from public.translation x
              where x.sense_id = d.sense_id and x.language = d.language
                and v62_multiset(x.text) = v62_multiset(d.drop_text)) <> 2;
    if c <> 0 then raise exception 'v62: % groups are not exactly two rows', c; end if;

    -- no id is asked to be both kept and removed
    select count(*) into c from v62_dup d where d.drop_id = d.keep_id
       or exists (select 1 from v62_dup e where e.keep_id = d.drop_id);
    if c <> 0 then raise exception 'v62: % rows would be both kept and removed', c; end if;

    -- no sense loses its answers: keeping the other row of the pair is enough for every sense listed
    select count(*) into c from v62_dup d
      where not exists (select 1 from public.translation t
                          where t.sense_id = d.sense_id and t.id = d.keep_id);
    if c <> 0 then raise exception 'v62: % senses would be left without the answer they keep', c; end if;

    -- the class as measured: 80 such pairs exist in this corpus today
    select count(*) into c from public.translation a
      join public.translation b on a.sense_id = b.sense_id and a.language = b.language and a.id < b.id
     where v62_multiset(a.text) = v62_multiset(b.text) and v62_multiset(a.text) is not null;
    if c <> 80 then raise exception 'v62: % duplicate answer pairs in this corpus, expected the 80 measured', c; end if;

    raise notice 'v62: 80 duplicate answer rows verified against live rows, each a word set its sense already states';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the state before: counts, and a hash of every answer row this file must not change
-- ---------------------------------------------------------------------------
create temp table v62_state as
select (select count(*) from public.translation)        as answers,
       (select count(*) from public.translation) - 80   as answers_after,
       (select count(*) from public.localized_text)     as texts,
       (select count(*) from public.example)            as examples,
       (select count(*) from public."quote")            as quotes,
       (select count(*) from public.sense)              as senses,
       (select count(*) from public.meaning)            as meanings,
       (select count(*) from public.kashubian_entry)    as entries,
       (select count(*) from public.word_form)          as forms,
       (select count(*) from public.synonym)            as synonyms,
       (select count(*) from public.antonym)            as antonyms,
       (select md5(string_agg(t.sense_id::text || '/' || t.language || '/' || t.text || '/'
                              || t.normalized_text, ',' order by t.id))
          from public.translation t
         where t.id not in (select drop_id from v62_dup))               as kept_answers,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                              || lt.language || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt)                                as all_texts,
       (select md5(string_agg(x.sense_id::text || '|' || x.example, ',' order by x.id))
          from public.example x)                                       as all_examples,
       (select md5(string_agg(q.sense_id::text || '|' || q.quote, ',' order by q.id))
          from public."quote" q)                                       as all_quotes;

-- ---------------------------------------------------------------------------
-- 3. the removal — by row id AND the exact text it states
-- ---------------------------------------------------------------------------
delete from public.translation t
 where t.id in (select drop_id from v62_dup)
   and exists (select 1 from v62_dup d where d.drop_id = t.id and d.drop_text = t.text);

-- ---------------------------------------------------------------------------
-- 4. after: only the 80 rows are gone, the class is closed, and nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; h text;
begin
    if (select listed_here from v62_here) = 0 then return; end if;

    -- exactly 80 answer rows are gone, no more and no less
    select count(*) into c from public.translation;
    if c <> (select answers_after from v62_state) then
        raise exception 'v62: % answer rows, expected the before-count minus 80', c;
    end if;

    -- every removed id is really gone and every keeper is really still there
    select count(*) into c from public.translation where id in (select drop_id from v62_dup);
    if c <> 0 then raise exception 'v62: % of the 80 removed rows are still present', c; end if;
    select count(*) into c from public.translation where id in (select keep_id from v62_dup);
    if c <> 80 then raise exception 'v62: % keeper rows remain, expected all 80', c; end if;

    -- no sense is left without answers, checked by row id per sense, not by counting rows
    select count(*) into c from (
        select s.id from public.sense s
         where exists (select 1 from v62_dup d where d.sense_id = s.id)
           and not exists (select 1 from public.translation t where t.sense_id = s.id)) x;
    if c <> 0 then raise exception 'v62: % senses are left with no answers at all', c; end if;

    -- the class is closed: no sense and language now states the same word multiset twice
    select count(*) into c from public.translation a
      join public.translation b on a.sense_id = b.sense_id and a.language = b.language and a.id < b.id
     where v62_multiset(a.text) = v62_multiset(b.text) and v62_multiset(a.text) is not null;
    if c <> 0 then raise exception 'v62: % duplicate answer pairs are left, expected none', c; end if;

    -- no other count moves
    select count(*) into c from public.localized_text;
    if c <> (select texts from v62_state) then raise exception 'v62: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v62_state) then raise exception 'v62: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v62_state) then raise exception 'v62: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v62_state) then
        raise exception 'v62: % senses, expected unchanged — this file removes answer rows, it merges no senses', c;
    end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v62_state) then raise exception 'v62: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v62_state) then raise exception 'v62: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v62_state) then raise exception 'v62: % word-form rows, expected unchanged', c; end if;
    select count(*) into c from public.synonym;
    if c <> (select synonyms from v62_state) then raise exception 'v62: % synonym rows, expected unchanged', c; end if;
    select count(*) into c from public.antonym;
    if c <> (select antonyms from v62_state) then raise exception 'v62: % antonym rows, expected unchanged', c; end if;

    -- every surviving answer row, and every row of every other table, is byte-for-byte what it was
    select md5(string_agg(t.sense_id::text || '/' || t.language || '/' || t.text || '/'
                          || t.normalized_text, ',' order by t.id))
      into h from public.translation t where t.id not in (select drop_id from v62_dup);
    if h is distinct from (select kept_answers from v62_state) then
        raise exception 'v62: some answer row outside the 80 changed — this file removes 80 duplicate rows and nothing else';
    end if;
    select md5(string_agg(lt.owner_table || '/' || lt.owner_id::text || '/' || lt.field || '/'
                          || lt.language || '/' || lt.content, ',' order by lt.id))
      into h from public.localized_text lt;
    if h is distinct from (select all_texts from v62_state) then
        raise exception 'v62: localized_text changed — this file touches no definition, headword or grammar label';
    end if;
    select md5(string_agg(x.sense_id::text || '|' || x.example, ',' order by x.id))
      into h from public.example x;
    if h is distinct from (select all_examples from v62_state) then
        raise exception 'v62: example sentences changed';
    end if;
    select md5(string_agg(q.sense_id::text || '|' || q.quote, ',' order by q.id))
      into h from public."quote" q;
    if h is distinct from (select all_quotes from v62_state) then
        raise exception 'v62: quotations changed';
    end if;

    raise notice 'v62: 80 duplicate answer rows removed, the earliest id of each pair kept, every other answer row unchanged';
end
$do$;

drop function v62_multiset(text);
