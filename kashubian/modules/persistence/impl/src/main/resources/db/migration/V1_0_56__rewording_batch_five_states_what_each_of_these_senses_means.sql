-- Re-wording batch 5 (owner ruling 2026-12-31, D35): 13 definitions of senses that share an
-- article with a sibling sense and are described by one sentence covering only one of them.
--
-- The pool was measured again before drafting, with the unit the class-3 sheet states (the (entry,
-- definition) pair, deduplicated when one sense set is claimed by several headwords): at 1.0.55 it is
-- **67 work units / 134 senses**, 50 attested by an example sentence or a quotation and 17 not. The four
-- register-only units the owner held aside (tatk 10487/40316, czó(ł)! 107/45673, òbleczënk 8261/43226,
-- zagrzôc sã 9471/44685) are skipped as ruled, so this batch is the top 16 of the remaining 46.
--
-- dictionary/db/audit/rewording-batch-05.csv is the sheet: per sense it records the sentence production
-- states (verified byte-for-byte, 32/32), the material the draft was made from
-- (`grounded_in_evidence`, generated from a 297-row dump of the live rows, which also pulled every
-- sibling sense of each touched article so that no draft could repeat a wording the article already
-- states), and what drafting found in that material. Every new sentence below states what the sense's OWN
-- answer rows and example sentences state — which is what the shared sentence hides:
--   pòwroznik 29960 / 46771: the shared text is the plant Potentilla anserina, which 29960 is (two
--              sentences: „Gãsé zelé ùżiwelë czedës dżerbarze do dżerbòwaniô skórów“, „Pòwroznik mô wiele
--              witaminë C…“). The other side is a coin: de:Silberling (biblisch: dreißig Silberlinge),
--              en:piece of silver / silver coin (biblical), pl:srebrnik, uk:срібняк (бібл.). Nothing about
--              the plant fits it.
--   gùmówc 27414 / 27415: the shared text is the tall rubber boot (Galosche, kalosz). The other side says
--              in its own sentence what it is: „Czedës gùmówce, jinaczi zwóné kaloszama, bëłë krótëchné,
--              nosëło sã je na bótë, cobë jich nie ùczapac“ — short, worn over shoes — and answers
--              pl:gumiak, gumowiec.
--   gòrączka 24453 / 46721: high temperature AND high humidity is 24453 („Ale nama dzysô rządzy mòknica…“,
--              „Dzysô to je gòrączka na dwòrze“); the other side is dry heat — pl:skwar, de:Gluthitze;
--              drückende Hitze, en:scorching heat, uk:спека.
--   parafianizna 24047 / 46719: parochialism is 24047, whose own sentences define it („Parafianizna znaczi
--              jedno, blós zainteresowanié leno tim co tikô nôbëższi òbéńdë“); the other side answers
--              pl:zacofanie, de:Rückständigkeit, en:backwardness; underdevelopment — a different concept.
--   wërzëgac 7238 / 41069: the shared „Potocznie:“ belongs to the coarse side (auskotzen, erbrechen (derb),
--              wyrzygać, виблювати (груб.)); 41069 answers the neutral words (sich übergeben, erbrechen,
--              zwymiotować, zwrócić jedzenie) and has its own sentence about setting right what disagreed.
--   niedobri 6831 / 29837: „a person who harms others“ is 6831 („Z niedobrima lëdzama lepi ni miec nick do
--              ùczinkù“); 29837 is the plain negation of the adjective — pl:niedobry, de:nicht gut,
--              en:not good; unkind; stale/spoiled (food) — with its own sentence.
--   wëżiwac sã 25310 / 46724: tormenting (quälen, schikanieren, „Òn sã òkrutno paswił nad nama“) versus
--              wyżywać się — de:seine Wut auslassen an; sich ausleben, en:to take one's anger out on.
--   czosóny 25230 / 25231: the result of dressing stone or wood (behauen, ciosany, „Fùńdament z czosónëch
--              kamieni“) versus an adjective of the tool and manner — de:Hau-; Schlag-, pl:ciosowy,
--              uk:тесовий; ударний.
--   blewiązeczka 12523 / 38259: one note, „Zdrobnienie od: blewiązka“, stands where two meanings are. The
--              rows and the sentences name two objects: a coloured ribbon (Schleifchen, wstążeczka, „Móm
--              całą szuflôdã tëch farwnëch blewiąeczków“) and a narrow tape (Bändchen, tasiemeczka,
--              „…wëkùńczëc brzég tëch bùkksów dzeculka blewiązeczkama“).
--   pewno! 44679 / 44680: an adverb of certainty and conjecture (pewnie, prawdopodobnie, wohl,
--              wahrscheinlich, мабуть) versus an affirmative particle that every language marks as out of
--              use (pl:jużci (przestarzale), de:jawohl; freilich (veraltet), en:of course (dated),
--              uk:авжеж; певно (заст.)).
--   zaraza 29638 / 30374: the old word for pestilence, also used as an exclamation (Seuche, Pest,
--              „en:plague; pestilence (also curse: o zarazo!)“, „Lëdze òd wiedno bòjalë sã mòrowi zarazë“)
--              versus the neutral medical term (Epidemie, epidemic, epidemia, епідемія).
--
-- 19 senses are asserted UNCHANGED. 13 are the owner's keep: their own sentence describes them
-- (wërzëgac 7238, gùmówc 27414, gãsé zelé 29960, zagrzôc 3724, naklejka 29746, zaraza 29638, dzywnisa
-- 28862, niedobri 6831, pastwic sã 25310, czosóny 25230, gòrączka 24453, parafianizna 24047, cëdôk 14758)
-- and only the sense it does not describe is re-worded. 6 are held, and holding them is the
-- ruling, not a gap:
--   * zagrzôc 44684 is a register twin of 3724 (pl:ugrzać (potocznie), de:erwärmen (umgangssprachlich),
--     uk:зігріти (розм.)) with no sentence of its own — the register-only class of D29.
--   * naklejka 29747, dzywnisa 28864, cëdôk 25294 differ from their sibling only in which near-synonym a
--     translator chose (nalepka versus naklejka, ekscentryczka versus dziwaczka, ekscentryk versus dziwak),
--     and each side's own sentence describes the very same thing: „Nalepczi z kaszëbską stanicą, z Grifã“
--     is a printed sticker like 29746's, „Dzywnisa z ni je, to je prôwda, ale jaką òna je dobrą szkólną“
--     the same woman, „Z tim cëdôkã to nie jidze przińc do zgòdë“ the same man. Nothing can be re-worded
--     here; these three are merge questions.
--   * Léna 18259 and 18260 share „Imię żeńskie.“, which is a placeholder rather than a definition, while
--     the same article describes that name properly at 18258 („Żeńskie imię o pochodzeniu greckim…“). The
--     two sides are two ways of answering one name (Helena versus Lena). Both go to the merge question.
--
-- After this file, exactly 5 wordings are still stated by two senses of the batch, and every one
-- of them is a pair the owner held for another class. That count is asserted below: a sixth would mean a
-- re-wording did not land.
--
-- Reading this material found things this file does NOT fix, each needing its own ruling:
--   * 891 senses state no meaning at all: 472 whose whole definition is "Imię żeńskie."/"Imię męskie." and
--     419 whose whole definition is "Zdrobnienie od: X" — db/audit/placeholder-definitions.csv. 486 of them
--     have an example sentence of their own, so a definition could be written from the corpus; none lacks
--     answers; 71 stand under a headword that has several senses, so the placeholder also hides real
--     polysemy from every earlier measurement. blewiązeczka above is one of them, and that is how the class
--     was found.
--   * pòwroznik has two unrelated meanings in one article (a plant and a silver coin): homonymy, not a
--     wording problem. gòrączka 24453 carries a whole answer set about a sausage (pl:parówka,
--     de:Würstchen; Wiener Würstchen, en:frankfurter; hot dog sausage, uk:сосиска) that no definition and no
--     sentence mentions, while parówka has its own entry (24396) — the class-2 shape. niedobri 6831 carries
--     de:wütend (böse auf jemanden sein) / en:angry, likewise undescribed.
--   * 11 pairs of answer rows state the same words for one sense in one language in another order; none is
--     a pure permutation, a qualifier has moved (домашній сир (кисломолочний) versus домашній (кисломолочний)
--     сир). No sense of this batch is involved.
-- ---------------------------------------------------------------------------
-- 0. what was ruled, with the sentence it must still find
-- ---------------------------------------------------------------------------
create temp table v56_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v56_def (sense_id, old_text, new_text) values
    (41069, 'Potocznie: wyrzucić zawartość żołądka przez przełyk i jamę ustną.', 'Oddać przez usta to, co było w żołądku; wymiotować — słowo neutralne, nie grubiańskie.'),
    (27415, 'Gumowy but z cholewą (lub bez cholewy, wówczas nakładany na obuwie) do noszenia w czasie deszczu lub do chodzenia po bardzo mokrym terenie.', 'Krótki gumowy but albo gumowa nakładka zakładana na obuwie, żeby go nie zmoczyć; gumiak, gumowiec.'),
    (46771, 'Potentilla anserina L. lub Argentina anserina - gatunek byliny kłączowej z rodziny różowatych (Rosaceae), rośnie w wilgotnych miejscach: na łąkach, pastwiskach, przydrożach, nad brzegami stawów i rowów, ma złocistożółte kwiaty; roślina miododajna, a także lecznicza - stosowana jako środek ściągający i przeciwzapalny oraz rozkurczający na mięśnie gładkie; w kuchni wykorzystuje się liście (np. do zupy) i kłącze (ma smak podobny do pasternaku).', 'Srebrnik — moneta srebrna; w Biblii: trzydzieści srebrników.'),
    (30374, 'Niebezpieczna dla życia (ludzi, zwierząt, roślin) choroba zakaźna występująca w masowej skali na jakimś terenie.', 'Epidemia — choroba zakaźna ogarniająca wiele osób na jakimś terenie w tym samym czasie; termin neutralny, naukowy.'),
    (29837, 'O człowieku: taki, który szkodzi innym, postępuje nieuczciwie i niesprawiedliwie.', 'Niebędący dobrym — przeczenie przymiotnika dobri; o człowieku: zły, nieżyczliwy; o jedzeniu: czerstwy, nieświeży.'),
    (46724, 'Znęcać się nad kimś fizycznie lub psychicznie lub krytykować kogoś lub coś zbyt surowo.', 'Wyżywać się — okazywać na kimś swoją złość, rozładowywać ją na kimś; też: robić po swojemu, urządzać się, jak się chce.'),
    (25231, 'Obrabiony kamień lub drewno różnego rodzaju narzędziami.', 'Przymiotnik od ciosac: ciosowy — służący do ciosania, obrabiania kamienia albo drewna; uderzeniowy.'),
    (46721, 'Stan wysokiej temperatury i dużej wilgotności powietrza.', 'Skwar, skwary — bardzo suche, palące gorące powietrze; przytłaczający żar.'),
    (46719, 'Zaściankowość, prowincjonalizm.', 'Zacofanie, niedorozwój — bycie w tyle za innymi, niebędący na poziomie innych.'),
    (12523, 'Zdrobnienie od: blewiązka.', 'Cienka wstążeczka, mała kokardka — zdrobnienie od blewiązka; kolorowa, do wiązania i zdobienia.'),
    (38259, 'Zdrobnienie od: blewiązka.', 'Wąska tasiemeczka, cienka taśma — zdrobnienie od blewiązka; do wykańczania brzegów, do szycia i ozdabiania.'),
    (44679, 'Słowo wzmacniające jakieś stwierdzenie.', 'Pewnie, z pewnością; też jako przypuszczenie: prawdopodobnie, ma się zdawać — słowo potwierdzające, co mówiący uważa za pewne.'),
    (44680, 'Słowo wzmacniające jakieś stwierdzenie.', 'Jużci, naturalnie — partykuła twierdząca, dziś przestarzała.');

