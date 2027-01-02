-- One hundred forty-six senses of the seventh batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07g-same-definition.csv, applied under the owner's standing
-- instruction of 2027-01-02 (D53: “approve as presented, and not ask again, do job continuously automatically”)
-- — the first automatic batch of the class ruled in D43, taken in full from the disjoint-answer shape of the
-- class snapshot (dictionary/db/audit/same-definition-class-state-1.0.73.csv): ALL 149 eligible pairs of that
-- shape were drafted; 146 are applied here, 3 are held (46979 pùjczi/bazie kotki — both sides answer the same
-- referent in different number/forms, a merge question; 46792 laps — its answers mix a teenager with the
-- appendix, the labas 46436 shape, a split question; 46806 bezgrsdzô — the copy side answers only the bare
-- pronoun coś, the fragment-answer shape). The 12 disjoint pairs inside seven multi-sense groups (trios and a
-- quartet) are deliberately NOT in this file: they need per-group guards and follow as their own batch.
--
-- Forty-five rows are inverted — the shared text in fact states the newer sense, so the older one's text is
-- the copy (the sheet's finding_for_the_owner names the evidence for every row). Four rows clear two articles
-- at once: zôstój/pat 46988 (articles 22618 and 22619), doniczëzna 29842 (24867 and 36557 nidoczëzna),
-- pòpisywanié sã 47004 (29933 and 36944 zgrôwanié bòhatera), scyrz 47010 (12427 and 36794 szczirz).
--
-- Measured against this schema state (1.0.73) before writing and asserted by the guards below: the class is
-- 513 groups / 530 pairs; every target's text is shared with exactly one sibling inside each article that
-- claims it; no draft states any definition text that exists anywhere in the corpus, and no two drafts are
-- alike. After the repair the class is 363 groups / 380 pairs — measured on a scratch copy before this file
-- was written: 146 units remove 150 pairs and 150 groups (the four multi-article rows each clear a second
-- pair). No answer row, sentence, sense, meaning, entry or word form is touched, and no text row but these
-- 146 definition rows changes.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
create temp table v74_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v74_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (27930, $d74$Wyraz wyrażający zdziwienie lub podziw, okrzyk skierowany zwykle do większej liczby osób, używany, by zwrócić ich uwagę.$d74$, $d74$Wykrzyknik wyrażający zdziwienie lub podziw: o dziwo, jak nie dziwna rzecz.$d74$, 6241),
    (46515, $d74$w sposób pozbawiony godności, honoru; też: świadczący o takich cechach.$d74$, $d74$W sposób nieuczciwy; mówiąc nieprawdę, kręcąc.$d74$, 7043),
    (46911, $d74$Człowiek, któremu przepuszczono, darowano, nie karano za młodu.$d74$, $d74$Swawolnik, psotnik; ktoś skłonny do figlów, kłopotów i hulanek.$d74$, 7058),
    (46518, $d74$O porze przedpołudniowej ale nie porannej.$d74$, $d74$W późnym czasie; późno.$d74$, 7119),
    (46914, $d74$W sposób wykonywany wolno, z trudem, niezgrabnie.$d74$, $d74$W sposób powolny, ociężały; niespiesznie, bez energii.$d74$, 7121),
    (46915, $d74$O ruchu pozbawionym energii, polotu.$d74$, $d74$Powolność, niedostatek energii w ruchu; ociężałość.$d74$, 7123),
    (8179, $d74$Zdrobnienie od wiesc.$d74$, $d74$Pogłoska; to, co krąży między ludźmi jako niesprawdzona wiadomość.$d74$, 46535),
    (46542, $d74$Worek z gęstej tkaniny, który wypełnia się pierzem, aby zrobić poduszkę lub pierzynę.$d74$, $d74$Potocznie: wsypa; wydanie czyjejś tajemnicy, wpadka przy tym.$d74$, 8460),
    (8518, $d74$Zawierający zbyt dużo wody.$d74$, $d74$Wilgotny; zawierający wilgoć, lekko mokry.$d74$, 8516),
    (46545, $d74$Awanturnik, hałasownik.$d74$, $d74$Wrzawa, harmider, bójka; też potocznie: rupiecie, graty.$d74$, 8524),
    (46553, $d74$Ogół zjawisk towarzyszących niektórym silnie egzotermicznym reakcjom chemicznym, głównie spalaniu; też w znaczeniu przenośnym: szczególnie silne uczucie.$d74$, $d74$Płomień; żarząca się, świecąca część ognia.$d74$, 9199),
    (46743, $d74$Czerwone znamię na ciele, które się ma od urodzenia; malinka.$d74$, $d74$Żartobliwie: pocałunek anioła — jasna plamka na skórze noworodka.$d74$, 26893),
    (46565, $d74$Ludowy instrument muzyczny wydający niskie dźwięki, wyglądem i sposobem gry przypominający wiolonczelę.$d74$, $d74$Basy; niskie głosy, tony lub instrumenty basowe.$d74$, 10125),
    (46567, $d74$Właściwy dla oszusta.$d74$, $d74$Podstępny; działający skrycie, zdradziecko, na przekór.$d74$, 10190),
    (46951, $d74$Ktoś, kto lubi się bawić i robić żarty; hultaj, hulaka; lekkomyślny, niestały mężczyzna.$d74$, $d74$Klapa wentylacyjna, wietrznik; też: pączek z kremem; przenośnie, potocznie: człowiek lekki i próżny.$d74$, 10475),
    (46579, $d74$Zdrobnienie od tol.$d74$, $d74$Wulgarne: męski członek; przestarzałe: ozdobna kitka, frędzel.$d74$, 10883),
    (46582, $d74$Bufet w szynku lub w karczmie.$d74$, $d74$Szynkwas; kontuar w szynku lub karczmie, przy którym podaje się napoje.$d74$, 10918),
    (46587, $d74$W małej ilości; niewielkimi porcjami, co jakiś czas; w pewnym stopniu.$d74$, $d74$Powoli, stopniowo; z wolna, niespiesznie.$d74$, 11057),
    (42428, $d74$Potocznie: wypuszczony przez odbyt gaz trawienny (wytwarzany w jelitach).$d74$, $d74$Bąk, pryk; duża, kłująca muchówka; też: bąk — ptak btak.$d74$, 46833),
    (43124, $d74$Przysłówek od pizdrowati / pistrowati.$d74$, $d74$Wąsko; o ubraniu: zbyt ciasno.$d74$, 12019),
    (12143, $d74$Szczekanie głośno i zajadle albo kłócenie się, wymyślanie komuś; złośliwie, napastliwie krytykowanie.$d74$, $d74$Pyskowanie; odpowiadanie bezczelnie, zuchwałe odzywanie się.$d74$, 46963),
    (12209, $d74$Bez rozwagi, bez zastanowienia, nierozważnie, niebacznie.$d74$, $d74$W sposób lekki; z łatwością, nieciężko.$d74$, 46613),
    (46619, $d74$Zatykająca por w skórze ciemna grudka utworzona z wydzieliny gruczołów łojowych i obumarłych komórek naskórka.$d74$, $d74$Potocznie o zwierzętach, zwłaszcza o bydłe: wrzód, czyrak, ropień.$d74$, 12481),
    (12497, $d74$Inaczej ubranie.$d74$, $d74$Suknia odświętna, wieczorowa lub ślubna; wyjściowa, reprezentacyjna suknia damska.$d74$, 46622),
    (46625, $d74$Wydłużony przedmiot lub część przedmiotu o zaostrzonym, kłującym końcu.$d74$, $d74$Kolec, cierń; kłujący wyrostek rośliny lub zwierzęcia, też kostny.$d74$, 12570),
    (46968, $d74$Wąski pas zawiązywany w talii lub na biodrach; mały pas do łączenia, spinania, podtrzymywania czegoś.$d74$, $d74$Przepaska, podwiązka; kawałek materiału zawiązywany dla podtrzymania lub zasłonięcia.$d74$, 12687),
    (46632, $d74$Zdrobnienie od stôrniew.$d74$, $d74$Forma żeńska: młoda; też: panna młoda, oblubienica.$d74$, 12746),
    (46633, $d74$Ktoś, kto płata figle, psoty.$d74$, $d74$Figlarka; dziewczyna lub kobieta skora do żartów i psot.$d74$, 12752),
    (46808, $d74$To, czym się ktoś opasuje. (SJP)$d74$, $d74$Przepaska; przepaska zawiązywana lub zakładana na głowę, oczy, biodra.$d74$, 38251),
    (46637, $d74$Człowiek dorosły postępujący nierozsądnie.$d74$, $d74$Dzieciak, bachor; dziecko (potocznie).$d74$, 12973),
    (46639, $d74$Koszenie zboża, kopanie warzyw, zrywanie owoców itp. i zwożenie z pola, z ogrodu.$d74$, $d74$Sprzęt; urządzenia, aparatura; też: sprzęt komputerowy lub gospodarstwa domowego.$d74$, 12988),
    (46640, $d74$Z ekkością, miękkością; sprawnie, zdecydowanie.$d74$, $d74$Energetycznie; z zapałem, stanowczo, krzepko.$d74$, 12999),
    (46973, $d74$Głęboko, z trudem odetchnąć przez nos, wydając charakterystyczny odgłos.$d74$, $d74$Szum, szmer, szelest; też: zamieszanie, narobienie wokół siebie rozgłosu.$d74$, 13393),
    (46654, $d74$Grupa etnograficzna pochodzenia kaszubskiego, mieszkańcy północno-środkowej części Borów Tucholskich. Główne miejsca zamieszkania Borowiaków to okolice Czarnej Wody, Osiecznej, Osówka, Szlachty i Śliwic.$d74$, $d74$Nazwisko: Borowiak — męskie lub żeńskie.$d74$, 13542),
    (46656, $d74$Nóż z rękojeścią po obu końcach; narzędzie stolarskie służące do wyrównywania i wygładzania powierzchni drewnianych.$d74$, $d74$Strugacz; ten, kto struga lub rzeźbi w drewnie.$d74$, 13643),
    (46675, $d74$Konkurencja w różnych dyscyplinach sportu polegająca na pokonywaniu odległości przez odbicie się od czegoś i oderwanie się od tego: np. skok o tyczce, w dal, wzwyż, trójskok.$d74$, $d74$W dal; w daleką przestrzeń, w oddalonym kierunku.$d74$, 18363),
    (47010, $d74$Pogardliwie o psie.$d74$, $d74$Psisko; duży, wielki pies (zwiększająco).$d74$, 37109),
    (46761, $d74$W sposób świadczący o wiedzy, doświadczeniu, ale też ostrożności i czujności wynikających z umiejętności przewidywania, które pozwalają na radzenie sobie w różnych sytuacjach.$d74$, $d74$Przezornie, ostrożnie; przewidując trudności i zabezpieczając się z wyprzedzeniem.$d74$, 28517),
    (46670, $d74$Duża butelka - naczynie.$d74$, $d74$Potoczne: butelka, zwłaszcza z napojem alkoholowym; flaszka.$d74$, 15448),
    (30775, $d74$Zaskakująca wiadomość lub niezwykłe wydarzenie budzące powszechne zainteresowanie; też: wrażenie wywołane taką wiadomością lub takim wydarzeniem.$d74$, $d74$Echo, odgłos odbity; też: oddźwięk, czyjś oddźwięk i rezonans.$d74$, 46780),
    (46786, $d74$Przysłówek wyrażający dzianie się czegoś lub znajdowanie się w pewnej odległości od podmiotu, który to mija, przechodzi w pobliżu, jakby nie zwracając na to większej uwagi.$d74$, $d74$Obok, koło; w pobliżu czegoś, przy czymś.$d74$, 33452),
    (15975, $d74$Trzęsienie.$d74$, $d74$Drgawka, konwulsja; gwałtowne, mimowolne skurcze ciała.$d74$, 46671),
    (26866, $d74$Korzystnie wpływający na zdrowie.$d74$, $d74$Smaczny; dobry w smaku.$d74$, 29931),
    (46672, $d74$Otwór wejściowy do budynku lub jakiegoś wnętrza (w tym podwórza), wyposażony w ruchome zamknięcie;  ruchome zamknięcie otworu wejściowego do budynku lub jakiegoś wnętrza.$d74$, $d74$Drzwi; skrzydło lub skrzydła zamykające wejście do wnętrza, izby, pomieszczenia.$d74$, 16609),
    (32596, $d74$Trafność lub prawdziwość jakiegoś poglądu lub postępowania.$d74$, $d74$Prawda; to, co jest prawdziwe: mówić prawdę, w rzeczy samej.$d74$, 47001),
    (26599, $d74$Informacja na temat jakiejś osoby lub rzeczy, przekazywana komuś, kto nie uczestniczył w opisywanych zdarzeniach.$d74$, $d74$Pogłoska, plotka; to, co o kimś krąży między ludźmi.$d74$, 46737),
    (46674, $d74$Taki, który ma za mało ciała (w porównaniu z normą) i wygląda przez to niezdrowo i nieładnie; nadmiernie szczupły.$d74$, $d74$Fit; w dobrej formie, zdrowy (potocznie).$d74$, 17893),
    (46987, $d74$O gruncie, glebie itp.: wydający liche plony; też odznaczający się brakiem urodzaju czy zasobów, biedny, nędzny.$d74$, $d74$Ubogi, niezasobny; biedny, mizerny, o braku zasobów czy nieurodzajnym roku.$d74$, 24910),
    (23483, $d74$Przenośnie osoba bezgranicznie podziwiana i naśladowana; bożyszcze.$d74$, $d74$Gwiazda; sławny artysta lub artystka, celebryta.$d74$, 46718),
    (46676, $d74$Technika sterowania poglądami i zachowaniami ludzi polegająca na celowym, natarczywym, połączonym z manipulacją oddziaływaniu na zbiorowość.$d74$, $d74$Kłamliwa propaganda; nagłaśnianie nieprawd, zwłaszcza w celach politycznych.$d74$, 18925),
    (19227, $d74$Osoba poprzednio mieszkająca w danym miejscu. W kontekście rodziny - przodek.$d74$, $d74$Poprzednik; ktoś, kto mieszkał lub był przed kimś w danym miejscu.$d74$, 46678),
    (19378, $d74$Tekst pisany, dzieło sztuki itp., będące źródłem wiedzy o przeszłości; też: taka informacja zawarta w czymś lub przekazywana ustnie z pokolenia na pokolenie.$d74$, $d74$Przekaz: wiadomość, poselstwo, to, co się komuś przekazuje; też: pocztowy przekaz pieniężny.$d74$, 46978),
    (46685, $d74$Mający ciemniejszą barwę od pierwotnej lub zwykłej lub o świetle: mniej intensywny.$d74$, $d74$Zacieniony; znajdujący się w cieniu lub rzucający cień.$d74$, 19948),
    (20062, $d74$Zrównoważony, opanowany sposób bycia, zachowania się.$d74$, $d74$Patos; podniosłość, afektowana wzniosłość wypowiedzi lub zachowania.$d74$, 46687),
    (46690, $d74$Osoba mająca z kimś wspólnego przodka.$d74$, $d74$Kuzyn; syn stryja, ciotki lub wuja; krewny pierwszego stopnia bocznego.$d74$, 20127),
    (20481, $d74$Przednia strona czegoś.$d74$, $d74$Przodek; ktoś z wcześniejszego pokolenia rodziny; ten, kto był przed kimś.$d74$, 46692),
    (46734, $d74$Sensacyjne wydarzenie bulwersujące wielu ludzi (np. afera obyczajowa)$d74$, $d74$Awantura, bójka, głośna kłótnia.$d74$, 26400),
    (46693, $d74$Nieco tępy. Trochę słabszy.$d74$, $d74$Przytępy; nieco tępy, mało przenikliwy; tępawy w rozumie.$d74$, 20717),
    (46694, $d74$W sposób tępy, słaby.$d74$, $d74$Tępo, niezgrabnie; z brakiem przenikliwości.$d74$, 20718),
    (46750, $d74$Lekarz lub pielęgniarz specjalizujący się w problematyce związanej z ciążą, porodem i połogiem$d74$, $d74$Położny; przymiotnik: dotyczący położnictwa, porodu i opieki nad matką.$d74$, 27656),
    (27743, $d74$Stop miedzi, niklu i cynku, przypominający barwą srebro; mosiądz wysokoniklowy, nowe srebro.$d74$, $d74$Alpaka; południowoamerykańskie zwierzę z wielbłądowatych, hodowane dla wełny.$d74$, 46754),
    (46756, $d74$Potocznie: propagowanie chaosu i braku dyscypliny w życiu publicznym; bezład, rozprzężenie, dezorganizacja.$d74$, $d74$Anarchizm; kierunek i postawa odrzucająca władzę i nakaz, głosząca samorządność bez państwa.$d74$, 27968),
    (21237, $d74$Włączenie w 1938 roku terytorium Austrii do III Rzeszy, dokonane przez III Rzeszę z pogwałceniem ustaleń traktatu wersalskiego.$d74$, $d74$Aneksja; włączenie czyjegoś terytorium w skład innego państwa.$d74$, 46697),
    (21364, $d74$Niedługo.$d74$, $d74$Prawie, zaledwie; z małym brakiem do czegoś.$d74$, 46699),
    (21492, $d74$Zapoczątkowany w  działanie.$d74$, $d74$Puszczony, wypuszczony; zwolniony, uwolniony.$d74$, 46700),
    (46778, $d74$Dbałość o kogoś, o coś lub zabieganie o coś.$d74$, $d74$Troska, zatroskanie; martwienie się o kogoś lub o coś.$d74$, 30629),
    (46701, $d74$Wszystkie osoby należące do danej wspólnoty lub zamieszkujące określone terytorium.$d74$, $d74$Wszyscy, wszystkie osoby; każdy.$d74$, 21693),
    (21994, $d74$Odbywanie długiej drogi, zwykle pieszo, połączone z odwiedzaniem wielu miejsc.$d74$, $d74$Wędrowanie; odbywanie wędrówek, zwłaszcza pieszych, chodzenie tu i ówdzie.$d74$, 6146),
    (21993, $d74$Przenoszenie się z miejsca na miejsce ludzi lub zwierząt.$d74$, $d74$Wędrowanie pieszo, włóczęga; błąkanie się tu i ówdzie.$d74$, 46703),
    (46705, $d74$To co jest nieużyteczne, gdyż z jakiejś przyczyny nie działa.$d74$, $d74$Zepsuty; niesprawny (o urządzeniu), zgniły (o jedzeniu); też: zdemoralizowany.$d74$, 21999),
    (46706, $d74$Ostatnie dziecko w rodzinie, któremu zazwyczaj poświęca się najwięcej uwagi.$d74$, $d74$Pupilek, ulubieniec; ten, kogo się szczególnie lubi, także w szkole; też: pupil domowy.$d74$, 22370),
    (22501, $d74$Tak jak o zachmurzonym, posępnym, szarym, smutnym niebie.$d74$, $d74$Mgliście, niewyraźnie; jak przez mgłę.$d74$, 46707),
    (22685, $d74$Potocznie: dorastający kilkunastoletni chłopiec.$d74$, $d74$Młodzieniec; młody mężczyzna, młodzik (książkowo).$d74$, 46983),
    (46708, $d74$O cechach, zjawiskach, zwłaszcza o formach wyrazowych: wymienny, współwystępujący.$d74$, $d74$Równoważny; mający tę samą wartość lub znaczenie; equivalens.$d74$, 22696),
    (46709, $d74$Związany z pacierzem, modlitwą codzienną.$d74$, $d74$Pacierzowy; dotyczący kręgów lub kręgosłupa.$d74$, 22704),
    (46710, $d74$Związany z modlitwą lub zbiorem modlitw odmawianych przez chrześcijan.$d74$, $d74$Pacierzowy; dotyczący kręgów, kręgosłupa lub rdzenia kręgowego.$d74$, 22705),
    (22983, $d74$Umowa. Porozumienie kończące spór, osiągane wskutek wzajemnych lub jednostronnych ustępstw.$d74$, $d74$Pakt; uroczysta umowa międzypaństwowa lub między stronami.$d74$, 46711),
    (22984, $d74$Uzgodnienie z kimś  czegoś ostatecznie.$d74$, $d74$Pakt; umowa między stronami, porozumienie zapisane.$d74$, 46712),
    (23012, $d74$Przygotowanie produktu do spożycia przez poddanie go działaniu mocno rozgrzanego tłuszczu.$d74$, $d74$Przypalanie, przypiekanie; przypalenie się potrawy.$d74$, 46713),
    (46714, $d74$Taki, który jest: będący przebojem muzycznym, cieszący się ogromną popularnością albo idący przebojem, odważny też przełomowy, łamiący utarte kanony.$d74$, $d74$Wytrwały; dążący uparcie do celu, nieustępliwy w działaniu.$d74$, 23024),
    (23306, $d74$Mieszkaniec Lini w powiecie wejherowskim.$d74$, $d74$Nazwisko: Liniak.$d74$, 46715),
    (46716, $d74$Człowiek przesadnie, często w sposób bezkrytyczny, bezpodstawnie, wychwalający kogoś lub coś.$d74$, $d74$Gloryfikator; ten, kto gloryfikuje i wyolbrzymia czyjeś zasługi.$d74$, 23355),
    (46825, $d74$W sposób sprawiający mówiącemu ogromną przyjemność.$d74$, $d74$Cudownie, przednie; w sposób wspaniały, osobliwie przyjemny.$d74$, 41695),
    (38528, $d74$Stan odznaczający się brakiem porządku i nieprzestrzeganiem reguł.$d74$, $d74$Chaos; całkowity nieporządek, bezład, mieszanina.$d74$, 38527),
    (46722, $d74$stanowiący czyjąś osobistą własność; niepodlegający państwu ani żadnym instytucjom publicznym; też dotyczący czyichś spraw osobistych i rodzinnych.$d74$, $d74$Własny; należący do osoby lub dotyczący jej osobiście: na własne oczy.$d74$, 24756),
    (46723, $d74$Naczynie do cukru; mała cukiernica.$d74$, $d74$Cukierniczka; kobieta wyrabiająca lub sprzedająca słodycze.$d74$, 25302),
    (46726, $d74$Czynność znęcania się do śmierci nad kimś fizycznie lub psychicznie.$d74$, $d74$Pastwienie się, znęcanie; męczenie i dręczenie kogoś.$d74$, 25335),
    (46727, $d74$Niewykazujący chęci działania ani inicjatywy. Idący na ustępstwa.$d74$, $d74$Ustępliwy; uległy, skłonny do kompromisów i odpuszczania.$d74$, 25346),
    (46729, $d74$Człowiek piszący paszkwile, wyśmiewający kogoś lub coś, wyśmiewający się z kogoś lub czegoś.$d74$, $d74$Wyśmiewca; ten, kto wyśmiewa innych, kpi z ludzi i rzeczy.$d74$, 25582),
    (46730, $d74$Człowiek piszący paszkwile, wyśmiewający kogoś lub coś albo wyśmiewający się z kogoś lub czegoś.$d74$, $d74$Naśmiewca; ten, kto kpi i naśmiewa się ze wszystkiego i ze wszystkich.$d74$, 25583),
    (46731, $d74$Układający paszkwile, człowiek kpiący sobie z czegoś z kogoś.$d74$, $d74$Prześmiewca, szyderca; ten, kto kpi z ludzi i rzeczy, złośliwie wyśmiewa.$d74$, 25584),
    (46732, $d74$Człowiek tworzący paszkwile, kpiący z innych lun z czegoś.$d74$, $d74$Prześmiewca, kpiarz; człowiek kpiący z innych ludzi.$d74$, 25585),
    (46988, $d74$Ciężkie położenie, bezruch w działaniu. Sytuacja bez dobrego rozwiązania.$d74$, $d74$Zastój; bezruch w rozwoju, przestój, stagnacja; też w gospodarce i medycynie.$d74$, 25610),
    (26087, $d74$Taki, który ospycha, wzbudza strach,$d74$, $d74$Niemiły, nieżyczliwy w obejściu; przykry.$d74$, 46989),
    (26499, $d74$To co wypełnia, zajmuje jakąś przestrzeń.$d74$, $d74$Pełność, kompletność; stan tego, co pełne.$d74$, 46735),
    (26660, $d74$Powód zmyślony, by gdzieś się wprosić.$d74$, $d74$Pozór; to, co tylko tak wygląda: na pozór, pozory mylą.$d74$, 46738),
    (46741, $d74$W sposób, w kierunku przeciwnym odwrotnym.$d74$, $d74$W poprzek, poprzecznie; w kierunku przecinającym coś.$d74$, 26852),
    (26976, $d74$Twierdzenie uznawane bezkrytycznie za prawdziwe, z pominięciem dochodzenia co do jego zgodności z doświadczeniem, przyjmowane jedynie na mocy autorytetu osoby, która je wygłasza.$d74$, $d74$Aksjomat; założenie przyjmowane bez dowodu jako punkt wyjścia rozumowania.$d74$, 46744),
    (46745, $d74$To, co nie zostało zjedzone podczas posiłku (resztki jedzenia); przede wszystkim to, co jest niesmaczne lub niejadalne dla człowieka: kości (odpady), skóry, tłuszcz z pokarmów zwierzęcych, trudne do pogryzienia/strawienia pozostałości pokarmów roślinnych.$d74$, $d74$Resztki, okrawki po posiłku; to, co zostało z jedzenia.$d74$, 27027),
    (46991, $d74$Ornithopus sativus - roślina jednoroczna z rodziny bobowatych, cenna roślina pastewna wykorzystywana do produkcji paszy i zielonki, także jako nawóz zielony (jest znakomitą fitosanitarną rośliną poplonową, zasilającą glebę w azot) i na nasiona; dobrze się udaje na glebach lekkich, z małą zawartością wapnia; roślina miododajna.$d74$, $d74$Żeńskie: uprawna — o ziemi, glebie: nadająca się pod uprawę.$d74$, 27474),
    (27581, $d74$To, co nas otacza, w czym żyjemy, co widzimy na jawie, świat wokół nas.$d74$, $d74$Realia; realne warunki i stan rzeczy, faktycznie istniejący stan życia.$d74$, 46749),
    (27588, $d74$Dokładnie tak, jak komuś pasuje lub tak, jak to powinno być.$d74$, $d74$Oczywiście, naturalnie; jak najbardziej, to jasne.$d74$, 46993),
    (46751, $d74$Człowiek mający poglądy zdecydowanie różne od ludzi ze swojego otoczenia; nieskłonny do zgadzania się z innymi dla tzw. świętego spokoju.$d74$, $d74$Samotnik, odludek; człowiek stroniący od ludzi i ich spraw.$d74$, 27697),
    (46752, $d74$Odbiegający od tego, co jest powszechnie znane lub przyjęte; wyróżniający się czymś nietypowym, niezwykłym.$d74$, $d74$Osobliwy, dziwny; wzbudzający zdziwienie czymś nienormalnym.$d74$, 27701),
    (46759, $d74$Ludzie, zwierzęta, wszystko, co żyje. [za Sychtą].$d74$, $d74$Świat; wszystko, co istnieje i żyje; otaczająca rzeczywistość.$d74$, 28038),
    (29842, $d74$Coś, co zdaniem mówiącego jest bardzo niskiej jakości lub w ogóle do niczego się nie nadaje, jest bezwartościowe; barachło.$d74$, $d74$Bezużyteczna, nic niewarta rzecz; rupieć, grat.$d74$, 28607),
    (46762, $d74$Kobieta, która świadczy płatne usługi seksualne. Określenie pracownica seksualna jest neutralne, niedeprecjonujące, a definicja Sychty brzmi: kobieta lekkich obyczajów (eufemistycznie o prostytutce), może zatem słowo pùta też jest neutralne.$d74$, $d74$Prostitutka, kobieta lekka; określenie mniej neutralne niż pracownica seksualna.$d74$, 28612),
    (28650, $d74$Książkowo: ogół cech typowych dla kultury polskiej.$d74$, $d74$Polonizm; element polszczyzny w innym języku: polski wyraz, znaczenie lub kalka.$d74$, 46763),
    (38301, $d74$Pociąg pośpieszny lub inny szybki środek lokomocji.$d74$, $d74$Kurier; szybki posłaniec, roznosiciel przesyłek; dawniej: pospieszny goniec.$d74$, 46809),
    (46769, $d74$Wcześniejszy lub taki, który bezpośrednio poprzedza.$d74$, $d74$Zeszły, miniony; bezpośrednio poprzedzający: zeszły tydzień, rok.$d74$, 29789),
    (29795, $d74$Dawniej: wykonywanie pracy służącego w czyimś domu, gospodarstwie itp. za wynagrodzeniem; też: osoby wykonujące takie prace.$d74$, $d74$Służący, służąca; osoba najęta do pracy w czyimś domu (dawne).$d74$, 46996),
    (46770, $d74$Wnęka (schowek) w piecu kaflowym, na środku jego wysokości, zamykana metalowymi drzwiczkami, do której można było włożyć posiłek, by zachowywał ciepłotę, oczywiście wtedy, gdy piec był gorący.$d74$, $d74$Framuga, nisza; wnęka okienna lub drzwiowa, ościeżnica.$d74$, 29875),
    (46777, $d74$Rybacy mieszkający nad morzem, zwłaszcza ci z Mierzei Helskiej, którzy wszystkich nieżyjących nad samym brzegiem morza nazywają Krajewianie, Krajewcowie, w zamian tamci nazywają ich Mòrzanie, Rëbôcë. [na podstawie Sychta III, 114]$d74$, $d74$Rybacy; podgrupa Kaszubów nadmorskich rybaków; tak nazywają ich Morzanie.$d74$, 30490),
    (46781, $d74$Rzeczownik odsłowny od sztelowac sã.$d74$, $d74$Udawanie, udawanie się; pozory, robienie z siebie kogoś innego.$d74$, 30824),
    (46789, $d74$Obszar wyróżniony ze względu na pewne cechy charakterystyczne i stanowiący pewną całość.$d74$, $d74$Strona, część; okolica, gdzieś: z drugiej strony.$d74$, 34468),
    (46783, $d74$Twórcza myśl zawierająca projekt działania, rozwiązania czegoś. To, co ktoś zamierza zrobić.$d74$, $d74$Zamiar, zamierzenie; to, co ktoś ma zamiar zrobić; plan działania.$d74$, 32527),
    (47002, $d74$Taki, który zgadza się na coś wskutek czyichś próśb, nalegań, podporządkowany komuś lub czemuś.$d74$, $d74$Uległy, poddający się; posłuszny, pokorny.$d74$, 32926),
    (32927, $d74$Forma przymiotnikowa od czasownika: naciągać, prostować. Taki, który nie posiada zagięć, jest sztywny, wyprostowany.$d74$, $d74$Naciągnięty, naciągnięty do napięcia; o mięśniach: nadwyrężony.$d74$, 46785),
    (46787, $d74$Nędzność, lichość, albo bladość, wychudłość.$d74$, $d74$Słabość; też: słabość, pociąganie do kogoś lub czegoś.$d74$, 34273),
    (35073, $d74$W sposób właściwy dla kogoś, kto uważa, że ma podstawy, by czuć się lepszym od innych, czymś się chwalić i być z czegoś szczególnie zadowolony.$d74$, $d74$Wyniośle, z góry; z nadętością, z poczuciem wyższości.$d74$, 46791),
    (47004, $d74$Pejoratywnie: sposób zachowania dowodzący, że ktoś uważa się za osobę ważniejszą i lepszą od innych, pozowanie na kogoś, kim się nie jest, a chciałoby się być.$d74$, $d74$Bufonada, kuglarstwo; głupkowate popisy i wygłupy na pokaz.$d74$, 35162),
    (47005, $d74$Staranie,  aby  doprowadzić jakąś sprawę do końca albo uzyskać coś dla siebie lub dla kogoś.$d74$, $d74$Uzyskiwanie, zdobywanie; zdobywanie, osiąganie czegoś.$d74$, 35187),
    (35338, $d74$Oszukiwanie w niezbyt ważnych sprawach.$d74$, $d74$Handel, kupczenie; też: nielegalny handel, kupczenie na boku.$d74$, 46793),
    (35495, $d74$Mężczyzna lub chłopiec droczący się (Sychta).$d74$, $d74$Chudy, nikły chłopak lub mężczyzna; mizerny człowieczyna.$d74$, 46795),
    (46796, $d74$Taki, który budzi niechęć lub wstręt; który bardzo się nie podoba mówiącemu.$d74$, $d74$Okropny, straszny; w najwyższym stopniu nieprzyjemny.$d74$, 35500),
    (35843, $d74$Ten, który nic nie ma lub ma mało.$d74$, $d74$Nagi, nieokryty; goły.$d74$, 46798),
    (46801, $d74$Gracz w dawniejszej kaszubskiej grze o nazwie "krąg z pola" (krąg z môla) albo "turlanie kręgu, dysku" (kùlanié krãga), gdzie jeden zespół  puszczał drewniany krąg, a drugi starał się go zatrzymać za pomocą krótkiego kija.$d74$, $d74$Kręgielnik; pracownik kręgli, układający kręgle.$d74$, 37223),
    (46802, $d74$Uczestnik dawnej kaszubskiej gry zwanej krąg z môla albo kùlanié krãga.$d74$, $d74$Kręgielnik; osoba zatrudniona w kręgli, nastawiająca kręgle.$d74$, 37244),
    (46803, $d74$Uczestniczka dawnej kaszubskiej gry zwanej krąg z môla albo kùlanié krãga.$d74$, $d74$Kręgielniczka; kobieta pracująca w kręgli.$d74$, 37247),
    (37508, $d74$W sposób senny, jak we śnie, zbyt wolno.$d74$, $d74$Opieszale, leniwie; niesprawnie, zbyt wolno.$d74$, 46805),
    (38026, $d74$W biologii: kojarzenie płciowe dwóch genetycznie różnych organizmów, np. ras, odmian, gat., rodzajów lub też form różniących się tylko jednym lub kilkoma genami. (encyklopedia PWN)$d74$, $d74$Hybrydyzacja; tworzenie mieszańców, mieszanie cech dziedzicznych organizmów.$d74$, 46807),
    (38874, $d74$Objaw czy zapowiedź wystąpienia czegoś.$d74$, $d74$Sygnał; znak dźwiękowy, świetlny lub radiowy; też: sygnał do startu, znak gotowości.$d74$, 46811),
    (38981, $d74$Taki (taka, takie), który dobrze znosi trud sytuacji, w której się znajduje.$d74$, $d74$Dzielna; liczba dzielona (matematyka).$d74$, 47012),
    (46816, $d74$Mustela nivalis - najmniejszy przedstawiciel rodziny łasicowatych (dawniej: kunowatych), niewielkie ciało (do 30 cm długości) pozwala łasicom polować na swe ofiary, którymi są głównie myszy i norniki; zwierzę zjada też jaja i drobne ptaki. (lasy.gov.pl)$d74$, $d74$Łaska; przychylność, życzliwość, względy; też kościelnie: łaska Boża.$d74$, 40181),
    (46840, $d74$Krzywizna półkolista.$d74$, $d74$Zakręt, skręt; miejsce, gdzie droga lub rzeka skręca, ostrý zakręt.$d74$, 44112),
    (46820, $d74$Osoba, którą mówiący z racji jej młodego wieku traktuje lekceważąco i / lub uważa za niegodną zaufania.$d74$, $d74$Podlotek; dziewczynka wchodząca w wiek nastoletni (archaizujące).$d74$, 40668),
    (46822, $d74$Asterosteus aculeatus – gatunek ryby z rodziny ciernikowatych (Gasterosteidae); tworzy dwie formy: słodko- i słonowodną; w Morzu Bałtyckim występuje przy ujściu rzek do morza, w wodach słodkich zamieszkuje przy brzegu, na płyciznach, w zakolach rzek. [słowo używane w Wejherowskiem]$d74$, $d74$Czart, diabeł; duch zły, szatan, bis.$d74$, 41233),
    (46823, $d74$Krótki tekst do przepisania, przeczytania, uzupełnienia itd. służący jako zadanie szkolne; też: (zwykle w liczbie mnogiej) podręcznik zawierający takie teksty.$d74$, $d74$Ćwiczenie; zadanie lub czynność służąca nabyciu albo utrwaleniu umiejętności.$d74$, 41526),
    (46824, $d74$Zwykle w liczbie mnogiej: zajęcia uniwersyteckie wymagające aktywnego udziału studentów (niebędące wykładem)$d74$, $d74$Ćwiczenie; pojedyncze zadanie utrwalające umiejętność.$d74$, 41527),
    (42209, $d74$Osoba, która zachowuje się nieobliczalnie i sprawia wrażenie niezrównoważonej.$d74$, $d74$Maniak; zapaleniec namiętnie oddający się czemuś.$d74$, 46831),
    (46836, $d74$Pouczenie dotyczące postępowania.$d74$, $d74$Wskazanie; medycznie: wskazanie do zabiegu; też: odczyt przyrządu, wskazówka.$d74$, 42856),
    (43984, $d74$Pozbawiony dostatecznego doświadczenia i umiejętności obiektywnej oceny sytuacji; też: niepotrafiący dbać o własne sprawy.$d74$, $d74$Niemądry, nierozsądny; głupi, nierozumny.$d74$, 46838),
    (46841, $d74$Coś złego, co może się komuś przydarzyć, i wywołać jego cierpienie.$d74$, $d74$Szkoda, krzywda; też wykrzyknik: szkoda!, jaka szkoda!$d74$, 44385),
    (46842, $d74$Najwyżej położona część czegoś w kształcie przypominającym wierzchołka trójkąta; też: wierzchołek trójkąta.$d74$, $d74$Ostrze, krawędź tnąca; też: szpic, czubek.$d74$, 44589),
    (45582, $d74$Uwaga na jakiś temat, którą można się podzielić z inną osobą.$d74$, $d74$Obserwacja, obserwowanie; baczenie, śledzenie czegoś.$d74$, 46846),
    (46381, $d74$Figura w szachach (tych bierek jest najwięcej, po 8 dla każdego gracza), porusza się wyłącznie do przodu, o jedno pole (oprócz pierwszego ruchu, gdy ma możliwość wykonania podwójnego kroku), a bije figury przeciwnika po przekątnej. Ma zdolność transformacji, gdy dotrze do ostatniej linii szachownicy, gracz może zamienić go na dowolną inną figurę (najczęściej hetmana). (na podst. szachomania.pl)$d74$, $d74$Pion; linia pionowa, odważnica; też: komórka organizacyjna, dział.$d74$, 46847);

create temp table v74_here as
select count(distinct d.sense_id) as listed_here from v74_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v74_state as
select (select count(*) from public.localized_text)   as texts,
       (select count(*) from public.sense)            as senses,
       (select count(*) from public.meaning)          as meanings,
       (select count(*) from public.translation)      as answers,
       (select count(*) from public.example)          as examples,
       (select count(*) from public.quote)            as quotes;

-- the class, counted the way the audit counts it (the v67…v73 function)
create function v74_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: the defect is really there, and the drafts are really new
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    select count(*) into c from v74_senses;
    if c <> 146 then raise exception 'v74: % senses listed, expected 146', c; end if;

    if (select listed_here from v74_here) = 0 then
        raise notice 'v74: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v74_here) <> 146 then
        raise exception 'v74: only % of the 146 senses are here — the corpus is not the one the class snapshot measured',
            (select listed_here from v74_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v74_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v74: % senses do not state the text the sheet read', c; end if;

    -- the sibling named by the sheet shares it...
    select count(*) into c from v74_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v74: % sibling senses do not share the text — this is not the pair that was measured', c; end if;

    -- ...and inside EVERY article that claims the target, exactly one other sense shares it
    select count(*) into c from v74_senses d
      where exists (
        select 1 from public.meaning m
         where m.sense_id = d.sense_id
           and (select count(distinct m3.sense_id)
                  from public.meaning m3
                  join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                       and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
                 where m3.entry_id = m.entry_id and m3.sense_id <> d.sense_id) <> 1);
    if c <> 0 then raise exception 'v74: % of the targets are not in the strict pairs the snapshot measured', c; end if;

    -- no draft is a text that already exists anywhere, and no two drafts are alike
    select count(*) into c from v74_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v74: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from (select new_definition_pl from v74_senses group by 1 having count(*) > 1) dup;
    if c <> 0 then raise exception 'v74: % draft texts repeat inside this batch', c; end if;

    -- the class and the counts as measured
    select groups, pairs into g, p from v74_class();
    if g <> 513 or p <> 530 then raise exception 'v74: class is % groups / % pairs, expected 513 / 530', g, p; end if;
    if (select texts from v74_state) <> 121233 or (select senses from v74_state) <> 44053
       or (select meanings from v74_state) <> 46280 or (select answers from v74_state) <> 184549 then
        raise exception 'v74: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v74_state), (select senses from v74_state),
            (select meanings from v74_state), (select answers from v74_state);
    end if;
    raise notice 'v74: 150 pairs measured as ruled (146 units, four claimed under two articles each); class at 513 groups / 530 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording: each text is replaced only where the measured old text stands
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v74_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 3. after: every pair is worded apart, the siblings kept their text, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v74_here) = 0 then
        raise notice 'v74: unseeded schema — nothing was re-worded, guards stand down';
        return;
    end if;

    select count(*) into c from v74_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v74: % senses do not state their measured new text', c; end if;
    select count(*) into c from v74_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v74: % senses still state the copied text', c; end if;
    select count(*) into c from v74_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v74: % siblings lost the text they own', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v74_state) then
        raise exception 'v74: % text rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v74_state) then raise exception 'v74: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v74_state) then raise exception 'v74: % meaning rows, unchanged expected', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v74_state) then raise exception 'v74: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v74_state) then raise exception 'v74: % example rows, unchanged expected', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v74_state) then raise exception 'v74: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v74_class();
    if g <> 363 or p <> 380 then
        raise exception 'v74: class is % groups / % pairs, expected 363 / 380', g, p;
    end if;
    raise notice 'v74: applied and verified: 146 senses worded from their own answers, 150 pairs (four multi-article) and 150 groups gone, 146 siblings byte-untouched, class 363 groups / 380 pairs, all counts unchanged';
end
$do$;
