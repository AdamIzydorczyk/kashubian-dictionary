package tk.aizydorczyk.kashubian.wordform

import groovy.json.JsonOutput
import groovy.json.JsonSlurper
import jakarta.validation.ConstraintValidatorContext
import kotlin.jvm.JvmClassMappingKt
import kotlin.reflect.full.KClasses
import org.junit.runner.RunWith
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ContextConfiguration
import org.springframework.test.context.jdbc.Sql
import org.springframework.test.context.jdbc.SqlGroup
import org.springframework.test.context.junit4.SpringRunner
import tools.jackson.databind.ObjectMapper
import tk.aizydorczyk.kashubian.BaseTest
import tk.aizydorczyk.kashubian.TestConfig
import tk.aizydorczyk.kashubian.entry.out.command.KashubianEntryDto
import tk.aizydorczyk.kashubian.entry.out.validators.CorrectVariationJsonFormatByPartOfSpeechSubTypeValidator
import tk.aizydorczyk.kashubian.entry.out.values.AdjectivePronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdjectiveVariation
import tk.aizydorczyk.kashubian.entry.out.values.AdverbVariation
import tk.aizydorczyk.kashubian.entry.out.values.LemmaVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounPronounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NounVariation
import tk.aizydorczyk.kashubian.entry.out.values.NumeralVariation
import tk.aizydorczyk.kashubian.entry.out.values.VerbVariation
import tk.aizydorczyk.kashubian.persistence.out.entry.values.PartOfSpeechSubType

import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.AFTER_TEST_METHOD
import static org.springframework.test.context.jdbc.Sql.ExecutionPhase.BEFORE_TEST_METHOD
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import static tk.aizydorczyk.kashubian.shared.AnnotationConstants.KASHUBIAN_ENTRY_PATH

/**
 * The vocabulary of a paradigm is data (VARIATION_PLAN.md P3, D3): `form_slot` says what a slot is,
 * `paradigm_sub_type` says which part of speech is described by which paradigm, and the two
 * constraints over `word_form.slot` make a form row mean something — the slot must be a name that
 * exists, and it must belong to the part of speech of the entry that holds it (F4).
 *
 * That data is generated from the model classes by `scripts/generate-form-slots.sh`, so everything
 * here is the parity that keeps the two from drifting apart (F8): reflecting over those classes must
 * yield exactly the rows that are in the database, described and ordered the same way; and the
 * paradigm a part of speech is described by must be the one its variation is really read as. The
 * second one is not a tautology: the validator picks the class in a `when` no query can see, and the
 * only way to know which class it picked is the message it answers with.
 */
@RunWith(SpringRunner.class)
@SpringBootTest(classes = [TestConfig.class])
@AutoConfigureMockMvc
@ContextConfiguration(initializers = TestConfig.Initializer.class)
class InflectionVocabularyTest extends BaseTest {

    /** The package whose classes are a group of forms — everything else a property holds is a form. */
    private static final String VALUES_PACKAGE = 'tk.aizydorczyk.kashubian.entry.out.values'

    /** An entry the REST contract accepts; only its part of speech is of interest here. */
    private static final String VERB_BODY = "json/post_entry_verb_body.json"

    /**
     * The model class describing each paradigm — a second copy of the map the generator keeps, on
     * purpose: the specs below hold the *validator* against the vocabulary rather than against this
     * map, so the two copies of the map are compared with each other instead of assumed equal.
     */
    private static final Map<Class, String> PARADIGM_OF_CLASS = [
            (NounVariation)             : "noun",
            (VerbVariation)             : "verb",
            (AdjectiveVariation)        : "adjective",
            (NumeralVariation)          : "numeral",
            (NounPronounVariation)      : "noun_pronoun",
            (AdjectivePronounVariation) : "adjective_pronoun",
            (AdverbVariation)           : "adverb",
    ].asImmutable()