-- the senses the owner kept, and the ones held for another class: all assert the sheet's sentence
create temp table v56_hold (sense_id bigint primary key, text text not null);
insert into v56_hold (sense_id, text) values
    (7238, 'Potocznie: wyrzucić zawartość żołądka przez przełyk i jamę ustną.'),
    (27414, 'Gumowy but z cholewą (lub bez cholewy, wówczas nakładany na obuwie) do noszenia w czasie deszczu lub do chodzenia po bardzo mokrym terenie.'),
    (29960, 'Potentilla anserina L. lub Argentina anserina - gatunek byliny kłączowej z rodziny różowatych (Rosaceae), rośnie w wilgotnych miejscach: na łąkach, pastwiskach, przydrożach, nad brzegami stawów i rowów, ma złocistożółte kwiaty; roślina miododajna, a także lecznicza - stosowana jako środek ściągający i przeciwzapalny oraz rozkurczający na mięśnie gładkie; w kuchni wykorzystuje się liście (np. do zupy) i kłącze (ma smak podobny do pasternaku).'),
    (3724, 'Grzejąc, uczynić coś ciepłym lub gorącym.'),
    (44684, 'Grzejąc, uczynić coś ciepłym lub gorącym.'),
    (29746, 'Kawałek zadrukowanego papieru lub folii z samoprzylepną powierzchnią po jednej stronie.'),
    (29747, 'Kawałek zadrukowanego papieru lub folii z samoprzylepną powierzchnią po jednej stronie.'),
    (29638, 'Niebezpieczna dla życia (ludzi, zwierząt, roślin) choroba zakaźna występująca w masowej skali na jakimś terenie.'),
    (28862, 'Kobieta, która zdaniem mówiącego zachowuje się dziwnie, w sposób mocno odbiegający od tzw. normy, ma nietypowy, zwracający uwagę wygląd, wygłasza poglądy skrajnie różne od poglądów większości znanych mu osób itp.'),
    (28864, 'Kobieta, która zdaniem mówiącego zachowuje się dziwnie, w sposób mocno odbiegający od tzw. normy, ma nietypowy, zwracający uwagę wygląd, wygłasza poglądy skrajnie różne od poglądów większości znanych mu osób itp.'),
    (6831, 'O człowieku: taki, który szkodzi innym, postępuje nieuczciwie i niesprawiedliwie.'),
    (25310, 'Znęcać się nad kimś fizycznie lub psychicznie lub krytykować kogoś lub coś zbyt surowo.'),
    (25230, 'Obrabiony kamień lub drewno różnego rodzaju narzędziami.'),
    (24453, 'Stan wysokiej temperatury i dużej wilgotności powietrza.'),
    (24047, 'Zaściankowość, prowincjonalizm.'),
    (18259, 'Imię żeńskie.'),
    (18260, 'Imię żeńskie.'),
    (14758, 'Człowiek o dziwnych, zdaniem mówiącego, upodobaniach i przyzwyczajeniach, wyglądający i zachowujący się nietypowo.'),
    (25294, 'Człowiek o dziwnych, zdaniem mówiącego, upodobaniach i przyzwyczajeniach, wyglądający i zachowujący się nietypowo.');

