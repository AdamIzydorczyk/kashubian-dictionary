# MT term base — what the translation model must know before its first batch

P2 of `../TRANSLATION_PLAN.md`. **Status: accepted by the owner as drafted (2026-12-30),
its `NEEDS REVIEW` cells open; corrections flow back through P6 into this file — a batch
whose lessons are not recorded here will be re-done next quarter.** D0 is answered:
**option A** — every answer stays in `tools/mt/` until the owner promotes it through the
REST API. Everything below marked *proposed* is the
coding model’s wording or translation; the interface terms in §2
are measured from the five UI dictionaries, not invented.

## 1. What a batch row is, and what the answer must be

The unit of work is **one distinct source string** — a Polish gloss of a sense — together
with the sense's context: its Kashubian headword(s), its part of speech and subtype, and
the sense's own Polish definition (`../docs/mt-measure-2026-12-30.md` §4; D1). The gloss
alone is untranslatable on its own: `gruby` of `pãkati` (“expanding wide at one place”)
is not `gruby` of any other sense. **The definition decides the meaning; the gloss is
what the answer replaces.**

The answer written into `target`:

* one equivalent for the sense as defined, in the row's target language (`en`, `de` or
  `uk` — never `csb`, never `pl`, D4);
* at most **100 characters**, no newlines, no trailing period, no quotes of any kind;
* written in the target's own script (ukrainian in Cyrillic, german with its diacritics —
  **no Kashubian letters may appear in any answer**; `ô ë ò ù ą ł` etc. belong to the
  context columns only);
* **the same string gets the same answer everywhere** (D2) — if a source string repeats
  inside a batch or across batches, the answer repeats byte-for-byte;
* a verb answer is in the **citation form of the target language, with no `to`**: English
  gives the bare lemma (`play with`, `beat`, `pin` — never `to play with`), German the
  plain infinitive, Ukrainian the plain infinitive. This is how the learner's dictionaries
  head the phrase and how a reader types it — and it is mechanical, not stylistic: the
  reverse dictionary matches `translation.normalized_text` by prefix (`LIKE 'term%'`),
  so `to play with` normalizes to `toplaywith` and a reader searching `play` never finds
  it. The P2 probes already follow this; batch-001 drifted from them and the owner called
  it (P6, row 22).
* an answer carries the **register the sense has**: check the style label a learner's
  dictionary puts on the candidate before choosing it — an unmarked Kashubian word gets
  an unmarked equivalent, and a `formal` / `old-fashioned` / `disapproving` one only
  when the sense itself is marked that way. Learned at P6 batch-001 row 22: *kùtorzëc
  sã* (“traktować coś lekceważąco albo jak zabawę”) must not become “trifle with”
  (Cambridge: *formal or old-fashioned*) or “toy with” (*old-fashioned* in that sense);
  “play with” (Cambridge AmE: “use something in a way that is not serious or careful”)
  is the unmarked equivalent covering both halves of the definition.
* preferred by D5: a word the dictionary or a cited source already uses, where one exists;
  for **de** and **uk** the answer is taken from a named dictionary, not from the model's
   own German/Ukrainian, and the dictionaries are kept in the repo, not in a temp file:
   `db/sources/` holds the *Великий тлумачний словник* (VTSH, 2005) as **141 146 headword-indexed
   articles**, the Academy *СУМ-20* where archive.org has it (vols 1 and 8 only — a real gap), the
   1960 *Польсько-український словник*, and two old Polish–German prints;
   `db/sources/dictq.mjs` answers `hw <word>` (the article for a headword) and `find <phrase>`
   (search the *definitions* for a meaning, read off the headword). de is checked against DWDS, en
   against Cambridge — both live, because the printed PL→DE / PL→EN dictionaries on archive.org are
   borrow-gated (`db/sources/README.md`, "Not obtainable"). The pattern is then the dictionary's
   own: `дусіц`→СТИСКАТИ senses, `зляпати` = „Зробити що-небудь наспіх, недбало” for
   `licho namalować`, and for `kokoszka` the modern standard name `курочка водяна` — where VTSH
   (2005) says `водяна курочка` and the СУМ-20 volume that would settle it is not in the corpus, the
   owner's house norm wins and §5.2 records the disagreement.
  Where there is no safe equivalent the cell says **`NEEDS REVIEW`** and nothing else —
  that is a valid output, inventing is not;
* never an explanation, never a question, never “I can't translate that” (§5.2);
* a gloss that is a **full sentence** goes to `NEEDS REVIEW` (D6: a sentence gloss is a
  definition in disguise, P8 territory);
* a gloss **fragment** — an unclosed parenthesis tail like `ryby)`, `paliw)`, left by
  `V1_0_20`'s deliberate non-splitting — goes to `NEEDS REVIEW` unless the context shows
  it is a complete usable word.

Nothing in the context columns is translated; the answer replaces only `gloss_pl`.

## 2. Interface terms — what this dictionary calls its own parts, per language

