-- Polish gloss rows the owner marked in the fill files (db/sources/trans notes:
-- "Misspelled form of X", "Typo variant of X", "Likely typo for X", "Misspelling (diacritic)
-- of X"): the gloss states a source typo, the note names the correct word. Owner instruction
-- 2026-12-31: those corrections were made in the files and are to be applied.
--
-- The pairs (193, from tools/mt build-pl-corrections-*) are applied against the live corpus:
-- a pl row stating exactly the bad text, for a sense the join found, is updated to the fixed
-- text (normalized_text recomputed with normalize_text, as V1_0_27/V1_0_30 do); where the
-- sense already states the fixed text, the typo row only duplicates it wrongly and is removed.
-- Measured beforehand (plcheck, 2026-12-31): 163 rows match (160 update, 3 remove); the other
-- 30 pairs state texts no row carries (already repaired shapes or stale keys) - they change
-- nothing. Asserts below stop the file if reality differs.

-- ---------------------------------------------------------------------------
-- 1. the pairs and the rows they address
-- ---------------------------------------------------------------------------
create temp table p32_pairs (bad text not null, fixed text not null, primary key (bad, fixed));
insert into p32_pairs (bad, fixed) values
    ('bblokowanie (się)', 'blokowanie'),
    ('beatyfikaçja', 'beatyfikacja'),
    ('brzuchomówstwò', 'brzuchomówstwo'),
    ('czesć', 'cześć'),
    ('doniosly', 'doniosły'),
    ('doschnać', 'doschnąć'),
    ('dowlekac', 'dowlekać'),
    ('drapac', 'drapać'),
    ('ewenualność', 'ewentualność'),
    ('fauszywy', 'fałszywy'),
    ('gabłotka', 'gablotka'),
    ('galaterka', 'galaretka'),
    ('gałęźowy', 'gałęziowy'),
    ('gdakac', 'gdakać'),
    ('gegać', 'gęgać'),
    ('gegała', 'gęgała'),
    ('genęracja', 'generacja'),
    ('grępłarz', 'gręplarz'),
    ('grzęznać', 'grzęznąć'),
    ('hobbi', 'hobby'),
    ('jasnoczerzwiony', 'jasnoczerwony'),
    ('jezykoznawstwo', 'językoznawstwo'),
    ('jeżliby', 'jeśliby/jeżeliby'),
    ('kabłaczek', 'kabłączek'),
    ('katapulowanie', 'katapultowanie'),
    ('kaytecheta', 'katecheta'),
    ('kądzieł', 'kądziel'),
    ('kiełnzać', 'kiełznać'),
    ('kiłbasa', 'kiełbasa'),
    ('kitąjka', 'kitajka'),
    ('knebłować', 'kneblować'),
    ('kolnąc', 'kolnąć'),
    ('kołtuniasti', 'kołtuniasty'),
    ('komputeryzowac', 'komputeryzować'),
    ('korbówy', 'korbowy'),
    ('krakac', 'krakać'),
    ('krasnaludek', 'krasnoludek'),
    ('kreditowac', 'kredytować'),
    ('kruszónka', 'kruszonka'),
    ('krwawnikówy', 'krwawnikowy'),
    ('kuratelą', 'kuratela'),
    ('kwalifíkacja', 'kwalifikacja'),
    ('lasaeczka', 'laseczka'),
    ('lekomyślność', 'lekkomyślność'),
    ('lękarski', 'lekarski'),
    ('lękceważący', 'lekceważący'),
    ('lotniczyv', 'lotniczy'),
    ('macierzanak', 'macierzanka'),
    ('madarynkowy', 'mandarynkowy'),
    ('malomieszczanin', 'małomieszczanin'),
    ('maltańskí', 'maltański'),
    ('manadatariuszka', 'mandatariuszka'),
    ('manifestantkav', 'manifestantka'),
    ('margrabiowskiv', 'margrabiowski'),
    ('marnotrastwo', 'marnotrawstwo'),
    ('marynaski', 'marynarski'),
    ('matafora', 'metafora'),
    ('melodramtyzowanie', 'melodramatyzowanie'),
    ('mełancholia', 'melancholia'),
    ('miałczeć', 'miauczeć'),
    ('miałknąć', 'miauknąć'),
    ('miedzynarodowy', 'międzynarodowy'),
    ('miedż', 'miedź'),
    ('mięciuctko', 'mięciutko'),
    ('milka', 'miłka'),
    ('milusienko', 'milusieńko'),
    ('mińer', 'miner'),
    ('mlękopędny', 'mlekopędny'),
    ('mlynek', 'młynek'),
    ('młodzięniaszek', 'młodzieniaszek'),
    ('mongoidalny', 'mongoloidalny'),
    ('monografía', 'monografia'),
    ('monografíczny', 'monograficzny'),
    ('musknąć', 'musnąć'),
    ('nabarłozyć', 'nabarłożyć'),
    ('nachwytąć', 'nachwytać'),
    ('nadzemny', 'nadziemny'),
    ('naheblowac', 'naheblować'),
    ('najmądzrejszy', 'najmądrzejszy'),
    ('najprzewielebníejszy', 'najprzewielebniejszy'),
    ('naklaniać', 'nakłaniać'),
    ('nakrapianíe', 'nakrapianie'),
    ('napuśćić', 'napuścić'),
    ('narobiić', 'narobić'),
    ('nawiąz', 'nawiąż'),
    ('nażąc', 'nażąć'),
    ('nezdara', 'niezdara'),
    ('nianażarty', 'nienażarty'),
    ('niechlujmość', 'niechlujność'),
    ('nieuczicwie', 'nieuczciwie'),
    ('niewyrażny', 'niewyraźny'),
    ('niezalezny', 'niezależny'),
    ('niuczciwy', 'nieuczciwy'),
    ('nizgodny', 'niezgodny'),
    ('noż', 'nóż'),
    ('oblegac', 'oblegać'),
    ('oblicać', 'obliczać'),
    ('obszyawać', 'obszywać'),
    ('obtaczć', 'obtaczać'),
    ('ochłodzienie', 'ochłodzenie'),
    ('ociążale', 'ociężale'),
    ('ociążałość', 'ociężałość'),
    ('ociążały', 'ociężały'),
    ('okiełzanć', 'okiełznać'),
    ('okilista', 'okulista'),
    ('okrecać', 'okręcać'),
    ('oplec', 'opleć'),
    ('osiemdzisiątka', 'osiemdziesiątka'),
    ('oslepiać', 'oślepiać'),
    ('oswojić', 'oswoić'),
    ('otacznie', 'otaczanie'),
    ('otrożnie', 'ostrożnie'),
    ('paleoamerykanski', 'paleoamerykański'),
    ('paluszeczk', 'paluszeczek'),
    ('pałajacy', 'pałający'),
    ('pałuszek', 'paluszek'),
    ('pamiatkowy', 'pamiątkowy'),
    ('pamietający', 'pamiętający'),
    ('panafrikański', 'panafrykański'),
    ('parafrazowac', 'parafrazować'),
    ('paralolnik', 'parasolnik'),
    ('paralolowaty', 'parasolowaty'),
    ('parcelacjas', 'parcelacja'),
    ('parosyzm', 'paroksyzm'),
    ('parowanir', 'parowanie'),
    ('partacywo', 'partactwo'),
    ('partzancki', 'partyzancki'),
    ('pasachalny', 'paschalny'),
    ('pastwć', 'pastwić'),
    ('paszoznastwo', 'paszoznawstwo'),
    ('patentowac', 'patentować'),
    ('patytet', 'parytet'),
    ('pejzarzysta', 'pejzażysta'),
    ('peklowac', 'peklować'),
    ('periodzyczność', 'periodyczność'),
    ('piatka', 'piątka'),
    ('pierwododny', 'pierworodny'),
    ('pierworodztwo', 'pierworództwo'),
    ('podmówieć', 'podmówić'),
    ('podogadzć', 'podogadzać'),
    ('podunąć', 'podsunąć'),
    ('podwienięty', 'podwinięty'),
    ('podziekowanie', 'podziękowanie'),
    ('pogardliwe', 'pogardliwie'),
    ('połonizować', 'polonizować'),
    ('pomnażć', 'pomnażać'),
    ('posredniczący', 'pośredniczący'),
    ('powiedzeć', 'powiedzieć'),
    ('pryczynić', 'przyczynić'),
    ('przeblagać', 'przebłagać'),
    ('przegryzac', 'przegryzać'),
    ('przestawć', 'przestawać'),
    ('przesunć', 'przesunąć'),
    ('przeszkadzac', 'przeszkadzać'),
    ('przeszukac', 'przeszukać'),
    ('prześcignąc', 'prześcignąć'),
    ('przewódzca', 'przywódca'),
    ('przeznaczć', 'przeznaczać'),
    ('prznocować', 'przenocować'),
    ('przyciągnąc', 'przyciągnąć'),
    ('przycięzko', 'przyciężko'),
    ('przyplatywać', 'przyplątywać'),
    ('przyptząc', 'przyprząc'),
    ('przysiądz', 'przysiąc'),
    ('psrokato', 'pstrokato'),
    ('ptrzedrzeć', 'przedrzeć'),
    ('rechotac', 'rechotać'),
    ('rozbójniczjka', 'rozbójniczka'),
    ('rozdzilać', 'rozdzielać'),
    ('rozkladać', 'rozkładać'),
    ('rozpostrzec', 'rozpostrzeć'),
    ('rózłąka', 'rozłąka'),
    ('rzeżba', 'rzeźba'),
    ('skapo', 'skąpo'),
    ('sląsk', 'Śląsk'),
    ('słodziuszieńko', 'słodziusieńko'),
    ('smarowac', 'smarować'),
    ('spedząć', 'spędzać'),
    ('splatywać (uplątywać)', 'splątywać'),
    ('stałowy', 'stalowy'),
    ('stumień', 'strumień'),
    ('szastac', 'szastać'),
    ('tatmten', 'tamten'),
    ('Trzrebielino', 'Trzebielino'),
    ('udowadnić', 'udowodnić'),
    ('waoienny', 'wapienny'),
    ('węrbunek', 'werbunek'),
    ('wganiac', 'wganiać'),
    ('wmiawiać', 'wmawiać'),
    ('wrzaskliwośc', 'wrzaskliwość'),
    ('wspólpracować', 'współpracować'),
    ('wyróznienie', 'wyróżnienie'),
    ('zagoic', 'zagoić');

create temp table p32_target as
select t.id, t.sense_id, p.bad, p.fixed,
       exists (select 1 from public.translation t2
               where t2.sense_id = t.sense_id and t2.language = 'pl' and t2.text = p.fixed) as already_there
  from public.translation t
  join p32_pairs p on p.bad = t.text
 where t.language = 'pl';

-- ---------------------------------------------------------------------------
-- 2. apply: correct in place, or drop the duplicate where the right form is stated
-- ---------------------------------------------------------------------------
delete from public.translation
 where id in (select id from p32_target where already_there);

update public.translation t
   set text = s.fixed, normalized_text = normalize_text(s.fixed)
  from (select id, fixed from p32_target where not already_there) s
 where t.id = s.id;

-- ---------------------------------------------------------------------------
-- 3. asserts
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
  -- a source-repair file over rows the tool read from the corpus: with no gloss rows there is
  -- nothing to correct and the counts below describe the correction. over a corpus that holds
  -- them, every row the tool matched must still be here
  if (select count(*) from p32_target) = 0 then return; end if;

  select count(*) into c from p32_target;
  if c <> 163 then raise exception 'p32: % target rows, expected 163', c; end if;
  select count(*) into c from public.translation where language = 'pl';
  if c <> 48404 then raise exception 'p32: pl rows now % (expected 48407 - 3)', c; end if;
end $do$;