do $do$
declare c bigint;
begin
    -- an unseeded schema (CI, a spec's Testcontainers database) holds none of these senses
    select count(*) into c from public.sense where id in (select sense_id from v56_def);
    if c = 0 then return; end if;

    -- 13 definitions are still exactly the sentences the batch was drafted from, one row each
    select count(*) into c from v56_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;
    if c <> 13 then raise exception 'v56: % of the re-worded definitions are still the ruled-away sentences, expected all 13', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
          join v56_def d on d.sense_id = lt.owner_id
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
         group by 1 having count(*) > 1) x;
    if c <> 0 then raise exception 'v56: % senses hold the definition row more than once', c; end if;
    -- the kept and held senses do hold the sentence the sheet quoted
    select count(*) into c from v56_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 19 then raise exception 'v56: % kept or held definitions are not the sentences the sheet quoted, expected all', c; end if;
    -- a re-wording is only a repair if it does not repeat what a sibling sense of the same article says
    select count(*) into c from v56_def d join public.meaning m on m.sense_id = d.sense_id
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
      join public.meaning m2 on m2.sense_id = lt.owner_id and m2.entry_id = m.entry_id and m2.sense_id <> d.sense_id
      where lt.content = d.new_text;
    if c <> 0 then raise exception 'v56: % new definitions would repeat a wording a sibling sense of the same article already states', c; end if;
    -- and no two re-wordings in this batch are the same words for two senses of one article
    select count(*) into c from (
        select m.entry_id, d.new_text from v56_def d join public.meaning m on m.sense_id = d.sense_id
         group by 1, 2 having count(*) > 1) x;
    if c <> 0 then raise exception 'v56: % drafted definitions repeat each other inside one article', c; end if;
    -- checked while drafting: none of these drafts states anything the corpus already states somewhere
    -- else. If that stops being true the draft is no longer new information, and the migration says so.
    select count(*) into c from v56_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
           and lt.content = d.new_text and lt.owner_id <> d.sense_id;
    if c <> 0 then raise exception 'v56: % drafted definitions are already stated by another sense somewhere in the corpus', c; end if;
    raise notice 'v56: 13 definitions and 19 kept or held ones verified against live rows as the sheet records them';