    /** A message naming the class the validator read a variation as, per paradigm. */
    private static final Map<String, String> MESSAGE_OF_PARADIGM = [
            noun              : "INCORRECT_NOUN_VARIATION_JSON_FORMAT",
            verb              : "INCORRECT_VERB_VARIATION_JSON_FORMAT",
            adjective         : "INCORRECT_ADJECTIVE_VARIATION_JSON_FORMAT",
            numeral           : "INCORRECT_NUMERAL_VARIATION_JSON_FORMAT",
            noun_pronoun      : "INCORRECT_NOUN_PRONOUN_VARIATION_JSON_FORMAT",
            adjective_pronoun : "INCORRECT_ADJECTIVE_PRONOUN_VARIATION_JSON_FORMAT",
            adverb            : "INCORRECT_ADVERB_VARIATION_JSON_FORMAT",
            // the parts of speech that hold no inflection are read as the lemma paradigm, and that
            // class refuses anything the word itself does not have (SENSE_PLAN.md D5)
            lemma             : "INCORRECT_LEMMA_VARIATION_JSON_FORMAT",
    ].asImmutable()

    /**
     * The fields every paradigm class declares: not part of any inflection, a family of the word
     * itself — `variant` since SENSE_PLAN.md D5. The generator attaches such a family to the
     * vocabulary once, under `lemma`, the one paradigm every part of speech is described by (where
     * `word` lives for the same reason); this spec mirrors that rule rather than trusting the rows,
     * because the parity below is only worth having if both sides reach it from the classes.
     */
    private static final Set<String> FAMILIES_OF_THE_WORD = PARADIGM_OF_CLASS.keySet().collect { type ->
        propertiesOf(type).collect { it.name } as Set
    }.inject { both, fields -> both.intersect(fields) as Set } as Set

    /** The sub types whose variation is the degrees of comparison: what `adverb` shares with them. */
    private static final List SHARED_WITH_ADVERB = [
            'INFLECTIV_ADJECTIVE', 'UNINFLECTIV_ADJECTIVE', 'INFLECTIV_NUMERAL', 'UNINFLECTIV_NUMERAL',
    ].asImmutable()

    @Autowired
    private JdbcTemplate jdbc

    @Autowired
    private ObjectMapper objectMapper

    @Autowired
    private CorrectVariationJsonFormatByPartOfSpeechSubTypeValidator validator

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the slots of the vocabulary are the fields of the model classes, as they declare them"() {
        given: "every slot the classes declare, reached by reflecting over them"
        def declared = slotsOfTheClasses()

        when: "every slot the database holds"
        def stored = slotsOfTheDatabase()

        then: "they are the same slots of the same paradigms, labelled and ordered the same way: a " +
                "paradigm class changed without regenerating the vocabulary, or a row edited by hand, " +
                "fails here (F8)"
        stored == declared
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the paradigm a part of speech is described by is the one its variation is read as"() {
        given: "the vocabulary as the migration wrote it, and one probe per paradigm that can be " +
                "probed: a root slot only that paradigm declares, spelled wrong for the class that " +
                "knows it"
        def probes = uniqueRootSlots(rootSlotsOfEachParadigm())

        when: "the validator is asked what it reads a variation as, for every part of speech"
        def readAs = subTypesReadAsEachParadigm(probes)

        then: "the two answers are the same rows - the validator's `when`, which no query can see, and " +
                "paradigm_sub_type, which the constraints over word_form depend on (F8)"
        def disagreeing = paradigmsTheValidatorAnswersDifferently(
                readAs.findAll { paradigm, subTypes -> paradigm != 'lemma' })
        disagreeing == []
        and: "the parts of speech that hold no paradigm are the ones the vocabulary gives only their " +
                "word, and the validator refuses a variation for exactly those (D6)"
        readAs['lemma'] == subTypesWithNoParadigm()
        and: "and every part of speech the application knows is known to the vocabulary"
        subTypesOfEachParadigm().keySet() == PartOfSpeechSubType.values().collect { it.name() } as Set
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a variation is refused as the paradigm the vocabulary assigns to that part of speech"() {
        when: "the validator is probed with the keys of the paradigm the vocabulary assigns to each " +
                "part of speech, and with the keys of the others"
        def paradigmOf = paradigmOfEachSubType()
        def roots = rootSlotsOfEachParadigm()

        then: "a key the paradigm of a part of speech knows is refused as that paradigm - which holds " +
                "only because the vocabulary knows the same keys the model class does (F8)"
        def ownKeysRefused = ownParadigmKeysNotRefused(paradigmOf, roots)
        ownKeysRefused == []