Measured from `dictionary-fe/src/app/modules/shared/i18n/dict.*.ts` (the frozen linter of
P1 §2.7 keeps them frozen). The model does not translate these — it must not confuse the
reader-facing words of the app with gloss content, and any text that ends up near these
labels must use these words:

| concept | csb | pl | en | de | uk |
|---|---|---|---|---|---|
| dictionary entry | zéwiszcze / artikel, hasło | hasło, artykuł | entry / article | Eintrag / Artikel | запис / стаття |
| meaning (sense) | znaczenié, znaczenia | znaczenie | meaning | Bedeutung | значення |
| definition | òpisanié znaczeniô / definicjô | definicja | definition | Definition | визначення, означення |
| word (headword) | słowò | słowo | word | Wort | слово |
| translation(s) | dolmaczënk(i) | tłumaczenie | translation(s) | Übersetzung(en) | переклад(и) |
| target word | słowò w jinim jãzëkù | słowo docelowe | target word | Zielwort | цільове слово |
| inflection | zjinaka | odmiana | inflection | Flexion | відміна |
| variant spellings | wariantë pisanié | warianty pisowni | variant spellings | Variantenschreibungen | варіанти написання |
| examples / proverbs / idioms / quotes | przëkłôdë / przësłowia / jidiomë / cëtatë | przykłady / przysłowia / zwroty idiomatyczne / cytaty | examples / proverbs / idioms / quotes | Beispiele / Sprichwörter / Redewendungen / Zitate | приклади / прислів’я / фразеологізми / цитати |
| synonym / antonym / hyperonym | synonim / antonim / nôdgólny zwark | synonim / antonim / hiperonim | synonym / antonym / hyperonym | Synonym / Antonym / Oberbegriff | синонім / антонім / гіперонім |
| origin | pòchòdzenié | pochodzenie | origin | Herkunft | походження |
| note | ùwôga | uwaga | note | Anmerkung | примітка |
| search | szëkba / szëkôj | szukaj / wyszukiwarka | search / the search | Suche | пошук |

(Where one language has two live words — csb `zéwiszcze`/`artikel`, uk `запис`/`стаття` —
that is what the files actually contain; the row records it, it does not prescribe it.)

## 3. The interface style rules the dictionaries follow (§2.6, machine-checked since P1)

Any **interface** change a model may ever be asked to make must respect these; they are
what `dictionaries.spec.ts` now enforces. They do **not** apply to gloss answers, whose
rules are §1 above:

* key names and order shared; comments explain, values never do;
* sentence case (german keeps noun capitalisation); a value ends with “.” only if its
  English sibling does; no trailing “:” unless the sibling has one;
* curly quotes only, en-dashes for ranges, no double spaces, no newlines;
* placeholders keep identical names (`{count}`, `{word}`, …);
* Slavic languages carry `one`/`few`/`many` in `{count, plural, …}`, Germanic ones
  `=1`/`other`; the noun inside a category takes the case the sentence requires —
  the seven plural keys are **frozen** (D6), do not re-translate them at all;
* csb keeps Kashubian orthography (`dôł` where Polish has `dół`), uk stays Cyrillic
  except the eight `SEARCH_FIELD_*` keys that speak the searched language;
* one concept, one term per language, the terms of §2.

## 4. The 30 probes

Real glosses from the head of the D7 queue (the senses readers reach most), chosen across
speech parts and traps — a preposition that means both *except* and *including* under two
senses of one Kashubian word, an animal name that resolves to another animal, a body word
used for a person. They ship **attached to every P4 prompt** and are never in a batch
file. If any probe comes out different from this table in a later batch than in an
earlier one, the model drifted: stop, fix this file, restart the batch (§5.2).

The answers are **proposed by the coding model and must be confirmed or corrected by the
owner** before the first P4 run; `NEEDS REVIEW` in a proposed answer means the coding
model would not trust the cell and asks the owner to fill it.