end
$do$;

-- ---------------------------------------------------------------------------
-- 1. the state before, for the loudness block
-- ---------------------------------------------------------------------------
create temp table v56_state as
select (select count(*) from public.localized_text) as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition') as defs,
       (select count(*) from public.translation)    as rows_all,
       (select count(*) from public.example)        as examples,
       (select count(*) from public."quote")        as quotes,
       (select count(*) from public.sense)          as senses,
       (select count(*) from public.meaning)        as meanings,
       (select count(*) from public.kashubian_entry) as entries,
       (select count(*) from public.word_form)      as forms;

-- everything this batch does not touch, identified without using the definition text it re-writes,
-- so the same query means the same thing before and after
create temp table v56_text_untouched as
select lt.id, lt.owner_table, lt.owner_id, lt.field, lt.language, lt.content
  from public.localized_text lt
 where not (lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
            and lt.owner_id in (41069, 27415, 46771, 30374, 29837, 46724, 25231, 46721, 46719, 12523, 38259, 44679, 44680));

-- ---------------------------------------------------------------------------
-- 2. the definitions, matched by the sense and the exact sentence it states, never by row id
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_text
  from v56_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

-- ---------------------------------------------------------------------------
-- 3. loudness
-- ---------------------------------------------------------------------------
do $do$
declare c bigint;
begin
    if not exists (select 1 from public.sense where id in (select sense_id from v56_def)) then return; end if;

    -- a re-wording changes no counts and adds no text row
    select count(*) into c from public.localized_text;
    if c <> (select texts from v56_state) then raise exception 'v56: % text rows, expected % unchanged', c, (select texts from v56_state); end if;
    select count(*) into c from public.localized_text where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v56_state) then
        raise exception 'v56: % definition rows, expected % unchanged — a definition is re-worded, never removed', c, (select defs from v56_state);
    end if;
    select count(*) into c from public.translation;
    if c <> (select rows_all from v56_state) then raise exception 'v56: % answer rows, expected unchanged — this batch does not touch answers', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v56_state) then raise exception 'v56: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v56_state) then raise exception 'v56: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v56_state) then raise exception 'v56: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v56_state) then raise exception 'v56: % meaning rows, expected unchanged', c; end if;
    select count(*) into c from public.kashubian_entry;
    if c <> (select entries from v56_state) then raise exception 'v56: % entries, expected unchanged', c; end if;
    select count(*) into c from public.word_form;
    if c <> (select forms from v56_state) then raise exception 'v56: % word-form rows, expected unchanged', c; end if;

    -- every ruled definition now states what was ruled, and none of the ruled-away sentences is left
    select count(*) into c from v56_def d
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = d.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.new_text;
    if c <> 13 then raise exception 'v56: % of the definitions state the ruled wording, expected all', c; end if;
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
        and lt.owner_id in (select sense_id from v56_def) and lt.content in (select old_text from v56_def);
    if c <> 0 then raise exception 'v56: % definitions still state the ruled-away sentence', c; end if;
    -- the kept and held senses still state exactly the sentence the sheet quoted
    select count(*) into c from v56_hold k
      join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = k.sense_id
           and lt.field = 'definition' and lt.language = 'pl' and lt.content = k.text;
    if c <> 19 then raise exception 'v56: % kept or held definitions changed, expected none to', c; end if;
    -- what is still stated twice among the senses this batch read: exactly the 5 pairs the owner
    -- held for another class (zagrzôc 3724/44684, naklejka 29746/29747, dzywnisa 28862/28864,
    -- cëdôk 14758/25294, Léna 18259/18260). Their ruling is that no wording can separate them, so those
    -- groups stay open and recorded. A sixth would mean a re-wording did not land.
    select count(*) into c from (
        select lt.content from public.localized_text lt
         where lt.owner_table = 'sense' and lt.field = 'definition' and lt.language = 'pl'
           and lt.owner_id in (select sense_id from v56_def union select sense_id from v56_hold)
         group by 1 having count(distinct lt.owner_id) > 1) x;
    if c <> 5 then raise exception 'v56: % definition wordings are stated by two senses of the batch, expected exactly the 5 held pairs', c; end if;
    -- and every sense touched here still has exactly one definition
    select count(*) into c from (
        select s.id from public.sense s
          left join public.localized_text lt on lt.owner_table = 'sense' and lt.owner_id = s.id
               and lt.field = 'definition' and lt.language = 'pl'
         where s.id in (select sense_id from v56_def union select sense_id from v56_hold)
         group by 1 having count(lt.id) <> 1) x;
    if c <> 0 then raise exception 'v56: % senses do not state exactly one definition', c; end if;
    raise notice 'v56: 13 definitions re-worded as the sheet drafts them, 19 kept or held unchanged, nothing else moved';
end
$do$;
