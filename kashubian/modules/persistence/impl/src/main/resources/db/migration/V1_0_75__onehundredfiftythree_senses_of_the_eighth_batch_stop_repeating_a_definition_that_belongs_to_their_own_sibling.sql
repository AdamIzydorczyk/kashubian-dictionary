-- One hundred fifty-three senses of the eighth batch stop repeating a definition that belongs to their own sibling.
-- Sheet: dictionary/db/audit/rewording-batch-07h-same-definition.csv, applied under the owner's standing
-- instruction of 2027-01-02 (D53: “approve as presented, and not ask again, do job continuously automatically”)
-- — the second automatic batch, taken in full from the function-word-overlap shape of the class snapshot
-- (dictionary/db/audit/same-definition-class-state-1.0.74.csv): ALL 167 eligible pairs of that shape were
-- drafted (the five pairs inside the seven multi-member groups stay deferred to the group-wise batch);
-- 153 units are applied here, 6 are held with reasons: 3836 sypie śniegiem and 46899 zôdzórka and 10937 the
-- reflexive się and 35722 mëslã ò tobie — the copy side answers only a case/pronoun fragment (the fragment-
-- answer shape, one of the owner's pending questions); 9156 òdwabic — its answer rows contradict themselves
-- on both sides (odstręczać AND przywabić), a decision pair; 20118/46688 Cis — the shared text (the note
-- cis) states neither sense (a yew tree, a surname), a data question. For every applied pair the shared
-- answer token was checked to be an incidental gloss-grammar word (to, się, of, in, the, und, adj, …), never
-- part of the Polish definition text.
--
-- Fifty-three rows are inverted — the shared text in fact states the newer sense, so the older one's text is
-- the copy (the sheet's finding_for_the_owner names the evidence for every row). Three rows clear two
-- articles at once: lónowac/pòpłacac 46869 (articles 2348 and 2349), zdrzasnąc sã/zrzasnąc sã 46893 (4359
-- and 5195), namarachòwac/namãczëc 46903 (5432 and 5439).
--
-- Measured against this schema state (1.0.74) before writing and asserted by the guards below: the class is
-- 363 groups / 380 pairs; every target's text is shared with exactly one sibling inside each article that
-- claims it; no draft states any definition text that exists anywhere in the corpus, and no two drafts are
-- alike. After the repair the class is 207 groups / 224 pairs — measured on a scratch copy before this file
-- was written: 153 units remove 156 pairs and 156 groups (the three multi-article rows each clear a second
-- pair). No answer row, sentence, sense, meaning, entry or word form is touched, and no text row but these
-- 153 definition rows changes.

-- ---------------------------------------------------------------------------
-- 0. the senses, the text each states today, the text it will state, and the sibling that owns that text
-- ---------------------------------------------------------------------------
create temp table v75_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null, sibling_id bigint not null);
insert into v75_senses (sense_id, old_definition_pl, new_definition_pl, sibling_id) values
    (295, $d75$Prowadzić do wyjałowienia.$d75$, $d75$Niszczyć, rujnować, pustoszyć.$d75$, 46401),
    (732, $d75$Szybko łapać coś lub kogoś i mocno trzymać.$d75$, $d75$Brać, wziąć coś w ręce.$d75$, 46403),
    (997, $d75$Przewozi na taczce, taczkach.$d75$, $d75$Toczyć, kołem toczyć coś; toczyć wojnę; toczyć przedmiot na tokarce.$d75$, 46406),
    (46410, $d75$Usuwać łuski, wydobywać z łuski, ze strąków.$d75$, $d75$Wyłupywać, wyłuskiwać coś, wydobywać z łupiny.$d75$, 1469),
    (46411, $d75$Usuwać z siebie łuski, wydobywać się z łuski, ze strąków.$d75$, $d75$Wyłupywać się, wypadać z łupiny, wykruszać się.$d75$, 1470),
    (46864, $d75$Rzadko: o kurze.$d75$, $d75$Kokoszka: kokoszka wodna, wodny ptak; też: młoda kurka.$d75$, 1475),
    (2045, $d75$Wydać krótki, nieartykułowany dźwięk z krtani.$d75$, $d75$Charknąć: wydać dźwięk z gardła, odkaszlnąć; wypluć coś z gardła.$d75$, 46417),
    (46598, $d75$O świniach: wydać charakterystyczny  dla tych zwierząt niski chrapliwy dźwięk.$d75$, $d75$Chrząknąć: raz oczyścić gardło dźwiękiem.$d75$, 11582),
    (2219, $d75$Przemieszczać coś poprzez toczenie, kulanie.$d75$, $d75$Posuwać, przesuwać coś do przodu; przesuwać się.$d75$, 46420),
    (46869, $d75$Kalkulować opłacalność.$d75$, $d75$Opłacać się, opłacać; być korzystnym, warto coś robić.$d75$, 2701),
    (46430, $d75$O czymś: korzystnie na kogoś wpływać, sprawiać, że dzięki temu jest komuś dobrze, miło, że podoba mu się w jakimś miejscu, w czyimś towarzystwie.$d75$, $d75$Sprzyjać; być korzystnym, sprzyjającym, dopisywać komuś.$d75$, 2720),
    (46977, $d75$Osoba pasjonująca się czymś.$d75$, $d75$Wielbiciel, fan; ktoś, kto podziwia i jest czyimś lub czymś zachwycony.$d75$, 18686),
    (2903, $d75$Zdejmować twardą warstwę, którą coś jest pokryte; wykonywać obłupanie, np. pozbywać się łupin, skóry.$d75$, $d75$Łupić, plądrować, rabować; obdzierać z dobytku.$d75$, 46437),
    (2964, $d75$Termin na czynności związane z łowieniem , połowem ryb.$d75$, $d75$Łowy, polowanie; czynności związane z łowem zwierzyny.$d75$, 46438),
    (46439, $d75$Mieć w swojej opiece kogoś lub coś i troszczyć się o to.$d75$, $d75$Starać się; dołożyć starań, próbować coś osiągnąć; ubiegać się o coś.$d75$, 3095),
    (27924, $d75$Słowo wyrażające zdziwienie, zwykle w połączeniu z innym słowem.$d75$, $d75$Och!, ach! — okrzyk zdziwienia lub żalu.$d75$, 3217),
    (46758, $d75$Opowiadać niestworzone rzeczy, konfabulować, zmyślać.$d75$, $d75$Bajdurzyć; pleść bez sensu, bełkotać, bredzić.$d75$, 27989),
    (41895, $d75$Trąc czymś o jakąś powierzchnię, usuwać coś, co zostało wcześniej na niej napisane lub narysowane; gumkować, wygumkowywać.$d75$, $d75$Mazać, mazać po czymś; bazgrać, rysać niechlujnie.$d75$, 46828),
    (46444, $d75$Powodować zmęczenie psychiczne, nużyć; powodować zmęczenie fizyczne, odbierać siły.$d75$, $d75$Wyczerpywać; odbierać siły, wyczerpywać kogoś.$d75$, 3387),
    (46448, $d75$Oficjalnie: powierzać sobie jakąś funkcją; nominować.$d75$, $d75$Nazywać się; mieć na imię, mieć jakąś nazwę.$d75$, 3675),
    (3863, $d75$Lokować coś w jakimś miejscu.$d75$, $d75$Mieścić; zawierać w sobie, dawać pomieszczenie, mieć pojemność.$d75$, 46453),
    (46455, $d75$Wzbudzać w kimś odrazę, niechęć i irytację.$d75$, $d75$Nie podobać się; nie przypadć komuś do gustu.$d75$, 4084),
    (27569, $d75$Zastanawiać się, jak wykorzystać czas lub jak coś zrobić.$d75$, $d75$Mieć zamiar coś zrobić; nosić się z zamiarem, zamierzać.$d75$, 46748),
    (46456, $d75$Związane z terenami położonymi wokół miasta.$d75$, $d75$Przymiotnik: należący do dzielnicy miejskiej, do okręgu miasta.$d75$, 4113),
    (4121, $d75$Wykonać ludową praktykę leczniczo-magiczną, polegającą na zaklinaniu choroby słowami; zamawianie miało przezwyciężać choroby wywołane czarami oraz leczyć m.in. rany, wrzody czy różę.$d75$, $d75$Zakląć, zakląć; rzucić urok, złorzeczyć komuś.$d75$, 46887),
    (46457, $d75$Wdzięczyć się lub przymilać się do kogoś w niestosowny, drażniący sposób.$d75$, $d75$Umizgać się; kokietować, zalotnie zabiegać o kogoś.$d75$, 4151),
    (46459, $d75$Wykonać podstawowe prace polowe.$d75$, $d75$Zasiać; rozrzucić ziarno, obsiać pole; przenośnie: zasiać ziarno niezgody.$d75$, 4210),
    (4523, $d75$Mocno coś zabrudzić smarem, sadzami lub węglem.$d75$, $d75$Zasmolić; posmarować smołą, lepikiem, utarować.$d75$, 46465),
    (46467, $d75$Odpłacać złem za zło, brać odwet za krzywdy lub niepowodzenia.$d75$, $d75$Pastwić się, znęcać się; dręczyć, pastwić się nad kimś.$d75$, 4652),
    (46468, $d75$Wlokąc, zaciągnąć coś lub kogoś dokądś.$d75$, $d75$Rol. : zawłóczyć; zakryć włóką zasiane pole.$d75$, 4717),
    (4755, $d75$Zrobić coś niemoralnego lub niewłaściwego i przestać być godnym szacunku.$d75$, $d75$Zawalać się, zwalać się, walić się; o dachu, budynku: zapadać się.$d75$, 46469),
    (42501, $d75$Przenośnie: odnosić nad kimś zdecydowaną przewagę.$d75$, $d75$Mieć miażdżącą, przytłaczającą przewagę nad kimś.$d75$, 46834),
    (4783, $d75$Gnieść się, o czymś co tłucze się na miazgę; rozkrusza się, rozbija się coś$d75$, $d75$Miażdżyć się, ulegać miażdżeniu; kruszyć się pod mocnym naciskiem.$d75$, 46471),
    (46893, $d75$Doznać nagłego uczucia strachu.$d75$, $d75$Wykluć się; o młodych ptakach: pojawić się na świat (archaizmie, regionalnie).$d75$, 4933),
    (46894, $d75$Połączyć coś z czymś.$d75$, $d75$Zdzierzgnąć, zsunąć lub ściągnąć coś; rozwiązać zaciągnięty węzeł.$d75$, 4952),
    (5076, $d75$O prądzie powietrza: nanieść, napędzić, nasypać czegoś; też: nadmuchać, napędzić za pomocą prądu powietrza.$d75$, $d75$Nalecieć, nadlecieć; o ptakach i owadach: zjawić się nagle zastępem; najść znienacka.$d75$, 46477),
    (46478, $d75$Wydzielać łzy, zwykle wskutek silnych emocji, wydawać krótkie przerywane dźwięki.$d75$, $d75$Szlochać; płakać tłumionymi, urywanymi odgłosami.$d75$, 5087),
    (29601, $d75$Intuicyjnie przewidywać przyszłe wypadki.$d75$, $d75$Miarkować, powściągać, hamować; też: mierzyć, oceniać (przestarzałe).$d75$, 46768),
    (46479, $d75$Wystarczająco chodząc, przygniatać coś nogami, następować na coś.$d75$, $d75$Natłamsić, zgnieść albo zmiąć sporo czegoś.$d75$, 5108),
    (5269, $d75$Rozdrobnić na cząstki pewną ilość czegoś.$d75$, $d75$Nadrobić, odrobić to, co zaległe; wyrównać, zrównoważyć stratę.$d75$, 46481),
    (5880, $d75$Uczynić ostrym lub ostrzejszym jakieś narzędzie.$d75$, $d75$Naklepać czegoś uderzeniami; też: nabazgrać, nabazyczeć (potocznie).$d75$, 46901),
    (5882, $d75$Umieścić coś na czymś.$d75$, $d75$Ładować, nakładać ładunek; ładować akumulator; też: wgrywać (informatycznie).$d75$, 46902),
    (46485, $d75$Mocno wypełnić jakieś miejsca dymem lub czymś jak dym.$d75$, $d75$Nanieść, przynieść lub nałożyć pewną ilość czegoś.$d75$, 5954),
    (46488, $d75$Działać przyciągająco, przynęcać.$d75$, $d75$Zapraszać kogoś, składać komuś zaproszenie; prosić do siebie.$d75$, 6023),
    (46903, $d75$Sprawić ból wielu osobom lub zwierzętom.$d75$, $d75$Natrudzić kogoś, przysporzyć komuś kłopotu (przestarzałe); natrudzić się, napracować się.$d75$, 6093),
    (46492, $d75$Mówić wiele słów błachych, zwykle szybko, bez ładu i składu; zdradzić sekret,  tajemnicę, wygadać .$d75$, $d75$Napaplać, nagadać bez przerwy, rozpowiadać plotki; paplać wiele.$d75$, 6227),
    (46495, $d75$Narysować lub namalować coś niestarannie lub nieudolnie.$d75$, $d75$Nasmarować, posmarować obficie tłuszczem lub olejem; natłuścić.$d75$, 6260),
    (6335, $d75$Napierać na coś, na kogoś.$d75$, $d75$Nacierać coś, wcierać; też militarnie: natarć, ruszyć naprzód.$d75$, 46496),
    (46498, $d75$Okazać niezadowolenie zachowaniem lub obrażoną miną.$d75$, $d75$Napuszyć się, nadąć z ważności; nastroszyć pióra, ważnić się.$d75$, 6344),
    (46500, $d75$Zostawać w jakimś stanie, w jakimś położeniu.$d75$, $d75$Trwać, nie ustawać, utrzymywać się przez czas.$d75$, 6395),
    (6404, $d75$Oblec pościelą kołdrę ,poduszki.$d75$, $d75$Rozścielić się, rozpostrzeć się szeroko; o ludziach: rozłożyć się, osiąść gdzieś (przestarzałe).$d75$, 46501),
    (6410, $d75$O ruchu powietrza, zapachu, ciepła , zima.$d75$, $d75$Najść kogoś, nagle ogarnąć; o uczuciach i myślach: przejść, zmorzyć.$d75$, 46502),
    (6507, $d75$Spełniać czyjeś wymagania, życzenia.$d75$, $d75$Oddawać komuś usługi, wyrządzać przysługi; być komuś usłużnym.$d75$, 46503),
    (6546, $d75$Postawić włosy na jeża, przenośnie : wytargać$d75$, $d75$Naczochrać odpowiednią ilość wełny lub lnu: wyczesywać i targać włókna (regionalnie).$d75$, 46504),
    (6553, $d75$Wystarczająco dezorientować, łudzić, mamić, mylić, nabierać, okłamywać, omamiać, oszukiwać, robić w bambuko, wabić, zbywać, zwabiać.$d75$, $d75$Natumanić kogoś, zamotać mu w głowie, zdezorientować, zamroczyć.$d75$, 46506),
    (6565, $d75$Pozbawić kogoś lub coś życia, wygubić biologicznie.$d75$, $d75$Morzyć, trapić, wyniszczać; morzyć głodem; o śnie: zmorzyć, mocno ogarnąć.$d75$, 46907),
    (6576, $d75$Spełnić czyjeś wymagania, życzenia.$d75$, $d75$Oddać komuś przysługę, wyrządzić usługę, uczynić grzeczność.$d75$, 46507),
    (6739, $d75$Dość wiele tępym nożem nakrajać.$d75$, $d75$Nachełtać, potrzepać, wstrząsnąć; mieszać energicznym ruchem (regionalnie).$d75$, 46510),
    (6797, $d75$Uwolnić się od czegoś, płacąc żądany okup.$d75$, $d75$Zapłacić okup, złożyć okup za kogoś lub coś uwalnianego.$d75$, 46511),
    (7133, $d75$Ostro kogoś zganić.$d75$, $d75$Poprzezywać kogoś, obzywać, wyzywać od przezwisk i przykrych nazw.$d75$, 46916),
    (46928, $d75$Machnąć lub zakręcić czymś w powietrzu.$d75$, $d75$Wywinąć, wykręcić coś; wywinąć się, wyrwać z opresji; wywinąć numer, płatać figla.$d75$, 7529),
    (46788, $d75$Strona, w którą ktoś lub coś się zwraca, porusza, gdzie coś jest ustawione itp; też: koniec.$d75$, $d75$Kraniec, kres, koniec czegoś; skraj, brzeg.$d75$, 34432),
    (7784, $d75$Wejść gdzieś lub na coś z trudem, niezgrabnie, powoli.$d75$, $d75$Wejść gdzieś z trudnością, wcisnąć się, z trudem dostać się do środka.$d75$, 46530),
    (7840, $d75$Obejmować jakimś działaniem, ogradzać, opasywać.$d75$, $d75$Obciągać coś materiałem, obstelać, tapicerować mebel; naciągać, ściągać w dół.$d75$, 46531),
    (46532, $d75$Zwieść kłamstwami, okłamać, oszukać.$d75$, $d75$Oszukać, zmylić, nabrać kogoś; wprowadzić w błąd, wykiwać.$d75$, 7854),
    (7981, $d75$Celowo powiedzieć o kimś coś złego lub złośliwego.$d75$, $d75$Przypiąć komuś łatkę, okrzyknąć kogoś czymś; piętnować, etykietować.$d75$, 46931),
    (46533, $d75$Idąc obejść coś lub kogoś w koło.$d75$, $d75$Obłazić: o farbie i skórze odchodzić płatami, łuszczyć się; o zwierzętach linieć; też: łazić po czymś całym.$d75$, 8010),
    (8323, $d75$Włożyć coś do czegoś.$d75$, $d75$Nabić broń, naładować; nadziać coś na patyk lub rożen; też: zbić guza.$d75$, 46934),
    (46537, $d75$Utrzymać się, pozostać przy czymś, wytrzymać, wytrwać, ostać się.$d75$, $d75$Wyjść na swoje, odrobić poniesione koszty; nie stracić na interesie.$d75$, 8335),
    (8345, $d75$Obejmować jakimś działaniem, ogradzać, opasywać.$d75$, $d75$Obtaczać coś w panierce lub mące, obtoczyć obracając; powlec całą powierzchnią.$d75$, 46531),
    (46539, $d75$Wzbudzić zachwyt, fascynację.$d75$, $d75$Rzucić urok, zauroczyć złym spojrzeniem; w przesądach: zaszkodzić komuś zazdrosnym spojrzeniem.$d75$, 8404),
    (46540, $d75$Zjednać sobie kogoś.$d75$, $d75$Urokować, rzucać czary na kogoś; ludowo: zwracać urokliwe spojrzenie, onieśmielać urokiem.$d75$, 8405),
    (8478, $d75$Ptak domowy.$d75$, $d75$Kokoszka, młoda kura nioska; również: kokoszka wodna, błotny ptak.$d75$, 46937),
    (8502, $d75$Odrzucić lub odsunąć na bok coś ciężkiego.$d75$, $d75$Odrzucić coś, nie przyjąć; odtrącić, odmówić przyjęcia; też: odrzucić w tył.$d75$, 46543),
    (8523, $d75$Łamiąc,targając, odczepiając oddzielić część od całości.$d75$, $d75$Odczepić coś, odpiąć zapięcie, odłączyć; odczepić się: przestać dokuczać.$d75$, 46938),
    (46547, $d75$Rozłączyć jakieś zapięcie lub coś zapiętego na nie.$d75$, $d75$Odprząc zaprzęg, wyprząc konie z chomąta i dyszla.$d75$, 8581),
    (8625, $d75$Potocznie o zwierzętach : skończyć życie.$d75$, $d75$Padać, spaść z wysokości; o deszczu i śniegu: ić z góry; potocznie: skonać nagle.$d75$, 46940),
    (46550, $d75$Znajdować ujście.$d75$, $d75$Wpływać, wchodzić statkiem do portu; wpływać na kogoś: wywierać wpływ, oddziaływać.$d75$, 8717),
    (9287, $d75$Zepsuć coś lub nie uszanować czegoś, co ma dużą wartość.$d75$, $d75$Zaszargać, ubrudzić błotem rąbek ubrania; też: splamić, nadwerężyć czyjeś dobre imię.$d75$, 46554),
    (46555, $d75$Zabrudzić ubranie.$d75$, $d75$Zawalać coś: nie zdać, schranić (egzamin, zadanie); zasypywać kogoś pracą.$d75$, 9288),
    (9477, $d75$Kłócić się, wymyślać komuś.$d75$, $d75$Ugryzać, odgryźć kawałek jedzenia (rzadkie).$d75$, 46558),
    (46947, $d75$Inaczej, niż powinno być.$d75$, $d75$Przewrotnie, podstępnie, przebiegle; z wykrętnym fikusem.$d75$, 9604),
    (46561, $d75$Przebywać jakąś drogę pędząc, jadąc; pędząc kogoś, coś uprowadzać.$d75$, $d75$Upędzić bimber, nastawić i przedestylować mocny trunk.$d75$, 9715),
    (46562, $d75$Przyrządzić, zrobić coś w określonym celu, tak żeby było gotowe na czas lub posłużyło do czegoś.$d75$, $d75$Uprawiać rolę, hodować rośliny; uprawiać sport albo seks: oddawać się czemuś.$d75$, 9769),
    (46563, $d75$Odciąć fragment od całości  gwałtownymi ruchami.$d75$, $d75$Orżnąć kogoś w grze lub interesie: naciągnąć, ogołocić z pieniędzy, wygrać z kimś górą (pot.).$d75$, 9876),
    (46564, $d75$Być dozorcą, stróżem.$d75$, $d75$Chodzić po służbach jako ùsknecht, najmować się na służbę folwarczną (dialekt).$d75$, 9976),
    (10152, $d75$Dzika róża; też owoce tej rośliny.$d75$, $d75$Ciernie, kolce roślin; oboczna forma od cierń.$d75$, 46566),
    (46568, $d75$Stać się przyczyną czyjegoś smutku lub niepokoju.$d75$, $d75$Zgryźć coś zębami, przegryźć; rozgryźć orzech; przenośnie: rozgryźć problem lub zagadkę.$d75$, 10203),
    (10509, $d75$Związany z osiką (olchą).$d75$, $d75$Olchowy: dotyczący olchy, zrobiony z olchy; porastający olchami.$d75$, 46572),
    (10579, $d75$Wkładać coś gdzieś, zwykle siłą; też: siłą wkładać komuś coś do ręki; sporządzać tkaninę.$d75$, $d75$Tkać: wyrabiać tkaninę na krosnach; też: upychać, wepchywać (potocznie).$d75$, 46573),
    (46574, $d75$W różnych kierunkach i rożnymi drogami; na różne sposoby.$d75$, $d75$Tu i ówdzie, gdzieniegdzie, miejscami; nie wszędzie, ale po trosze.$d75$, 10591),
    (46575, $d75$Powodować duże straty materialne, zużywanie lub psucie się, utratę zdrowia; pozbawiać kogoś czegoś.$d75$, $d75$Trawić pokarm; o ogniu: trawić, pożerać; przenośnie: nie trawić kogoś, nie znosić.$d75$, 10603),
    (10746, $d75$Spowodować charakterystyczny odgłos.$d75$, $d75$Spadać głuono, walić z hukiem; o deszczu i wodzie: bębnić, tętnić uderzeniami.$d75$, 46954),
    (46577, $d75$Bardzo szybko przenosić się z miejsca na miejsce; zmuszać kogoś do biegu, do posuwania się naprzód.$d75$, $d75$Uganiać za kimś, gonić i biegać za kimś lub czymś w pędzie.$d75$, 10755),
    (46580, $d75$Tonąć; rzucać się do wody z zamiarem pozbawienia się życia; zanurzać się w czymś grząskim lub znikać pod wodą.$d75$, $d75$Zanurzać się pod wodę, nurkować; nurkać w czymś; zapadać się w płynne lub grząskie.$d75$, 10894),
    (46586, $d75$Potocznie: zanieczyszczać, brudzić lub robić coś źle , nieudolnie, niedbale.$d75$, $d75$Zanieczyszczać, skażać: brudzić wodę, powietrze, środowisko; czynić nieczystym.$d75$, 10995),
    (46589, $d75$Większa liczba jednorodnych przedmiotów związanych razem lub występujących razem w naturze lub jakaś rzecz skłębiona, splątana.$d75$, $d75$Snop: związana razem garść kłosów zboża; też: snop światła, smuga promienia.$d75$, 11170),
    (11182, $d75$Okrągła blizna na środku brzucha pozostała po odpadnięciu pępowiny.$d75$, $d75$Pęczek, mały pęk: związana garść rzodkiewek, ziół.$d75$, 11183),
    (11235, $d75$Naśladowanie głosu ciężkich kroków.$d75$, $d75$Tup! — okrzyk-polecenie: tupać, uderzyć stopami.$d75$, 46591),
    (46592, $d75$Opiekować się dzieckiem.$d75$, $d75$Tulić kogoś, przytulać; tulić się: wtulać się, przytulać się czule.$d75$, 11282),
    (46604, $d75$Odnosić się do kogoś lub do czegoś z szacunkiem; przestrzegać czegoś, liczyć się z czymś; chronić coś przed zniszczeniem lub nadmiernym zużyciem.$d75$, $d75$Szczęścić: błogosławić (Szczęść Boże!); szczęścić się: powodzić się, sprzyjać pomyślnie.$d75$, 11774),
    (46605, $d75$Mówic dużo i beztreściwie; roznosić plotki; pleść, bajdurzyć.$d75$, $d75$Mówić wiele, mówić dużo i bez przerwy; nie milknąć w gadaniu.$d75$, 11793),
    (46606, $d75$Pływać po wodzie, błocie itp., rozpryskując je z pluskiem, brudzić się.$d75$, $d75$Chlapać się, pluskać w wodzie; rozpryskiwać wodę z pluskiem.$d75$, 11831),
    (12065, $d75$Dawać zbyt mało, niewystarczająco; jakby na lekarstwo.$d75$, $d75$Skąpić czegoś, żałować; oszczędzać na czymś, nie dawać hojnie.$d75$, 46608),
    (12067, $d75$Rozpołowić wzdłuż.$d75$, $d75$Szczepić drzewa: robić szczepy, wszczepiać zrazy w pień (ogrodnictwo).$d75$, 12068),
    (46610, $d75$Czynić coś płaskim.$d75$, $d75$Gniatać coś, zgniatać, miażdżyć; zmiąć papier w kulkę.$d75$, 12035),
    (46612, $d75$Rozcinać coś na płaty, na części.$d75$, $d75$Rozdzielać coś na części; rozdzielać między ludzi, dzielić.$d75$, 12190),
    (12213, $d75$Rozgłaszać nieprawdziwe informacje szkodzące dobrej opinii kogoś lub czegoś; ostro strofować.$d75$, $d75$Łajać kogoś, strofować surowo, besztać, wymyślać komuś.$d75$, 46614),
    (12244, $d75$Pełnić pracę społeczną.$d75$, $d75$Odrabiać lekcje; odrabiać czyjąś pracę, nadrabiać zaległości lub straty.$d75$, 46615),
    (12408, $d75$Rodzaj pułapki.$d75$, $d75$Siatka do łowienia ptaków lub ryb; łapka z siatki.$d75$, 46964),
    (46797, $d75$Potocznie i złośliwie o nazbyt często żalących się dzieciach.$d75$, $d75$Buczeć: monotonicznie brzmieć, gudzieć; o pszczołach i maszynie: bzyczeć.$d75$, 35682),
    (12673, $d75$Związany z strzelc.$d75$, $d75$Myśliwski, łowiecki: dotyczący polowania (róg myśliwski, pies myśliwski); też: samolot myśliwski.$d75$, 46628),
    (12756, $d75$Wydzielać z siebie ropę, ropieć.$d75$, $d75$Materializować się, stawać się materialnym, przybierać postać (rzadkie).$d75$, 46634),
    (46635, $d75$Obniżać stopniowo temperaturę czegoś.$d75$, $d75$Ziębić: chłodzić, sprawiać zimno; o wietrze i mrozie: przeszywać chłodem.$d75$, 12855),
    (12978, $d75$Przenieść swój ciężar na kogoś lub coś.$d75$, $d75$Opuścić się, zsunąć niżej; w nauce i robocie: odpuszczać, przestawać się starać.$d75$, 46638),
    (46971, $d75$O czymś , o kimś co się drze , rozrywa, plącze, targa.$d75$, $d75$Pozdzierać się, pozbijać się: o wielu rzeczach — niszczyć się od ścierania i uderzeń.$d75$, 13028),
    (13336, $d75$Robić psoty.$d75$, $d75$Przeszkadzać komuś, zawadzać, stawać na drodze, być przeszkodą.$d75$, 46644),
    (13364, $d75$Wyrazić głośno niezadowolenie z czegoś; odezwać się nieuprzejmie.$d75$, $d75$Obruszyć się, oburzyć na coś; poczuć urazę i okazać oburzenie.$d75$, 46645),
    (13452, $d75$Zwijać, kulić, podginać jakąś część ciała.$d75$, $d75$Strzyc włosy, strzyc owce i drób; przycinać żywopłot, kosić trawę.$d75$, 46647),
    (13454, $d75$Przesunąć po czymś ręką.$d75$, $d75$Musnąć coś, dotknąć przelotnie, trącić lekko.$d75$, 46648),
    (46650, $d75$Brudzić sadzą, smarem itp.$d75$, $d75$Walać na czarno: mazać czymś czarnym, czernić powierzchnię.$d75$, 13485),
    (46659, $d75$Mówić o czymś z niezadowoleniem; zwierzać się komuś ze swoich kłopotów.$d75$, $d75$Płakać: wydawać łzy z żalu lub bólu; łkać.$d75$, 13788),
    (46660, $d75$Chwytając coś lekko, pociągnąć, szczypnąć; oderwać coś po trochu, po kawałku.$d75$, $d75$Szarpać coś, rwać, ciągnąć gwałtownymi szarpnięciami.$d75$, 13797),
    (46661, $d75$W męczący sposób narzekać lub krytykować; ustawicznie narzekać i krytykować kogoś lub coś; celowo wyrządzić komuś przykrość.$d75$, $d75$Gderać, marudzić i burczeć; ustawicznie, zrzędliwie wyrzekać na coś lub kogoś.$d75$, 13811),
    (46665, $d75$Wydać cienki, przenikliwy głos, dźwięk; odezwać się piskliwym głosem.$d75$, $d75$Skomleć: żałośnie pidlić lub wyić, o psie; jęczeć boleśnie albo błagalnie.$d75$, 14942),
    (46782, $d75$Usilnie, uporczywie prosić o coś.$d75$, $d75$Wyłudzać coś: uzyskiwać pieniądze lub przysługi podstępem, wyciągać natarczywie.$d75$, 31812),
    (46733, $d75$Mieć pieczę nad wzrostem i rozwojem zwierzęcia, pomagać w rośnięciu, m.in. karmić, leczyć, opiekować się.$d75$, $d75$Karmić: dawać pokarm ludziom i zwierzętom; karmić piersią; żywić.$d75$, 26062),
    (29282, $d75$O morzu: przemieścić się z jednego miejsca w drugie, ulec przelaniu, wytwarzać pianę.$d75$, $d75$Pienić się, spiénić się, szumieć; o morzu wzburzonym: bić pianą; też: kipieć z gniewu.$d75$, 46766),
    (17583, $d75$Wywoływać nieprzyjemne doznanie fizyczne, w wyniku którego odczuwa się silną chęć podrapania się.$d75$, $d75$Odczuwać łaskotanie; być łaskotliwym.$d75$, 46673),
    (46677, $d75$Przedpłata za gazetę lub czasopismo na określony czas, gwarantująca, że dana osoba będzie otrzymywać przez ten czas określoną liczbę numerów tego czasopisma. [GUS]$d75$, $d75$Prenumerowanie: zamawianie i odbieranie czasopisma na oznaczony czas; czynność prenumerowania.$d75$, 18943),
    (46680, $d75$Potocznie: wpłynąć na zmianę czyjegoś myślenia, postępowania.$d75$, $d75$Przemienić coś lub kogoś, przeobrazić, całkowicie zmienić w coś innego.$d75$, 19304),
    (19464, $d75$Zgubić się lub o dobrach materialnych: zmarnować się.$d75$, $d75$Papadać: o deszczu i śniegu — padać od czasu do czasu, przelotnie mżyć.$d75$, 46681),
    (46682, $d75$Przebić czymś ostrym.$d75$, $d75$Przekuwać coś: obrabiać kując, nadawać nowy kształt; na nowo kować podkowy; przenośnie: przeobrażać w coś innego.$d75$, 19468),
    (19602, $d75$Za długo pozostawać w pozycji stojącej.$d75$, $d75$Przestać się, zaprzestać, ustać: przestać coś robić (nieregularna forma zwrotna).$d75$, 46683),
    (46980, $d75$Dać się nęcić, przywołać, przywabić.$d75$, $d75$Wabić się: o zwierzęciu — mieć imię, zwаться określonym imieniem (pies wabi się Burek).$d75$, 20421),
    (46691, $d75$Zmierzając dokąś zatrzymać się na pewien czas, pozostawać w tyle.$d75$, $d75$Pozostawać gdzieś, zostawać na miejscu; nie odchodzić, wstrzymywać się w drodze.$d75$, 20461),
    (24062, $d75$Zaświadczyć coś własnym podpisem, też nadać ważność jakiemuś dokumentowi przez napisanie na nim swojego nazwiska.$d75$, $d75$Parafować dokument: opatrzyć go parafą, skrótowym podpisem urzędowym.$d75$, 46720),
    (25332, $d75$Czynność znęcania się nad kimś fizycznie lub psychicznie lub krytykowania kogoś lub coś zbyt surowo.$d75$, $d75$Mszczenie się, pomsta: odpłata za doznana krzywdę; branie odwetu za coś.$d75$, 25329),
    (46736, $d75$Przedostawanie się obcych wpływów lub idei do jakichś środowisk.$d75$, $d75$Przenikanie się: wzajemne przenikanie się kultur, idei lub środowisk; wzajemne oddziaływanie.$d75$, 26513),
    (46826, $d75$Umizgi czynić, pochlebiać komuś.$d75$, $d75$Zalecać się do kogoś: dbać o czyjeś względy, rycerkować, kokietować.$d75$, 41702),
    (27100, $d75$Zimowa dyscyplina żeglarstwa, wyścigi bojerów, których środkiem napędu jest żagiel, zatem poruszają się dzięki sile wiatru, a elementem jezdnym płozy.$d75$, $d75$Bojery: wyścigowe łodzie żaglowe na płozach, ścigające się na zamarzniętych akwenach.$d75$, 27101),
    (46753, $d75$O dobrach materialnych: zmarnować się; też doznać niepowodzenia.$d75$, $d75$Tracić coś: pieniądze, czas, cierpliwość; ponosić stratę czegoś.$d75$, 27729),
    (28491, $d75$Uświadamiać sobie coś i skupiać na tym uwagę, usiłować coś zrozumieć lub rozwiązać; sądzić, przypuszczać.$d75$, $d75$Mniemać coś, sądzić tak; podniośle: przypuszczać, mniemać że coś jest prawdą.$d75$, 46760),
    (46765, $d75$Sprawić, by ktoś zaczął działać, namówić do (z)robienia czegoś.$d75$, $d75$Zainspirować kogoś: wzbudzić w kimś natchnienie, pomysł lub ochotę do działania.$d75$, 28773),
    (29505, $d75$Narzucać się komuś lub uporczywie domagać się czegoś.$d75$, $d75$Naprzykrzać się komuś: być natrętnym, dokuczać częstym zwracaniem się lub natręctwem.$d75$, 46767),
    (46779, $d75$O ogniu: huczeć, płonąc intensywnie.$d75$, $d75$Furczeć: cicho szumieć, o pszczole lub mechanizmie; szumieć trzepocąc skrzydłami.$d75$, 30774),
    (31945, $d75$Ògólne i zwięzłe przedstawienie jakichś spraw, problemów lub wydarzeń.$d75$, $d75$Podliczenie: ustalenie sumy przez zsumowanie; zsumowanie liczb lub rachunków.$d75$, 47000),
    (46799, $d75$Przed kimś, przed wszystkimi przemieszczać się.$d75$, $d75$W pewnej odległości, z pewnego dystansu; nieco dalej od kogoś lub czegoś.$d75$, 36255),
    (36734, $d75$Nabierać twardości właściwej dębowi, przenośnie o (ugotowanych?) ziemniakach: twardnieć, tracić właściwy smak i wartość odżywczą.$d75$, $d75$Czernieć: stawać się czarnym, przybierać czarną barwę; wydawać się czarnym.$d75$, 46800),
    (39168, $d75$Ustanawiać podczas zgromadzenia zespołu kompetentnych osób coś, co ze względu na rangę i funkcje pełnione przez te osoby zyskuje moc prawną.$d75$, $d75$Radzić: udzielać rady, doradzać coś; radzić sobie: dawać radę, dawać sobie z czymś radę.$d75$, 46812),
    (40812, $d75$Ściskać coś lub kogoś przez jakiś czas dłonią, nerwowo lub nie myśląc o tym.$d75$, $d75$Dusić coś: dławić, przytłaczać; dusić potrawę: tu szyć pod przykryciem, wolno gotować.$d75$, 46821),
    (46832, $d75$Związany z tym, co ma nazwę: meteór, i z tym, co się nazywa meteórit.$d75$, $d75$Meteorytowy: dotyczący meteorytu, związany z meteorytami.$d75$, 42250),
    (46839, $d75$Powodować, że coś lub ktoś  - wydarzenie, rzecz lub osoba -  zostanie utrwalone / utrwalony w pamięci ludzi.$d75$, $d75$Utrwalać coś w pamięci własnej: mocno zapamiętywać, wbijać sobie coś w pamięć; przechowywać w pamięci.$d75$, 44053);;

create temp table v75_here as
select count(distinct d.sense_id) as listed_here from v75_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v75_state as
select (select count(*) from public.localized_text)   as texts,
       (select count(*) from public.sense)            as senses,
       (select count(*) from public.meaning)          as meanings,
       (select count(*) from public.translation)      as answers,
       (select count(*) from public.example)          as examples,
       (select count(*) from public.quote)            as quotes;

-- the class, counted the way the audit counts it (the v67…v74 function)
create function v75_class(out groups bigint, out pairs bigint) language sql as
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
    select count(*) into c from v75_senses;
    if c <> 153 then raise exception 'v75: % senses listed, expected 153', c; end if;

    if (select listed_here from v75_here) = 0 then
        raise notice 'v75: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v75_here) <> 153 then
        raise exception 'v75: only % of the 153 senses are here — the corpus is not the one the class snapshot measured',
            (select listed_here from v75_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v75_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v75: % senses do not state the text the sheet read', c; end if;

    -- the sibling named by the sheet shares it...
    select count(*) into c from v75_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v75: % sibling senses do not share the text — this is not the pair that was measured', c; end if;

    -- ...and inside EVERY article that claims the target, exactly one other sense shares it
    select count(*) into c from v75_senses d
      where exists (
        select 1 from public.meaning m
         where m.sense_id = d.sense_id
           and (select count(distinct m3.sense_id)
                  from public.meaning m3
                  join public.localized_text l3 on l3.owner_table='sense' and l3.field='definition'
                       and l3.language='pl' and l3.owner_id = m3.sense_id and l3.content = d.old_definition_pl
                 where m3.entry_id = m.entry_id and m3.sense_id <> d.sense_id) <> 1);
    if c <> 0 then raise exception 'v75: % of the targets are not in the strict pairs the snapshot measured', c; end if;

    -- no draft is a text that already exists anywhere, and no two drafts are alike
    select count(*) into c from v75_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v75: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from (select new_definition_pl from v75_senses group by 1 having count(*) > 1) dup;
    if c <> 0 then raise exception 'v75: % draft texts repeat inside this batch', c; end if;

    -- the class and the counts as measured
    select groups, pairs into g, p from v75_class();
    if g <> 363 or p <> 380 then raise exception 'v75: class is % groups / % pairs, expected 363 / 380', g, p; end if;
    if (select texts from v75_state) <> 121233 or (select senses from v75_state) <> 44053
       or (select meanings from v75_state) <> 46280 or (select answers from v75_state) <> 184549 then
        raise exception 'v75: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v75_state), (select senses from v75_state),
            (select meanings from v75_state), (select answers from v75_state);
    end if;
    raise notice 'v75: 156 pairs measured as ruled (153 units, three claimed under two articles each); class at 363 groups / 380 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording: each text is replaced only where the measured old text stands
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v75_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 3. after: every pair is worded apart, the siblings kept their text, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v75_here) = 0 then
        raise notice 'v75: unseeded schema — nothing was re-worded, guards stand down';
        return;
    end if;

    select count(*) into c from v75_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v75: % senses do not state their measured new text', c; end if;
    select count(*) into c from v75_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v75: % senses still state the copied text', c; end if;
    select count(*) into c from v75_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sibling_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v75: % siblings lost the text they own', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v75_state) then
        raise exception 'v75: % text rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v75_state) then raise exception 'v75: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v75_state) then raise exception 'v75: % meaning rows, unchanged expected', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v75_state) then raise exception 'v75: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v75_state) then raise exception 'v75: % example rows, unchanged expected', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v75_state) then raise exception 'v75: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v75_class();
    if g <> 207 or p <> 224 then
        raise exception 'v75: class is % groups / % pairs, expected 207 / 224', g, p;
    end if;
    raise notice 'v75: applied and verified: 153 senses worded from their own answers, 156 pairs (three multi-article) and 156 groups gone, 153 siblings byte-untouched, class 207 groups / 224 pairs, all counts unchanged';
end
$do$;
