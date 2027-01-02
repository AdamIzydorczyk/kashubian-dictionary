-- One hundred twenty-four answer rows of the placeholder class state what the sense means. Sheet:
-- dictionary/db/audit/answer-placeholders-batch-11a.csv, ruled by the owner 2027-01-02 — the “go” of D57
-- pre-approved the class of action 10a performed (replace the source dictionary's “unclear entry” markers
-- with real translations); the queue itself was measured and reported by V1_0_77. Every new text is the
-- gloss of the sense's OWN definition — the D43 rule that the owner's rulings of 2027-01-01 established for
-- answer rows (“word it from its definition”); no external claim is added. Forty-three senses carry the 127
-- marker rows; forty-two of them state complete definitions and are answered here (124 rows). The remaining
-- sense, `instowac` 179, is HELD: its own definition (“chęć pójścia do insta”) never says what insta is, so
-- no honest translation can be written from it — three marker rows stay until the owner fixes the definition.

-- Measured against this schema state (1.0.77) before writing and asserted by the guards below: exactly the
-- 124 named rows stand, each with its marker text on its sense and language; the corpus holds 127 marker
-- rows in all; the same-definition class is 202 groups / 208 pairs. After the replacement the class is
-- UNCHANGED at 202 / 208 (no definition text is touched) and exactly three marker rows remain — all on the
-- held sense 179 — measured on a scratch copy before this file was written. No row is added or removed
-- anywhere; the 124 texts are replaced in place, by id.

-- ---------------------------------------------------------------------------
-- 0. the ruled material: answer row id, sense, language, the marker it states, the gloss it will state
-- ---------------------------------------------------------------------------
create temp table v78_replace (id bigint primary key, sense_id bigint not null, language char(2) not null,
                              old_marker text not null, new_text text not null);
