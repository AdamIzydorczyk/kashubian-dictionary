package tk.aizydorczyk.kashubian.normalization

import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.junit4.SpringRunner
import spock.lang.Specification
import spock.lang.Unroll
import tk.aizydorczyk.kashubian.TestConfig

import static tk.aizydorczyk.kashubian.shared.ExtensionsKt.normalize

/**
 * The search key is one rule written twice. {@code shared.normalize()} is the Kotlin copy: it writes
 * {@code normalized_word}, {@code normalized_form} and {@code translation.normalized_text}, and it
 * is what a criterion makes of the term a reader typed. {@code public.normalize_text()} is the SQL
 * copy, which {@code V1_0_20__translation_rows.sql} re-derived the corpus's stored keys with and
 * which {@code translation_language_normalized_text_index} — the index the reverse dictionary reads
 * through — is built over.
 *
 * {@code V1_0_10__Backfill_word_forms} refused a second copy on the grounds that a second rule is a
 * second thing to keep in sync. P3 takes that risk deliberately and closes it by measurement: the SQL
 * copy is the same rule step by step (lower case; the modifier apostrophe folded with the rest; the
 * ten codepoints the shared fold-map names; NFKD; the marks NFKD separates from a Latin letter only;
 * NFC; no whitespace; letters only; {@code ß} to {@code ss}), and this spec is the proof.
 *
 * What is proved is the scope the rule is written for: the alphabets this dictionary holds words in —
 * Kashubian, Polish, English, German, Ukrainian — and the words, fixture strings and oddities this
 * corpus and these specs actually write. Three properties of that scope are pinned, because without
 * them the rule would be no use to a reader:
 *
 * <ul>
 *   <li>a key is stable under its own rule, so the folded form a reader types reaches the entry filed
 *       under the spelling with diacritics;</li>
 *   <li>a Latin letter of those alphabets folds to plain ASCII, so an ordinary keyboard reaches every
 *       word of them; Cyrillic is read without its case and stays Cyrillic in full — an accent is
 *       only removed from a Latin letter, so `й` and `ї` stay letters of their own;</li>
 *   <li>every apostrophe folds away whichever codepoint wrote it, so one Ukrainian word has one key
 *       no matter which apostrophe the text or the keyboard carried.</li>
 * </ul>
 *
 * Nothing outside that scope is claimed. Over the rest of Unicode the two rules differ on 1 414
 * codepoints — none of them a letter of these alphabets, none of them in this corpus — for two
 * reasons that cannot be removed here: this Postgres's regular expressions have no {@code \p{L}}, and
 * its {@code [:alpha:]} is answered loosely by the image's C library.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class NormalizedTextMatchesTheSearchRule extends Specification {

    @Autowired
    private JdbcTemplate jdbc

    /**
     * The letters of the five alphabets, in both cases, as a reader finds them on a keyboard and as
     * the dictionary stores them. A language is listed with the letters it adds of its own; the plain
     * Latin ones are English's.
     */
    private static final Map<String, String> ALPHABETS = [
            kashubian: 'áăâäćéłńóòôûüźż' + 'ÁĂÂÄĆÉŁŃÓÒÔÛÜŹŻ',
            polish   : 'ąćęłńóśźż' + 'ĄĆĘŁŃÓŚŹŻ',
            english  : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ',
            german   : 'äöüßẞ' + 'ÄÖÜ',
    ]

    /**
     * What the corpus and these specs write: headwords and translations with their diacritics, the
     * fixture strings whose keys tests match, a cell as the corpus packed it, and the characters that
     * fold to nothing — an empty key being a decision rather than an accident, since no search reaches
     * a word that is only digits or punctuation.
     */
    private static final List<String> CASES = [
            'gòsc', 'kaszëbsczi', 'rôkòwaniów', 'nôlepszi',
            'żółw', 'gęś', 'mały', 'węgorz',
            'Straße', 'STRASSE', 'straße', 'Müller', 'gross',
            'Крим', 'КРИМ', 'крим',
            'йолка', 'Йолка', 'Алоїз', 'Алоїсій', 'Їжа', 'Ґедз',
            'мʼясо', 'м’ясо', 'м\'ясо', 'мясо',
            'Lizbonaƒ', 'ǅ', 'ĸ', 'ı', 'ﬁ', 'ǆ',
            'test_pl', 'translation_pl_test_1',
            'dom, drëdżi',
            '123', '?', '   ',
    ]

    /** The Ukrainian alphabet in both cases, as the corpus writes it and as its letters are read. */
    private static final String UK_LETTERS =
            'абвгдеежзіїийклмнопрстуфхцчшщьюяґ' +
                    'АБВГДЕЕЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯҐ'

    private static final List<String> EVERY_LETTER =
            ALPHABETS.values().collectMany { it.toList() } + UK_LETTERS.toList()

    private static final List<String> EVERY_INPUT = EVERY_LETTER + CASES

    @Unroll
    def "the SQL copy writes the key the application writes for '#input'"() {
        expect:
        normalize(input) == writtenInSql(input)

        where:
        input << EVERY_INPUT
    }

    @Unroll
    def "'#input' keeps its key when the key is read again, so either spelling reaches one entry"() {
        given:
        def key = normalize(input)

        expect:
        normalize(key) == key
        writtenInSql(key) == key

        where:
        input << EVERY_INPUT
    }

    @Unroll
    def "#language is reachable from an ASCII keyboard: every letter of it folds to plain letters"() {
        expect:
        letters.toList().each { letter ->
            assert normalize(letter) ==~ /[a-z]*/:
                    "$language writes '$letter' as '${normalize(letter)}', which a reader cannot type"
            assert writtenInSql(letter) == normalize(letter)
        }

        where:
        language   | letters
        'kashubian' | ALPHABETS.kashubian
        'polish'    | ALPHABETS.polish
        'english'   | ALPHABETS.english
        'german'    | ALPHABETS.german
    }

    def "Cyrillic is read without its case and stays Cyrillic"() {
        expect: "the three spellings of one word are one key, in both copies"
        ['Крим', 'КРИМ', 'крим'].every { normalize(it) == 'крим' && writtenInSql(it) == 'крим' }

        and: "it is not transliterated: the Latin spelling is another key, and says so"
        normalize('Krym') != normalize('Крим')
        writtenInSql('Krym') == normalize('Krym')

        and: "every letter of it keeps its own identity: case is the only fold, and an accent" +
             " leaves only a Latin letter, so й and ї never fall into и or і"
        UK_LETTERS.toList().every { letter ->
            def key = normalize(letter)
            assert key == letter.toLowerCase() && writtenInSql(letter) == key:
                    "Ukrainian '$letter' folded to '$key', which is another letter"
        }
        normalize('йолка') == 'йолка' && writtenInSql('йолка') == 'йолка'
        normalize('Алоїз') == 'алоїз' && writtenInSql('Алоїз') == 'алоїз'
    }

    def "one word keeps one key whichever apostrophe its text or its keyboard wrote"() {
        expect:
        ['мʼясо', 'м’ясо', 'м\'ясо', 'мясо'].every { word ->
            def key = normalize(word)
            assert key == 'мясо' && writtenInSql(word) == 'мясо':
                    "'$word' does not reach the key of 'мясо'"
        }
    }

    def "the sharp s is read as the two letters a reader types"() {
        expect:
        ['ß', 'ẞ', 'ss', 'SS'].every { writtenInSql(it) == normalize(it) }
        normalize('Straße') == 'strasse'
        normalize('STRASSE') == 'strasse'
        writtenInSql('Straße') == 'strasse'
    }

    /** The key the SQL copy writes, from the database the application's own migrations built. */
    private String writtenInSql(String value) {
        jdbc.queryForObject('select public.normalize_text(?)', String, value)
    }
}