| gloss_pl | context (headword / pos / definition_pl, abridged) | en | de | uk |
|---|---|---|---|---|
| akurat | akùrôt / adverb / „takie, jak powinno być” | just right, exactly | genau, gerade | якраз, саме |
| podczas | òb / preposition / „okres dziania się czegoś” | during, while | während | під час |
| obok | wedle / preposition / „zgodność czegoś z czymś” | according to | nach, gemäß | відповідно до |
| oprócz | króm / preposition / „wyłączający … element” | except, apart from | außer | крім, окрім |
| nie wyłączając | króm / preposition / „włączający … element” | including | einschließlich | включаючи |
| nadąsać się | naserszelëc sã / verb / „stać się smutny, markotny” | sulk | schmollen, sich verstimmen | надуватися, образитися |
| ostać się | ùbëc / verb / „pozostać pewien czas; dotrwać do…” | remain, last | bleiben, überdauern | залишатися, дочекатися |
| opalić się | òpalëc sã / verb / „za pomocą ognia … piecze się” | get scorched, get sunburned | sich versengen | обпалитися |
| poznać | ùznac / verb / „dojść do wniosku; wziąć za kogoś” | recognize (as), acknowledge | erkennen (als), anerkennen | визнати (за), розпізнати |
| dusić | mãglac / verb / „ściskać dłonią, nerwowo” | squeeze, clasp | umklammern, krampfhaft umklammern | стискати, стиснути |
| narzekać | chlëchac / verb / „płakać, wydając krótkie dźwięki; łkać” | sob | schluchzen | ридати, всхлипувати |
| chodzić | chòdzëc / verb / „przenosić się z miejsca na miejsce; uczęszczać” | walk; go (regularly) | gehen; (regelmäßig) gehen | ходити |
| dawniej | wicczi / adverb / „poprzednio, przedtem, kiedyś” | formerly, once | einst, früher | колись, раніше |
| dobry wilk | wilczôszk / noun / „zdrobnienie od wilk” | wolf cub, little wolf | Wölfchen, kleiner Wolf | вовчик, вовченя |
| licho namalować | *ùpéplac / verb / „robić coś źle, niedbale” | botch, bungle | verpfuschen, verhunzen | зляпати |
| nieczność | niebëlnictwò / noun / „niegodziwość w postępowaniu” | dishonesty, iniquity | Unredlichkeit | нечесність |
| chimeryczny | nôremny / adjective / „właściwy dla upartości” | stubborn, headstrong | stur, eigenwillig | впертий, упертий |
| gruby | pãkati / adjective / „rozszerzający się znacznie w jednym miejscu” | thick, bulging | dick, verdickt | товстий, опуклий |
| kawał | përzëna / noun / „niewielka część masy lub całości” | piece, bit | Stück, Stückchen | шматок, шматочик |
| pas | sztréf / noun / „wąski pas powierzchni” | strip, belt | Streifen, Streif | смуга |
| brzeg | kùńc / noun / „punkt, linia kończąca coś; zewnętrzna część” | edge, border | Rand, Kante | край |
| odejście | ùscé / noun / „wylot; miejsce, gdzie rzeka wpływa do morza” | outlet; river mouth | Ausgang; Flussmündung | витік; гирло |
| kukiełka | pùpa / noun / „figurka poruszana przez aktora” | puppet, marionette | Marionette, Puppe | маріонетка, лялька |
| figlarz | stós / noun / „ktoś, kto płata figle; też upiór” | prankster, trickster | Possenreißer, Spaßvogel | жартівник |
| bęben | srajk / noun / „człowiek dorosły postępujący nierozsądnie” | fool, simpleton | Narr, Tor | дурень |
| kokoszka | kòkòszka / noun / „Gallinula chloropus …” | moorhen, common gallinule | Teichhuhn | курочка водяна |
| kuguar | pùma / noun / „Puma concolor …” | cougar, puma | Puma, Berglöwe | пума |
| lampart | lampart / noun / „Panthera pardus …” | leopard | Leopard | леопард |
| ciernik | miecznik / noun / „Xiphias gladius …” | swordfish | Schwertfisch | риба-меч |
| jesiotr | jasoter / noun / „Acipenser sturio …” | sturgeon | Stör | осетер |

## 5. What the owner must actually decide here

1. §4 answers: confirm or fix them — they are the calibration set of the whole pipeline.
2. The five cells once marked `NEEDS REVIEW` (dusić-de, dusić-uk, nieczność-de,
   licho namalować-uk, kokoszka-uk) are now **filled from the dictionaries named in §1**
   (2026-12-30): `umklammern, krampfhaft umklammern` (DWDS: „gewaltsam, krampfhaft
   umfassen”) and `стискати, стиснути` (СУМ/VTSH: „Міцно обхопивши, здавлювати”) for the
   nervous clasp of *mãglac*; `Unredlichkeit` (DWDS: „unredliche Handlung” — the word
   carries „w postępowaniu” by itself, „Boshaftigkeit” dropped as it means spite);
   `зляпати` (VTSH: „Зробити що-небудь наспіх, недбало” — byte-for-byte our definition;
   the earlier guess „наляпати” is wrong: VTSH НАЛЯПАТИ = splashing and prattle);
   **`курочка водяна` — the owner's house norm (2026-12-30): the modern name.** The dictionary
   evidence is recorded, because it disagrees: `db/sources/dictq.mjs find 'водяна курочка'` returns
   VTSH's own
   `ПАСТУШКОПОДІБНІ` article, which lists `деркач, лиска, водяна курочка, султанка` as the
   birds of that order; `КУРОЧКА` in VTSH is only a diminutive of *курка*, and „крик” is not in
   the dictionary at all. So this cell is the one place where the norm is **not** the dictionary
   we hold: VTSH (2005) writes `водяна курочка`, current usage (Червона книга, Wikipedia) writes
   `курочка водяна`, and the СУМ-20 volume covering К is not on archive.org to settle it. A
   dictionary of a living language names birds as their speakers name them now — owner's call,
   recorded here so the disagreement with our source is visible. These still stand
   or fall by the owner's pass (§4 preamble).
3. D0 itself is asked separately; this file is valid under option A (review before
   write) exactly as it stands, and also under B or C.