insert into v78_replace (id, sense_id, language, old_marker, new_text) values
    (119859, 211, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$ein fußlanges Hölzchen, um den Schwimmer (macica) eines Zugnetzes unter Wasser zu halten$d78$),
    (102144, 211, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a one-foot-long stick used to hold the float (macica) of a draft net under water$d78$),
    (111003, 211, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$палочка завдовжки з фут, що утримує поплавок невода під водою$d78$),
    (120127, 372, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bezeichnung für Ochsen und Bullen$d78$),
    (102410, 372, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a name given to oxen and bulls$d78$),
    (111264, 372, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$назва, яку дають волам і бугаям$d78$),
    (120386, 455, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Verkleinerungsform von „samiutki“ (ganz allein, der einzige)$d78$),
    (102668, 455, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$diminutive of „samiutki“ (all alone, the one and only)$d78$),
    (111519, 455, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$зменшувальне від „samiutki“ (зусам, єдиний)$d78$),
    (120436, 476, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bezeichnung für einen Ochsen oder Bullen$d78$),
    (102714, 476, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a name for an ox or a bull$d78$),
    (111573, 476, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$назва вола або бугая$d78$),
    (121862, 1172, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$die Bewohner des Kreises Kościerzyna betreffend$d78$),
    (104141, 1172, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$relating to a resident of the Kościerzyna district$d78$),
    (112995, 1172, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$пов'язаний із мешканцем повяту Кошцєжина$d78$),
    (121857, 1173, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bewohner des Kreises Kościerzyna (scherzhaft)$d78$),
    (104138, 1173, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a resident of the Kościerzyna district (jocular)$d78$),
    (113000, 1173, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$мешканець повяту Кошцєжина (жарт.)$d78$),
    (121864, 1174, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bewohnerin des Kreises Kościerzyna (scherzhaft)$d78$),
    (104143, 1174, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a female resident of the Kościerzyna district (jocular)$d78$),
    (112997, 1174, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$мешканка повяту Кошцєжина (жарт.)$d78$),
    (125594, 2200, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Ausruf der Zuschauer, wenn ein kleines Kind hinfällt, oder damit es sich rolle$d78$),
    (107876, 2200, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$an exclamation onlookers make when a small child tumbles over, or to make it roll$d78$),
    (116736, 2200, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$оклик спостерігачів, коли мала дитина впала, або щоб вона покотилася$d78$),
    (127106, 2673, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Lockruf für Gänse$d78$),
    (109373, 2673, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a call used to beckon geese$d78$),
    (118240, 2673, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$заклик, що прикликає гусей$d78$),
    (126975, 4696, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$ein boshafter kaschubischer Geist, der Dämon der Nachlässigkeit; er hält die Menschen von ihren Pflichten ab$d78$),
    (109241, 4696, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a mischievous Kashubian spirit, the demon of negligence, who draws people away from their duties$d78$),
    (118111, 4696, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$злий кашубський дух, демон недбалості, що відволікає людей від обов'язків$d78$),
    (86141, 10723, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$die Bylaken betreffend — die Einwohner der Norda (des nördlichen Teils der Kaschubei) und der Halbinsel Hela$d78$),
    (55866, 10723, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$relating to a Bylak — an inhabitant of the Norda (the northern part of Kashubia) and the Hel Peninsula$d78$),
    (68041, 10723, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$пов'язаний із биляком — мешканцем Норди (північної Кашубії) та Хельської коси$d78$),
    (118999, 12394, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Lockruf für Pferde$d78$),
    (101279, 12394, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a call to summon horses$d78$),
    (110132, 12394, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$заклик, що прикликає коней$d78$),
    (86480, 14732, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$das Fischen mit der Cêza (Wadnetz)$d78$),
    (56198, 14732, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$fishing with a céza (a draft net)$d78$),
    (68377, 14732, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$ловля риби цезою (неводом)$d78$),
    (121863, 15542, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$den Czidlón (Bewohner des Kreises Człuchów) betreffend$d78$),
    (104136, 15542, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$relating to a czidlón (a resident of the Człuchów district)$d78$),
    (113001, 15542, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$пов'язаний із чидлоном (мешканцем повяту Члухува)$d78$),
    (96535, 16578, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Wort für einen Hund, abwertend, wie polnisch sobaka, psiak$d78$),
    (60264, 16578, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a word for a dog, pejorative, like Polish sobaka or psiak$d78$),
    (78348, 16578, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$слово на позначення собаки, зневажливе, под. до пол. sobaka, psiak$d78$),
    (99535, 20048, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$etwas dumm; umg.: nicht sehr klug; auch: solche Züge ausdrückend$d78$),
    (63245, 20048, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a bit stupid; colloquially: not very smart; also: expressing such a feature$d78$),
    (81346, 20048, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$дещо дурно; розм.: не надто розумний; також: такий, що виражає цю рису$d78$),
    (85581, 23542, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$langer Nagel mit großem, flachem Kopf$d78$),
    (55303, 23542, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a long nail with a large flat head$d78$),
    (67479, 23542, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$довгий цвях із великою плоскою голівкою$d78$),
    (86233, 24005, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$(von einem Blatt) mit glattem Blattrand, ohne Zähne$d78$),
    (68136, 24005, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$(про листок) із цілим, гладким краєм, без зубців$d78$),
    (87154, 24963, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Khural — Rat, regionales Staatsorgan in der Mongolei$d78$),
    (56872, 24963, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$khural — a council, a regional state authority in Mongolia$d78$),
    (69601, 24963, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$хурал — рада, місцевий орган державної влади в Монголії$d78$),
    (87828, 25413, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Gericht aus geschmorten Schweine-, Rinder- oder Kalbsnieren$d78$),
    (57537, 25413, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a dish of stewed pork, beef or veal kidneys$d78$),
    (70948, 25413, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$страва із тушкованих свинячих, яловичих або телячих нирок$d78$),
    (120664, 29959, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$nach Sychta: ein Mensch, der zu Lebzeiten seine Seele dem Teufel verschrieb; auch: ein Teufel, der plötzlich einen Luftwirbel erregt; ein böser Geist in Gestalt eines Wurms oder Haares, den eine Hexe den Menschen ins Brot oder in den Schnupftabak legt$d78$),
    (102946, 29959, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$(per Sychta) a man who mortgaged his soul to the devil during his lifetime; also: a devil that suddenly raises a whirlwind; an evil spirit in the form of a worm or a hair that a witch puts into people's bread or snuff$d78$),
    (111798, 29959, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$за Сихтою: чоловік, що за життя заклав душу чорту; також: чорт, що несподівано піднімає повітряний вир; злий дух у вигляді черв'яка чи волосини, який відьма підкидає людям у хліб чи у тютюн$d78$),
    (121003, 33896, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$beschädigte Briefmarke$d78$),
    (103287, 33896, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a damaged postage stamp$d78$),
    (112134, 33896, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$пошкоджена поштова марка$d78$),
    (121013, 33906, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bienenfutter aus Puderzucker und geschmolzenem Honig$d78$),
    (103300, 33906, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$bee feed made of powdered sugar and melted honey$d78$),
    (112151, 33906, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$корм для бджіл із цукрової пудри та розтопленого меду$d78$),
    (121063, 33942, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Werkzeug zum Wenden von Stämmen und zum Abwerfen von Bäumen, die beim Fällen in Nachbarbäumen hängen geblieben sind$d78$),
    (103345, 33942, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a tool used e.g. to roll logs and to drop trees hung up in neighbouring trees when felling$d78$),
    (112199, 33942, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$знаряддя, яким обертають колоди та зривають дерева, що зачепилися при рубці за сусідні$d78$),
    (124609, 37208, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$unruhige Person, die sich ständig herumtreibt$d78$),
    (106882, 37208, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a restless person who is always turning about$d78$),
    (115747, 37208, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$рухлива людина, що постійно крутиться$d78$),
    (124611, 37209, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$unruhiger Mensch, der sich ständig herumtreibt$d78$),
    (106885, 37209, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a restless fellow who is always turning about$d78$),
    (115745, 37209, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$рухливий невпокой, що постійно крутиться$d78$),
    (124463, 37223, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Spieler beim alten kaschubischen Spiel „krąg z môla“ (Ringwerfen): eine Mannschaft ließ einen hölzernen Ring laufen, die andere versuchte ihn mit kurzem Stock zu stoppen$d78$),
    (106741, 37223, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a player in the old Kashubian game krąg z môla: one team rolled a wooden ring while the other tried to stop it with a short stick$d78$),
    (115598, 37223, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$гравець у старій кашубській грі «krąg z môla»: одна команда пускала дерев'яне кільце, друга гаяла його коротким списком$d78$),
    (124460, 37244, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Teilnehmer am alten kaschubischen Spiel krąg z môla (Ringwerfen)$d78$),
    (106743, 37244, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a participant in the old Kashubian game krąg z môla (ring rolling)$d78$),
    (115599, 37244, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$учасник старої кашубської гри krąg z môla (котіння кільця)$d78$),
    (124456, 37247, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Teilnehmerin am alten kaschubischen Spiel krąg z môla (Ringwerfen)$d78$),
    (106733, 37247, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a female participant in the old Kashubian game krąg z môla (ring rolling)$d78$),
    (115590, 37247, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$учасниця старої кашубської гри krąg z môla (котіння кільця)$d78$),
    (125031, 37637, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$primitive Schuhe aus Baumrinde, Lapti$d78$),
    (107308, 37637, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$primitive footwear made of bark; bast shoes (lapti)$d78$),
    (116168, 37637, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$первісне взуття з кори; лапті$d78$),
    (125034, 37638, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$alter, abgetragener Schuh$d78$),
    (107312, 37638, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$old, worn-out footwear$d78$),
    (116165, 37638, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$старе, зношене взуття$d78$),
    (125047, 37657, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Granulat aus Graphit, Ton und Karborund, als feuerfestes Material in Elektroöfen$d78$),
    (107322, 37657, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$granulated graphite, clay and carborundum used as a refractory material in electric furnaces$d78$),
    (116175, 37657, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$гранульований графіт, глина й карборунд — вогнетривкий матеріал в електропечах$d78$),
    (125097, 37713, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$kleiner Käfer, der an Rübenkeimlingen frisst (Krytojad burakowy, ein Blattkäfer)$d78$),
    (107379, 37713, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a tiny beetle feeding on beet seedlings (the beet leaf beetle)$d78$),
    (116233, 37713, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$крихітний жук, що гризе паростки буряка (критояд буряковий)$d78$),
    (125645, 38162, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Bimetall aus Aluminium mit einer oder zwei heiß aufgewalzten Kupferschichten (Cupal)$d78$),
    (107926, 38162, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a bimetal of aluminium with one or two copper layers hot-rolled onto it (cupal)$d78$),
    (116778, 38162, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$біметал з алюмінію з одним або двома гарячепрокатаними шарами міді (cupal)$d78$),
    (85492, 38991, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$traditionelle Danziger Figur: ursprünglich ein Draufgänger und Raubein des Hafenviertels, der im Danziger Missingsch sprach, keiner festen Arbeit nachging, nachlässig gekleidet umherstreunte, spitzzüngig und humorvoll war (von Brunon Zwarra beschrieben)$d78$),
    (55218, 38991, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a traditional Gdańsk figure: originally a hooligan and swaggerer of the port district who spoke the mixed Danzig dialect (Missingsch), shied away from steady work, roamed about carelessly dressed, sharp-tongued and good-humoured (described by Brunon Zwarra)$d78$),
    (67392, 38991, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$традиційна ґданська постать: спочатку — пройда й забіяка портового району, що говорив мішаним данцизьким діалектом, уникав сталої роботи, недбало вдягнений, валявся байдиком, з гострим язиком і почуттям гумору$d78$),
    (126496, 39108, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$in altgriechischer Keramik ein kleines längliches bauchiges Gefäß für Olivenöl und flüssige Duftstoffe (Lekythos)$d78$),
    (108773, 39108, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$in archaic Greek pottery a small elongated jug-shaped vessel for oil and liquid perfumes (a lekythos)$d78$),
    (117633, 39108, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$у давньогрецькій кераміці невеликий витягнутий глековидний посуд на олію та рідкі пахощі (лекіфос)$d78$),
    (127024, 39500, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$großer Käfer aus der Familie der Laufkäfer (Carabidae)$d78$),
    (109297, 39500, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a large ground beetle (family Carabidae)$d78$),
    (118157, 39500, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$великий жук-тікач із родини жуків-тікачів (Carabidae)$d78$),
    (127034, 39513, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Angehöriger der Unterklasse der Kiemenfußartigen (Branchiopoda) innerhalb der Kruster$d78$),
    (109307, 39513, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a branchiopod crustacean — a member of the subclass Branchiopoda$d78$),
    (118179, 39513, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$представник підкласу зяберногих (Branchiopoda) ракоподібних$d78$),
    (127118, 39565, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$nächtlicher Damenkittel über der Nachtwäsche (Liseuse)$d78$),
    (109386, 39565, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$a lady's dressing gown worn over night linen (a liseuse)$d78$),
    (118249, 39565, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$жіночий нічний пеньюар поверх білизни (liseuse)$d78$),
    (87764, 40540, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$(scherzhaft) übers Prügeln$d78$),
    (57469, 40540, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$(jocular) about beating, thrashing$d78$),
    (70825, 40540, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$жарт. про лупцювання, бійку$d78$),
    (87765, 40541, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Ausruf, der rhythmische Schläge nachahmt$d78$),
    (57472, 40541, $d78$en$d78$, $d78$[unclear entry]$d78$, $d78$an exclamation imitating the sound of rhythmic blows$d78$),
    (70817, 40541, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$оклик, що передає звук ритмічних ударів$d78$),
    (199604, 46774, $d78$de$d78$, $d78$[unklarer Eintrag]$d78$, $d78$Flockenblume Centaurea jacea: Staude mit dunkelrosa Blüten, distelähnlich, Bienenweide und Heilpflanze$d78$),
    (199606, 46774, $d78$uk$d78$, $d78$[незрозумілий запис]$d78$, $d78$волошка русокоса (Centaurea jacea): багаторічник із темно-рожевими квітками, подібний на будяк, медонос і лікарська рослина$d78$);

create temp table v78_here as
select count(*) as listed_here from v78_replace w
  join public.translation t on t.id = w.id;

create temp table v78_state as
select (select count(*) from public.translation) as answers,
       (select count(*) from public.localized_text) as texts,
       (select count(*) from public.sense) as senses,
       (select count(*) from public.meaning) as meanings,
       (select count(*) from public.translation
         where text in ($d78$[unklarer Eintrag]$d78$, $d78$[unclear entry]$d78$, $d78$[незрозумілий запис]$d78$))
         as markers;

-- the class, counted the way the audit counts it (the v67…v77 function)
create function v78_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: every listed row is really the measured marker row
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v78_here) = 0 then
        raise notice 'v78: no listed row here — unseeded schema, nothing to replace';
        return;
    end if;
    if (select listed_here from v78_here) <> 124 then
        raise exception 'v78: only % of the 124 rows are here — the corpus is not the one the sheet measured',
            (select listed_here from v78_here);
    end if;
    select count(*) into c from v78_replace w join public.translation t on t.id = w.id
      where t.sense_id <> w.sense_id or t.language <> w.language or t.text <> w.old_marker;
    if c <> 0 then raise exception 'v78: % of the listed rows are not the measured marker rows', c; end if;
    select count(*) into c from public.translation
      where text in ($d78$[unklarer Eintrag]$d78$, $d78$[unclear entry]$d78$, $d78$[незрозумілий запис]$d78$);
    if c <> 127 then raise exception 'v78: % marker rows in the corpus, expected the measured 127', c; end if;

    select groups, pairs into g, p from v78_class();
    if g <> 202 or p <> 208 then raise exception 'v78: class is % groups / % pairs, expected 202 / 208', g, p; end if;
    if (select answers from v78_state) <> 184552 or (select texts from v78_state) <> 121234
       or (select senses from v78_state) <> 44054 or (select meanings from v78_state) <> 46281 then
        raise exception 'v78: the corpus counts are not the measured ones — % answers / % texts / % senses / % meanings',
            (select answers from v78_state), (select texts from v78_state),
            (select senses from v78_state), (select meanings from v78_state);
    end if;
    raise notice 'v78: 124 marker rows verified by id against live rows; 127 markers in the corpus; class at 202 groups / 208 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the replacement — by id, matching the measured marker text
-- ---------------------------------------------------------------------------
update public.translation t
   set text = w.new_text, normalized_text = public.normalize_text(w.new_text)
  from v78_replace w
  where t.id = w.id and t.text = w.old_marker;

-- ---------------------------------------------------------------------------
-- 3. after: every row states its gloss; only the held sense keeps markers; nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v78_here) = 0 then
        raise notice 'v78: unseeded schema — nothing was replaced, guards stand down';
        return;
    end if;
    select count(*) into c from v78_replace w join public.translation t on t.id = w.id
      where t.text <> w.new_text;
    if c <> 0 then raise exception 'v78: % replaced rows do not state their gloss', c; end if;
    select count(*) into c from public.translation
      where text in ($d78$[unklarer Eintrag]$d78$, $d78$[unclear entry]$d78$, $d78$[незрозумілий запис]$d78$);
    if c <> 3 then raise exception 'v78: % marker rows remain, expected exactly the 3 held ones', c; end if;
    select count(*) into c from public.translation
      where text in ($d78$[unklarer Eintrag]$d78$, $d78$[unclear entry]$d78$, $d78$[незрозумілий запис]$d78$)
        and sense_id <> 179;
    if c <> 0 then raise exception 'v78: % marker rows left outside the held sense 179', c; end if;

    select count(*) into c from public.translation;
    if c <> (select answers from v78_state) then raise exception 'v78: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.localized_text;
    if c <> (select texts from v78_state) then raise exception 'v78: % text rows, unchanged expected', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v78_state) then raise exception 'v78: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v78_state) then raise exception 'v78: % meanings, unchanged expected', c; end if;

    select groups, pairs into g, p from v78_class();
    if g <> 202 or p <> 208 then
        raise exception 'v78: class is % groups / % pairs, expected the unchanged 202 / 208', g, p;
    end if;
    raise notice 'v78: applied and verified: 124 answer rows state the glosses of their senses'' own definitions, 42 senses answered, only the held instowac 179 keeps its 3 markers, class unchanged at 202 groups / 208 pairs, no row count moved';
end
$do$;