        and: "a key its paradigm does not declare is refused, as the entry's own paradigm - what the " +
                "vocabulary lists is exactly what the API accepts (F8). Measured, not assumed: whether a " +
                "mapper ignores an unknown key is its own choice, and this one does not"
        def foreignKeysAccepted = foreignParadigmKeysAccepted(paradigmOf)
        foreignKeysAccepted == []

        and: "the parts of speech holding no inflection are read as the lemma paradigm - a case " +
                "table is refused as that, not as a blank the validator decides about by hand (D5)"
        def notReadAsLemma = partsOfSpeechWithoutInflectionNotReadAsLemma(paradigmOf, roots)
        notReadAsLemma == []
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "what a probe cannot tell apart is recorded rather than smoothed over"() {
        when: "the root slots of each paradigm, and the ones more than one paradigm declares"
        def roots = rootSlotsOfEachParadigm()
        def shared = sharedRootSlots(roots)

        then: "`adverb` has no key of its own: its three fields are fields of the adjective and the " +
                "numeral classes too. So no probe can tell the validator's adverb branch from their " +
                "branches - the spec above proves the mapping for the six paradigms that do have a key " +
                "of their own, and what is left is recorded rather than smoothed over: the variation of " +
                "adverb is accepted by its own sub type and by the four that share those fields, and " +
                "that is all a probe can say about it"
        def adverbRoots = roots['adverb']
        shared.keySet().containsAll(adverbRoots)
        def rejected = adverbVariationRejectedBySubTypesSharingIt()
        rejected == []
        and: "every other paradigm has a key no other paradigm declares, so it is provable"
        def unprovable = paradigmsWithoutAKeyOfTheirOwn(roots)
        unprovable == ['adverb']
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the headword is a slot of the vocabulary, and every part of speech has it"() {
        when: "the slots of the lemma paradigm"
        def lemma = jdbc.queryForList("""
            select fs.slot, fs.label_key, fs.render_kind, fsp.ordering
              from form_slot fs
                       join form_slot_paradigm fsp on fsp.slot = fs.slot
             where fsp.paradigm = 'lemma'
        """)

        then: "it is the entry's word, and it needs no label because the entry is named by it (D6)"
        def headword = lemma.find { it.slot == 'word' }
        headword != null
        headword.ordering == 0
        headword.label_key == ''
        headword.render_kind == 'text'
        and: "and the lemma paradigm holds nothing else but the family every paradigm class declares " +
                "about the word (SENSE_PLAN.md D5), stated once: this is the paradigm every part of " +
                "speech is described by, so a family attached to the inflection paradigms as well would " +
                "be answered twice for every inflected one (measured before this rule: two `variant` " +
                "rows with two orders for `CONJUGATION_I`)"
        lemma.collect { it.slot }.sort() == ['variant', 'variant.spelling', 'variant.spellingSecond',
                                             'variant.spellingThird', 'word']

        and: "every part of speech the entry table can hold has that slot - which is what lets the " +
                "search that finds an entry by a form also find it by its word, in one predicate (D6)"
        def ofEveryKind = jdbc.queryForList("""
            select distinct part_of_speech_sub_type as sub_type from kashubian_entry
        """).collect { it.sub_type } as Set
        def withTheWord = jdbc.queryForList("""
            select sub_type from paradigm_sub_type where paradigm = 'lemma'
        """).collect { it.sub_type } as Set
        ofEveryKind.isEmpty() || ofEveryKind.every { withTheWord.contains(it) }
        withTheWord.size() == PartOfSpeechSubType.values().length
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a form cannot name a slot that means nothing"() {
        given: "an entry of a part of speech that has a paradigm"
        createEntryOfSubType('psow', 'NOUN', 'MASCULINE')

        when: "a row names a slot the vocabulary has never heard of"
        jdbc.update('insert into word_form (kashubian_entry_id, slot, form, normalized_form) ' +
                'values (1, ?, ?, ?)', 'nounVariation.genitivePluralis', 'psow', 'psow')

        then: "it is refused: the slot of a form row is a foreign key now, not free text (F4)"
        thrown(DataIntegrityViolationException)
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "a form of one part of speech is not a form of another"() {
        given: "an entry of a masculine noun"
        createEntryOfSubType('robic', 'NOUN', 'MASCULINE')

        when: "it holds a slot that belongs to a verb - and the slot exists, so this is not the foreign key"
        jdbc.update('insert into word_form (kashubian_entry_id, slot, form, normalized_form) ' +
                'values (1, ?, ?, ?)', 'infinitive', 'robic', 'robic')

        then: "it is refused: the forms of an entry are the forms of that entry's part of speech, an " +
                "invariant no jsonb column could state (F4). Named, because it is the constraint " +
                "trigger that says it, not a key - and deferred to the end of the transaction, " +
                "because the store writes an entry's rows one at a time"
        def error = thrown(org.springframework.dao.DataAccessException)
        error.message.contains('the form of slot infinitive is not a form of a MASCULINE entry')
    }

    @SqlGroup([
            @Sql(scripts = "/sql/clear.sql", executionPhase = BEFORE_TEST_METHOD),
            @Sql(scripts = "/sql/clear.sql", executionPhase = AFTER_TEST_METHOD)
    ])
    def "the vocabulary says what the forms of a part of speech are called and in what order"() {
        when: "the slots of a masculine noun, as a client is answered them"
        def slots = jdbc.queryForList("""
            select slot, label_key, render_kind, ordering
              from applicable_form_slot
             where sub_type = 'MASCULINE'
        """)

        then: "the case table, in the order the model declares it, labelled from the keys the admin " +
                "editor already has (F3)"
        slots.find { it.slot == 'nounVariation' }.label_key == 'SECTION_INFLECTION'
        slots.find { it.slot == 'nounVariation' }.render_kind == 'section'
        def caseTable = slots.findAll { it.slot.startsWith('nounVariation.') }
        caseTable.size() == 14
        caseTable.every { it.render_kind == 'text' }
        caseTable.find { it.slot == 'nounVariation.genitivePlural' }.label_key == 'CASE_GENITIVE.NUMBER_PLURAL'
        caseTable.find { it.slot == 'nounVariation.nominative' }.ordering <
                caseTable.find { it.slot == 'nounVariation.genitive' }.ordering

        and: "a form of another part of speech is not among them, and the entry's word is"
        slots.every { it.slot != 'infinitive' }
        slots.find { it.slot == 'word' }.label_key == ''

        and: "the same slot is ordered differently where its other paradigm asks it differently - which " +
                "is why the order belongs to the pair and not to the slot"
        def superlatives = jdbc.queryForList("""
            select fsp.paradigm, fsp.ordering
              from form_slot_paradigm fsp
                       join paradigm_sub_type pst on pst.paradigm = fsp.paradigm
             where fsp.slot = 'superlative'
               and pst.sub_type in ('ADVERB', 'INFLECTIV_ADJECTIVE')
        """).collectEntries { [(it.paradigm): it.ordering] }
        superlatives.size() == 2
        superlatives['adverb'] != superlatives['adjective']
    }

    // --- the two sides of the parity -------------------------------------------------------------

    /** Every slot the model classes declare, by paradigm: what it is, and where the paradigm asks it. */
    private static Map<String, Map<String, List>> slotsOfTheClasses() {
        def slots = new TreeMap<String, Map<String, List>>()
        PARADIGM_OF_CLASS.each { type, paradigm ->
            slots[paradigm] = new TreeMap<String, List>()
            walk(type, '', slots[paradigm], 0, true)
        }
        // the lemma paradigm: the headword, and what every class declares about the word itself
        // (SENSE_PLAN.md D5) - one family, stated once, going on from the headword's position
        def lemma = new TreeMap<String, List>([('word'): ['text', 0]])
        walk(LemmaVariation, '', lemma, 1)
        slots['lemma'] = lemma
        return slots
    }

    /**
     * One model class, in the order its properties are declared — the order Kotlin's own reflection
     * reports them, and the order the generator read the source in. A property whose type is another
     * class of `entry/out/values` groups the forms under it, an enum-valued one is a choice, anything
     * else is a text a form holds. The index is the place among its siblings, which is the order a
     * client is answered the paradigm in; `firstPosition` is for a paradigm whose first row is not a
     * field of a class - the headword - and `skipFamiliesOfTheWord` applies the one rule the
     * generator applies: a field every paradigm class declares is stated under `lemma`, not here.
     */
    private static void walk(Class type, String prefix, Map<String, List> into,
                             int firstPosition = 0, boolean skipFamiliesOfTheWord = false) {
        propertiesOf(type).eachWithIndex { property, position ->
            position += firstPosition
            if (skipFamiliesOfTheWord && prefix == '' && FAMILIES_OF_THE_WORD.contains(property.name)) {
                return
            }
            def declared = declaredTypeOf(property.returnType.classifier)
            def slot = prefix + property.name
            if (declared?.package?.name == VALUES_PACKAGE && !declared.enum) {
                into[slot] = ['section', position]
                walk(declared, "$slot.", into, 0, skipFamiliesOfTheWord)
            } else {
                into[slot] = [declared?.enum ? 'choice' : 'text', position]
            }
        }
    }

    /** The properties of a model class, in the order it declares them. */
    private static List propertiesOf(Class type) {
        KClasses.getDeclaredMemberProperties(JvmClassMappingKt.getKotlinClass(type))
    }

    /** The class a declared type names, or null when it is a type variable or a wildcard. */
    private static Class declaredTypeOf(Object classifier) {
        classifier instanceof kotlin.reflect.KClass ? JvmClassMappingKt.getJavaClass(classifier) : null
    }

    /**
     * A variation the model class of a paradigm accepts: every field of it filled with an empty value
     * of its own kind. What the validator is asked with, when the one thing being asked is whether it
     * ignores a key the class does not declare.
     */
    private static Map variationTheClassAccepts(String paradigm) {
        variationTheClassOfAccepts(classOfParadigm(paradigm))
    }

    private static Map variationTheClassOfAccepts(Class type) {
        propertiesOf(type).collectEntries { property ->
            def declared = declaredTypeOf(property.returnType.classifier)
            def value = declared == null ? null
                    : declared.package?.name == VALUES_PACKAGE && !declared.enum ? variationTheClassOfAccepts(declared)
                    : declared.enum ? declared.enumConstants[0] : ''
            [(property.name): value]
        }
    }

    /** The model class a paradigm is described by - the other side of the map the generator keeps. */
    private static Class classOfParadigm(String paradigm) {
        PARADIGM_OF_CLASS.find { type, named -> named == paradigm }.key
    }

    /** Every slot the database holds, in the same shape, so the two can be compared as maps. */
    private Map<String, Map<String, List>> slotsOfTheDatabase() {
        def slots = new TreeMap<String, Map<String, List>>()
        // the `@Sql` scripts of this spec clear the dictionary's data, not the vocabulary: this reads
        // the generated rows themselves, with no entry involved
        jdbc.queryForList("""
            select ip.name as paradigm, fs.slot, fs.render_kind, fsp.ordering
              from inflection_paradigm ip
                       join form_slot_paradigm fsp on fsp.paradigm = ip.name
                       join form_slot fs on fs.slot = fsp.slot
        """).each { row ->
            slots.computeIfAbsent(row.paradigm) { new TreeMap<String, List>() }[row.slot] =
                    [row.render_kind, row.ordering as int]
        }
        return slots
    }

    // --- reading the validator's answer ----------------------------------------------------------

    /**
     * For every paradigm a probe can name, the parts of speech the validator reads a variation as
     * that paradigm, reached through the message it answers with. `lemma` is probed with a name
     * outside the one family its class declares: since SENSE_PLAN.md D5 it is a class like every
     * other, and an unknown key is what tells its message apart.
     */
    private Map<String, Set> subTypesReadAsEachParadigm(Map<String, String> uniqueRoots) {
        def variations = uniqueRoots.collectEntries { paradigm, root ->
            [(paradigm): [(root): [(root): 'not an object']]]
        }
        variations['lemma'] = ['anyKeyAtAll': 'not an object']
        variations.collectEntries { paradigm, variation ->
            def readAs = PartOfSpeechSubType.values().findAll { subType ->
                messagesFor(subType, variation) == [MESSAGE_OF_PARADIGM[paradigm]]
            }.collect { it.name() } as Set
            [(paradigm): readAs]
        }
    }

    /** The paradigms a probe named whose validator answer is not the rows the vocabulary states. */
    private List paradigmsTheValidatorAnswersDifferently(Map<String, Set> readAs) {
        readAs.findAll { paradigm, subTypes -> subTypes != subTypesOfParadigm(paradigm) }
                .collect { paradigm, subTypes ->
                    "$paradigm: the validator reads a variation as it for $subTypes, while the " +
                            "vocabulary describes ${subTypesOfParadigm(paradigm)} by it"
                }
    }

    /** Every (sub type, slot) whose own paradigm's key the validator failed to refuse as that paradigm. */
    private List ownParadigmKeysNotRefused(Map paradigmOf, Map roots) {
        def wrong = []
        PartOfSpeechSubType.values().each { subType ->
            def own = paradigmOf[subType.name()]
            if (own == 'lemma') {
                return
            }
            roots[own].each { root ->
                if (messagesFor(subType, [(root): [(root): 'not an object']]) != [MESSAGE_OF_PARADIGM[own]]) {
                    wrong << "$subType was not read as $own for the $root its paradigm holds"
                }
            }
        }
        return wrong
    }

    /**
     * Every (sub type, slot) whose key belongs to another paradigm and the validator did not refuse as
     * the entry's own paradigm — the claim being that the vocabulary and the accepted keys are the
     * same set (F8). The variation is otherwise the one its own class accepts, so the key is the only
     * thing asked.
     */
    private List foreignParadigmKeysAccepted(Map paradigmOf) {
        def accepted = []
        PartOfSpeechSubType.values().each { subType ->
            def own = paradigmOf[subType.name()]
            if (own == 'lemma') {
                return
            }
            def ownVariation = variationTheClassAccepts(own)
            foreignRoots(own).each { root ->
                def messages = messagesFor(subType, ownVariation + [(root): 'not an object'])
                if (messages != [MESSAGE_OF_PARADIGM[own]]) {
                    accepted << "$subType accepted $root while read as $own: $messages"
                }
            }
        }
        return accepted
    }

    /** The root slots the vocabulary declares for other paradigms and not for this one. */
    private List foreignRoots(String own) {
        def roots = rootSlotsOfEachParadigm()
        roots.keySet().findAll { it != own }
                .collectMany { other -> roots[other] }
                .findAll { !roots[own].contains(it) }
                .unique()
    }

    /** The parts of speech that hold no inflection and were not read as the lemma paradigm. */
    private List partsOfSpeechWithoutInflectionNotReadAsLemma(Map paradigmOf, Map roots) {
        def unrefused = []
        PartOfSpeechSubType.values().findAll { paradigmOf[it.name()] == 'lemma' }.each { subType ->
            if (messagesFor(subType, [(roots['noun'].first()): 'not an object']) !=
                    [MESSAGE_OF_PARADIGM['lemma']]) {
                unrefused << "$subType holds no inflection and was not read as the lemma paradigm"
            }
        }
        return unrefused
    }

    /**
     * The parts of speech that do not accept the variation of `adverb`, though their model classes
     * declare the same three fields. The point is that this one variation is accepted by several parts
     * of speech — which is exactly why no probe can answer which of them the validator read it as.
     */
    private List adverbVariationRejectedBySubTypesSharingIt() {
        def variation = variationTheClassAccepts('adverb')
        (['ADVERB'] + SHARED_WITH_ADVERB).findAll { name ->
            messagesFor(PartOfSpeechSubType.valueOf(name), variation) != []
        }
    }

    /** The paradigms with no key of their own to probe - the ones a probe cannot prove anything about. */
    private static List paradigmsWithoutAKeyOfTheirOwn(Map roots) {
        PARADIGM_OF_CLASS.values().findAll { !uniqueRootSlots(roots)[it] }
    }

    /**
     * What the validator answers for one part of speech and one variation: the messages it builds, or
     * an empty list when it found nothing to refuse. The context is the two interfaces it calls, as
     * closures over a list, so the messages are collected where they are produced.
     */
    private List messagesFor(PartOfSpeechSubType subType, Map variation) {
        def messages = []
        def builder = [
                addConstraintViolation: { -> null },
        ] as ConstraintValidatorContext.ConstraintViolationBuilder
        def context = [
                disableDefaultConstraintViolation  : { -> null },
                buildConstraintViolationWithTemplate: { String message -> messages << message; builder },
        ] as ConstraintValidatorContext
        def node = objectMapper.readTree(JsonOutput.toJson(variation))
        // the DTO is a Kotlin data class whose required parameters leave it one constructor
        validator.isValid(new KashubianEntryDto(null, null, false, null, subType, node, null, [], []), context)
        return messages
    }

    // --- the vocabulary as the migration wrote it ------------------------------------------------

    /** Which paradigms each part of speech is described by; those with none come from `lemma` only. */
    private Map<String, List<String>> subTypesOfEachParadigm() {
        def described = jdbc.queryForList('select sub_type, paradigm from paradigm_sub_type ' +
                'order by sub_type, paradigm')
                .groupBy { it.sub_type }
                .collectEntries { subType, rows -> [(subType): rows.collect { it.paradigm }] }
        PartOfSpeechSubType.values().collectEntries { [(it.name()): described[it.name()] ?: []] } as TreeMap
    }

    /** The one paradigm describing each part of speech, or `lemma` for the ones that hold no forms. */
    private Map<String, String> paradigmOfEachSubType() {
        subTypesOfEachParadigm().collectEntries { subType, paradigms ->
            [(subType): (paradigms - 'lemma').find { true } ?: 'lemma']
        } as TreeMap
    }
    /** The parts of speech the vocabulary says are described by this paradigm. */
    private Set subTypesOfParadigm(String paradigm) {
        jdbc.queryForList('select sub_type from paradigm_sub_type where paradigm = ?', paradigm)
                .collect { it.sub_type } as Set
    }

    /** The parts of speech the vocabulary gives no inflection - only their word and its variants. */
    private Set subTypesWithNoParadigm() {
        subTypesOfEachParadigm().findAll { subType, paradigms -> paradigms == ['lemma'] }.keySet()
    }

    /** The top-level slots of each paradigm: the keys that tell one paradigm's class from another's. */
    private Map<String, List<String>> rootSlotsOfEachParadigm() {
        jdbc.queryForList("""
            select fsp.paradigm, fs.slot
              from form_slot fs
                       join form_slot_paradigm fsp on fsp.slot = fs.slot
             where fs.slot not like '%.%'
             order by fsp.paradigm, fsp.ordering
        """).groupBy { it.paradigm }.collectEntries { paradigm, rows ->
            [(paradigm): rows.collect { it.slot }]
        }
    }

    /** A root slot no other paradigm declares, per paradigm: the probe that tells its class apart. */
    private static Map<String, String> uniqueRootSlots(Map<String, List<String>> roots) {
        def shared = sharedRootSlots(roots)
        roots.collectEntries { paradigm, slots ->
            [(paradigm): slots.find { !shared.containsKey(it) }]
        }.findAll { paradigm, probe -> probe != null }
    }

    /** The root slots more than one paradigm declares: what their model classes have in common. */
    private static Map<String, List<String>> sharedRootSlots(Map<String, List<String>> roots) {
        roots.values().flatten().groupBy { it }.findAll { slot, occurs -> occurs.size() > 1 }
    }

    // --- an entry without the REST contract, for the constraints ---------------------------------

    /**
     * A noun entry, written through the REST contract like the other word-form specs write one, so
     * the schema's own rules (an entry has a meaning, its word is a form row) are satisfied by the
     * same path the application uses.
     */
    private void createEntryOfSubType(String word, String partOfSpeech, String subType) {
        def body = new JsonSlurper().parseText(asJsonString(VERB_BODY)) as Map
        body.word = word
        body.partOfSpeech = partOfSpeech
        body.partOfSpeechSubType = subType
        body.remove('variation')
        mockMvc.perform(prepareRequest(post(KASHUBIAN_ENTRY_PATH), JsonOutput.toJson(body)))
                .andExpect(status().isCreated())
    }
}
