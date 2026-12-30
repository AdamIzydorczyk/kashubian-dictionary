#!/usr/bin/env bash
# Regenerates the migration that makes the inflection vocabulary data
# (VARIATION_PLAN.md D3: F3, F4, F8) - inflection_paradigm, paradigm_sub_type,
# form_slot, form_slot_paradigm, the foreign key from word_form.slot, and the
# trigger that rejects a form row whose slot is not a form of its entry's part
# of speech.
#
# It writes the follow-up vocabulary migration too (SENSE_PLAN.md D5: the spelling
# variants). V1_0_14 is applied history - Flyway refuses a database whose applied
# migration changed - so rows added after it cannot go into that file. The split
# is not a list kept by hand: whatever the file on disk already inserts stays in
# it, byte for byte, and what it does not is the follow-up. Re-running this script
# changes nothing until a model class does.
#
# The vocabulary is generated, not written: its source is the model classes in
# entry/out/values/*.kt, the same classes the REST validator
# (CorrectVariationJsonFormatByPartOfSpeechSubType) accepts per part of speech.
# Two specs keep the generated file and those classes equal (F8), so running this
# is only needed when a model class changes - and the migration it writes is
# never edited by hand.
#
# The label keys are the existing i18n keys of the frontend (../dictionary-fe,
# src/app/modules/shared/i18n/dict.en.ts). The admin editor's field tables are
# the third copy of this vocabulary (F3) and P4 deletes them, so the labels move
# here rather than being invented again; a key that is not in that dictionary
# stops the script.
#
# Optional: pass a psql connection string, or set SLOT_CHECK_DSN, to compare the
# vocabulary against the slots a real database holds. A vocabulary that is not a
# superset of the corpus is a bug in this script, never in the data.
#
# Without psql on this machine, set SLOT_CORPUS_FILE to the slots themselves, one
# per line - that is what the corpus is read as:
#   docker exec kas-db psql -U kas -d kas_prod_move -Atc \
#     'select distinct slot from public.word_form' > /tmp/opencode/slots.txt
# The file wins over the connection string when both are given.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VALUES_DIR="$REPO_ROOT/kashubian/modules/context/kashubian-entry/out/src/main/kotlin/tk/aizydorczyk/kashubian/entry/out/values"
OUT_FILE="$REPO_ROOT/kashubian/modules/persistence/impl/src/main/resources/db/migration/V1_0_14__inflection_vocabulary.sql"
# Vocabulary rows added after V1_0_14 have to be a migration of their own, because an applied one
# cannot change. The name is not derived from the data: Flyway addresses migrations by version, so
# a new family of slots is a new name here, written down at the moment it is added.
FOLLOW_UP_FILE="$REPO_ROOT/kashubian/modules/persistence/impl/src/main/resources/db/migration/V1_0_23__variant_spelling_vocabulary.sql"
I18N_KEYS="$REPO_ROOT/../dictionary-fe/src/app/modules/shared/i18n/dict.en.ts"

python3 - "$VALUES_DIR" "$OUT_FILE" "$FOLLOW_UP_FILE" "${I18N_KEYS}" "${1:-${SLOT_CHECK_DSN:-}}" "${SLOT_CORPUS_FILE:-}" <<'PY'
import os
import re
import sys

values_dir, out_file, follow_up_file, i18n_file, check_dsn, corpus_file = sys.argv[1:7]

# --- the source of the vocabulary: the model classes --------------------------

CLASS = re.compile(r"(?:data )?class (\w+)\s*\((.*?)\)\s*(?=\n(?:data |enum )?class|\Z)", re.S)
FIELD = re.compile(r"val (\w+): ([\w.]+)\??")
ENUM = re.compile(r"enum class (\w+)", re.M)

classes, enums = {}, set()
for name in sorted(os.listdir(values_dir)):
    source = open(f"{values_dir}/{name}", encoding="utf-8").read()
    for match in CLASS.finditer(source):
        classes[match.group(1)] = FIELD.findall(match.group(2))
    enums.update(ENUM.findall(source))

def is_group(field_type):
    """A field whose type is another model class is a group of forms, not a form."""
    return field_type in classes

for class_name, fields in classes.items():
    names = [field for field, _ in fields]
    if len(names) != len(set(names)):
        sys.exit(f"{class_name} declares a field twice")
    if not fields:
        sys.exit(f"{class_name}: no fields parsed - the parser missed something")

# --- the shape of a paradigm, as the REST validator implements it -------------

PARADIGM_OF_CLASS = {
    "NounVariation": "noun",
    "VerbVariation": "verb",
    "AdjectiveVariation": "adjective",
    "NumeralVariation": "numeral",
    "NounPronounVariation": "noun_pronoun",
    "AdjectivePronounVariation": "adjective_pronoun",
    "AdverbVariation": "adverb",
}
# Which part of speech sub type the validator describes with which class: its
# `when`, kept here by hand on purpose. Comparing the two is one of the parity
# specs (F8); a parser reading it out of the source would compare a thing with
# itself.
SUB_TYPES_OF_PARADIGM = {
    "noun": ["MASCULINE", "FEMININE", "NEUTER", "PLURAL_MASCULINE", "NON_MASCULINE"],
    "verb": ["CONJUGATION_I", "CONJUGATION_II", "CONJUGATION_III", "CONJUGATION_IV"],
    "adjective": ["INFLECTIV_ADJECTIVE", "UNINFLECTIV_ADJECTIVE"],
    "numeral": ["INFLECTIV_NUMERAL", "UNINFLECTIV_NUMERAL"],
    "noun_pronoun": ["NOUN_PRONOUN"],
    "adjective_pronoun": ["ADJECTIVE_PRONOUN"],
    "adverb": ["ADVERB"],
}
# The parts of speech whose entries hold no inflection at all, described by
# `lemma` alone - the paradigm of the word itself (D6), which every entry has.
# Since D5 "no inflection" is not "no forms": LemmaVariation is the class saying
# what such an entry's variation holds, and the validator reads it as it reads
# any other.
NO_PARADIGM_SUB_TYPES = ["NUMERAL_PRONOUN", "ADVERB_PRONOUN", "PREPOSITION", "CONJUNCTION",
                         "INTERJECTION", "PARTICLE"]
LEMMA = "lemma"
SUB_TYPES_OF_PARADIGM[LEMMA] = sorted(
    {s for group in SUB_TYPES_OF_PARADIGM.values() for s in group} | set(NO_PARADIGM_SUB_TYPES))

# --- labels: the frontend's existing i18n keys, by its own patterns ----------

CASES = ["nominative", "genitive", "dative", "accusative", "instrumental", "locative", "vocative"]
PERSONS = {"first": "PERSON_FIRST", "second": "PERSON_SECOND", "third": "PERSON_THIRD"}
SINGULAR_GENDER = {"Masculine": "SUB_MASCULINE", "Feminine": "SUB_FEMININE", "Neuter": "SUB_NEUTER"}
# The two plural genders, spelled as the field names spell them: a case table
# says `genitivePluralMasculine`, a person table `firstPersonPluralMasculine`.
PLURAL_GENDER = {"PluralMasculine": "SUB_PLURAL_MASCULINE", "Masculine": "SUB_PLURAL_MASCULINE",
                 "NonMasculine": "SUB_NON_MASCULINE"}
FORMS = {"First": "VARIATION_FORM_1", "Second": "VARIATION_FORM_2", "Third": "VARIATION_FORM_3"}

def case_field_labels(field, gendered):
    """VariationByCases / VariationByCasesAllGenderTypes: case, number, (gender)."""
    case = next((c for c in CASES if field.startswith(c)), None)
    if case is None:
        return None
    suffix = field[len(case):]
    if not gendered:
        if suffix == "":
            return ["CASE_" + case.upper(), "NUMBER_SINGULAR"]
        if suffix == "Plural":
            return ["CASE_" + case.upper(), "NUMBER_PLURAL"]
        return None
    # a gendered case table is singular m/f/n plus plural masculine/non-masculine
    if suffix in SINGULAR_GENDER:
        return ["CASE_" + case.upper(), "NUMBER_SINGULAR", SINGULAR_GENDER[suffix]]
    if suffix in PLURAL_GENDER:
        return ["CASE_" + case.upper(), "NUMBER_PLURAL", PLURAL_GENDER[suffix]]
    return None

def person_field_labels(field, shape):
    """VariationByPersons and its two gender-typed variants, as the editor labels them."""
    match = re.fullmatch(r"(first|second|third)Person(.*)", field)
    if match is None:
        return None
    person, suffix = PERSONS[match.group(1)], match.group(2)
    if suffix == "Singular":
        return [person, "NUMBER_SINGULAR"]
    if suffix in SINGULAR_GENDER:
        return [person, "NUMBER_SINGULAR", SINGULAR_GENDER[suffix]]
    if suffix == "Plural":
        return [person, "NUMBER_PLURAL"]
    if shape == "persons":
        match = re.fullmatch(r"Plural(First|Second)", suffix)
        return [person, "NUMBER_PLURAL", FORMS[match.group(1)]] if match else None
    if shape == "persons_extended":
        # one of its second-person plurals is named form-before-gender
        match = re.fullmatch(r"PluralSecond(Masculine|NonMasculine)", suffix)
        if match:
            return [person, "NUMBER_PLURAL", PLURAL_GENDER[match.group(1)], "VARIATION_FORM_2"]
    # a plural gender, optionally one of the numbered forms: `...PluralMasculineFirst`,
    # and `...NonMasculineSecond`, which says no `Plural` because it has no singular
    match = re.fullmatch(r"(?:Plural)?(Masculine|NonMasculine)(?:(First|Second|Third))?", suffix)
    if match is None:
        return None
    labels = [person, "NUMBER_PLURAL", PLURAL_GENDER[match.group(1)]]
    if match.group(2):
        labels.append(FORMS[match.group(2)])
    return labels

# A field that is in no case or person table: the key the editor uses for it
# today. `gerundiumGrammaticalType` is the only field whose value is a name from
# a closed set (the GerundiumGrammaticalType enum), so it is a choice.
FIELD_KEYS = {
    "base": ["ADJ_DEGREE_BASE"], "comparative": ["ADJ_DEGREE_COMPARATIVE"],
    "superlative": ["ADJ_DEGREE_SUPERLATIVE"], "inAssemblies": ["ADJ_IN_ASSEMBLIES"],
    "gerundiumGrammaticalType": ["GERUNDIUM_TYPE"],
    "infinitive": ["VERB_INFINITIVE"], "aspectEquivalent": ["VERB_ASPECT_EQUIVALENT"],
    "gerundium": ["GERUNDIUM"], "prePastImpersonal": ["VERB_PREPAST_IMPERSONAL"],
    "conditionalModeImpersonal": ["VERB_CONDITIONAL_IMPERSONAL"],
    "contemporaryAdverbialParticiple": ["VERB_PARTICIPLE_ADVERBIAL_CONT"],
    "priorAdverbialParticiple": ["VERB_PARTICIPLE_ADVERBIAL_PRIOR"],
    "activeAdjectivalParticiple": ["VERB_PARTICIPLE_ADJECTIVAL_ACTIVE"],
    "passiveAdjectiveParticipleFirst": ["VERB_PARTICIPLE_PASSIVE_FIRST"],
    "passiveAdjectiveParticipleSecond": ["VERB_PARTICIPLE_PASSIVE_SECOND"],
    # the spelling variants (SENSE_PLAN.md D5). One label for the family: which of
    # its rows a value is, the slot name says, as it does for the two futures.
    "variant.spelling": ["VARIANT_SPELLING"],
    "variant.spellingSecond": ["VARIANT_SPELLING", "VARIATION_FORM_2"],
    "variant.spellingThird": ["VARIANT_SPELLING", "VARIATION_FORM_3"],
}
GROUP_KEYS = {
    "nounVariation": ["SECTION_INFLECTION"], "nounPronounVariation": ["SECTION_INFLECTION"],
    "adjectivePronounVariation": ["SECTION_INFLECTION"], "adjectiveVariation": ["SECTION_INFLECTION"],
    "numeralVariation": ["SECTION_INFLECTION"],
    "presentVariations": ["VERB_PRESENT_TENSE"], "imperativeModeVariations": ["VERB_IMPERATIVE"],
    "pastVariations": ["VERB_PAST"], "pastSecondVariations": ["VERB_PAST_SECOND"],
    "archaicPastVariations": ["VERB_PAST_ARCHAIC"],
    "descriptivePresentVariations": ["VERB_PRESENT_DESCRIPTIVE"],
    "prePastFirstVariations": ["VERB_PREPAST"], "prePastSecondVariations": ["VERB_PREPAST"],
    "prePastThirdVariations": ["VERB_PREPAST"],
    "futureSimpleVariations": ["VERB_FUTURE_SIMPLE"],
    "futureComplexVariationsFirst": ["VERB_FUTURE_COMPLEX"],
    "futureComplexVariationsSecond": ["VERB_FUTURE_COMPLEX"],
    "conditionalModeVariations": ["VERB_CONDITIONAL"], "gerundiumVariations": ["GERUNDIUM"],
    "activeAdjectivalParticipleVariations": ["VERB_PARTICIPLE_ADJECTIVAL_ACTIVE"],
    "passiveAdjectiveParticipleVariationsFirst": ["VERB_PARTICIPLE_PASSIVE_FIRST"],
    "passiveAdjectiveParticipleVariationsSecond": ["VERB_PARTICIPLE_PASSIVE_SECOND"],
    "variant": ["SECTION_VARIANT_SPELLINGS"],
}
SHAPES = {
    "VariationByCases": "cases", "VariationByCasesAllGenderTypes": "cases_gendered",
    "VariationByPersons": "persons", "VariationByPersonsAllGenderTypes": "persons_gendered",
    "VariationByPersonsAllGenderTypesExtended": "persons_extended",
}

# --- walk the classes into slots ----------------------------------------------

# A field that every inflection paradigm class declares is not part of inflection: it is a
# family of the word itself, and D5 declares `variant` that way. Such a family is attached to
# the vocabulary once, under `lemma` - the one paradigm every part of speech is described by,
# and where `word` lives for exactly that reason. Attaching it to the inflection paradigms as
# well makes applicable_form_slot answer every inflected part of speech twice for it: measured
# on a schema holding these rows, CONJUGATION_I asked for `variant.spelling` twice, with two
# different orders. The class still declares the field - it is what the API accepts - the
# vocabulary just states the family once.
DECLARED_BY_EVERY_PARADIGM = set.intersection(
    *[{field for field, _ in classes[class_name]} for class_name in PARADIGM_OF_CLASS])

# A path is one row - adjective, numeral and adverb all have base/comparative/
# superlative - and which paradigm it belongs to, and in what order it comes
# there, is a pair.
slot_rows, pairs, problems = {}, {}, []

def add_slot(slot, kind, labels, paradigm, ordering):
    known = slot_rows.get(slot)
    if known is not None:
        if known != (kind, labels):
            problems.append(f"{slot}: two paradigms describe it differently: {known} and {(kind, labels)}")
        pairs[(slot, paradigm)] = ordering
        return
    slot_rows[slot] = (kind, labels)
    pairs[(slot, paradigm)] = ordering

def walk(class_name, prefix, shape, paradigm, first_position=0):
    """One class's fields, in the order they are declared: that is the form's order.

    first_position is for a paradigm whose first row is not a field of a class: the headword."""
    for position, (field, field_type) in enumerate(classes[class_name], first_position):
        if prefix == "" and field in DECLARED_BY_EVERY_PARADIGM and paradigm != LEMMA:
            continue
        slot = prefix + field
        if is_group(field_type):
            labels = GROUP_KEYS.get(slot)
            if labels is None:
                problems.append(f"{slot}: no label key for this group")
                labels = []
            add_slot(slot, "section", labels, paradigm, position)
            walk(field_type, slot + ".", SHAPES.get(field_type), paradigm)
            continue
        if shape in ("cases", "cases_gendered"):
            labels = case_field_labels(field, shape == "cases_gendered")
        elif shape:
            labels = person_field_labels(field, shape)
        else:
            labels = None
        if labels is None:
            labels = FIELD_KEYS.get(slot)
        if labels is None:
            problems.append(f"{slot}: no label key for this form")
            labels = []
        add_slot(slot, "choice" if field_type in enums else "text", labels, paradigm, position)

for class_name, paradigm in PARADIGM_OF_CLASS.items():
    if class_name not in classes:
        sys.exit(f"the model class {class_name} is gone: what describes {paradigm} now?")
    walk(class_name, "", None, paradigm)
if DECLARED_BY_EVERY_PARADIGM:
    print(f"every paradigm class declares {sorted(DECLARED_BY_EVERY_PARADIGM)}: a family of the "
          f"word itself, attached to the vocabulary once, under {LEMMA}")
# The headword (D6): the word an entry is named by, which is why `word` needs no
# label. It is not a field of any model class, so it is added here. The lemma
# paradigm goes on from there with the one form family every part of speech has,
# the spelling variants (D5): a preposition is spelled two ways as easily as a
# noun is, and its word is the only form its paradigm would otherwise have.
add_slot("word", "text", [], LEMMA, 0)
if "LemmaVariation" not in classes:
    sys.exit("the model class LemmaVariation is gone: what describes the word itself now?")
walk("LemmaVariation", "", None, LEMMA, first_position=1)

# --- what it produced has to be complete, and translatable ---------------------

for slot in slot_rows:
    if "." in slot and slot.split(".")[0] not in slot_rows:
        problems.append(f"{slot}: its parent has no row")
if problems:
    sys.exit("\n".join(sorted(set(problems))))
try:
    known_keys = set(re.findall(r"^  ([A-Z0-9_]+):", open(i18n_file, encoding="utf-8").read(), re.M))
except OSError:
    print(f"# {i18n_file} not found: the labels are generated but not checked against the dictionaries",
          file=sys.stderr)
    known_keys = set()
if known_keys:
    unknown = sorted({key for _, labels in slot_rows.values() for key in labels if key not in known_keys})
    if unknown:
        sys.exit(f"the dictionaries have no such key: {unknown}")

# --- what the vocabulary is, as rows, and what is already applied -----------------

def form_slot_row(slot):
    kind, labels = slot_rows[slot]
    return (slot, ".".join(labels), kind)

VOCABULARY = [
    ("inflection_paradigm", ["name"], ["paradigm"],
     [(name,) for name in sorted(set(PARADIGM_OF_CLASS.values()) | {LEMMA})]),
    ("paradigm_sub_type", ["paradigm", "sub_type"], ["paradigm", "sub_type"],
     [(paradigm, sub) for paradigm, subs in sorted(SUB_TYPES_OF_PARADIGM.items()) for sub in sorted(subs)]),
    ("form_slot", ["slot", "label_key", "render_kind"], ["slot"],
     [form_slot_row(slot) for slot in sorted(slot_rows)]),
    ("form_slot_paradigm", ["slot", "paradigm", "ordering"], ["slot", "paradigm"],
     [(slot, paradigm, pairs[(slot, paradigm)]) for (slot, paradigm) in sorted(pairs)]),
]

def applied_rows(table, columns):
    """The rows the already-applied migration inserts into one of these tables.

    A migration that has run is history — Flyway refuses a database whose applied migration
    changed — so a vocabulary row added after V1_0_14 belongs to a migration after it. Which rows
    those are is read out of the file, never kept in a list here: re-running this script leaves the
    applied file byte for byte as it is, and writes only what it does not already say. What a
    database ends up with is these files in the order Flyway runs them.
    """
    try:
        text = open(out_file, encoding="utf-8").read()
    except OSError:
        return set()
    block = re.search(rf"insert into public\.{table} \([^)]*\)\nvalues\n(.*?);", text, re.S)
    if block is None:
        sys.exit(f"{os.path.basename(out_file)}: no rows into {table} to read - the split of applied "
                 f"and new vocabulary is read from that file, so it has to be readable")
    rows = set()
    for line in block.group(1).splitlines():
        line = line.strip().rstrip(",")
        if not line:
            continue
        cells = [match.group(1).replace("''", "'") if match.group(2) is None else int(match.group(2))
                 for match in re.finditer(r"'((?:[^']|'')*)'|(-?\d+)", line)]
        if len(cells) != len(columns):
            sys.exit(f"{os.path.basename(out_file)}: a row of {table} reads as {cells}, "
                     f"{len(columns)} values were expected")
        rows.add(tuple(cells))
    return rows

applied = {table: applied_rows(table, columns) for table, columns, _, _ in VOCABULARY}

# A name the applied file already has, described another way, is not a new row: it is the same row
# re-described, and a follow-up would collide with it at migration time. That is a mistake in a model
# class, so it is said here rather than left for Flyway to notice on someone's database.
for table, columns, key, rows in VOCABULARY:
    known = {row[:len(key)] for row in applied[table]}
    re_described = [row for row in rows if row not in applied[table] and row[:len(key)] in known]
    if re_described:
        sys.exit(f"{table}: {[' / '.join(map(str, row)) for row in re_described[:5]]} re-describe a "
                 f"row the applied migration already states; a vocabulary row is described once")

kept = {table: [row for row in rows if row in applied[table]] for table, _, _, rows in VOCABULARY}
added = {table: [row for row in rows if row not in applied[table]] for table, _, _, rows in VOCABULARY}

# --- the migrations --------------------------------------------------------------

def quote(value):
    return "'" + value.replace("'", "''") + "'"

def values_table(table, columns, rows, comment=None):
    return ("\n-- " + comment + "\n" if comment else "\n") + \
        f"insert into public.{table} ({', '.join(columns)})\nvalues\n" + ",\n".join(rows) + ";"

out = ["""-- the inflection vocabulary becomes data (VARIATION_PLAN.md D3: F3, F4, F8)
--
-- GENERATED by scripts/generate-form-slots.sh from the model classes in
-- entry/out/values/*.kt; do not edit by hand. Those classes are the source of
-- this vocabulary today - they are what the REST validator accepts per part of
-- speech, and what the frontend's field tables mirror - so the migration is
-- generated from them and two specs keep the two equal: reflecting over those
-- classes must give exactly these form_slot rows, and the validator's part of
-- speech map must give exactly these paradigm_sub_type rows.
--
-- Until now the database did not know what a paradigm is: `variation` was jsonb,
-- so a case table and a typo were the same thing (F4). Rows without a vocabulary
-- would only have moved the problem, because word_form.slot would be free text.
-- This is the data that makes a slot a name with a meaning, an order and a
-- label.
--
-- No surrogate ids, deliberately (D3): this is fixed data addressed by its own
-- name, and nothing in the code should be able to point at a stale row.
--
-- label_key is the chain of i18n keys a client joins into a label
-- ('CASE_GENITIVE.NUMBER_PLURAL'), the same keys the admin editor composes from
-- its field tables today; empty means the form needs no label because the entry's
-- word is the label (the headword row). The three sections the editor labels with
-- a parameter (Prepast 1st, 2nd, 3rd) keep their bare key here: which one it is,
-- the client reads from the slot name, which says so.
""", """create table public.inflection_paradigm (
    name varchar(32) not null constraint pk_inflection_paradigm primary key
);

-- What the validator's `when` says, as rows: which part of speech sub type is
-- described by which paradigm. The sub types whose entries hold no paradigm (the
-- pronouns that do not inflect, prepositions, conjunctions, interjections,
-- particles) appear once here, under `lemma`: they have no forms, but like every
-- entry they have their word (D6).
create table public.paradigm_sub_type (
    paradigm varchar(32) not null constraint fk_paradigm_sub_type_paradigm
        references public.inflection_paradigm (name),
    sub_type varchar(21) not null,
    constraint pk_paradigm_sub_type primary key (paradigm, sub_type)
);

-- One row per path of a paradigm tree, including the group rows (`pastVariations`
-- - a section of a form, which has no value of its own) so that the grouping and
-- the labels of a paradigm live here too and the frontend's field tables have
-- somewhere to go (F3, P4). `slot` is the dotted path, the same string a
-- word_form row carries.
create table public.form_slot (
    slot varchar(128) not null constraint pk_form_slot primary key,
    label_key varchar(256) not null,
    render_kind varchar(16) not null constraint ck_form_slot_render_kind
        check (render_kind in ('section', 'text', 'choice'))
);

-- Which paradigm a path belongs to, and where the form asks for it there. A pair
-- and not a column because a path can belong to more than one paradigm: the three
-- degrees of comparison and `inAssemblies` are fields of adjective, numeral and
-- adverb alike, and their order is not the same in all three.
create table public.form_slot_paradigm (
    slot varchar(128) not null constraint fk_form_slot_paradigm_slot
        references public.form_slot (slot),
    paradigm varchar(32) not null constraint fk_form_slot_paradigm_paradigm
        references public.inflection_paradigm (name),
    ordering smallint not null,
    constraint pk_form_slot_paradigm primary key (slot, paradigm)
);"""]

def row_sql(row):
    return "    (" + ", ".join(quote(value) if isinstance(value, str) else str(value)
                               for value in row) + ")"

for table, columns, _, _ in VOCABULARY:
    out.append(values_table(table, columns, [row_sql(row) for row in kept[table]]))

out.append("""
-- Every form row names a slot that means something. Measured before writing this
-- (VARIATION_PLAN.md §3, P1): all 460 slots the production corpus holds are
-- among these rows, so this constraint rejects nothing that exists.
alter table public.word_form
    add constraint fk_word_form_slot foreign key (slot) references public.form_slot (slot);

-- The invariant a jsonb column could never state: the forms of an entry are the
-- forms of that entry's part of speech (F4). A constraint trigger, deferred for
-- the usual reason in this schema - the store writes an entry's rows one at a
-- time inside one transaction, so a per-row check would see a half-written
-- paradigm (cf. the checks of V1_0_0 and V1_0_8).
create or replace function public.word_form_slot_matches_entry_sub_type() returns trigger as $$
begin
    -- A deferred trigger is asked at commit, and by then the entry may be gone:
    -- deleting an entry cascade-deletes its forms, and a form row that was inserted
    -- and deleted in the same transaction is still a pending event here. A row of a
    -- missing entry is no longer a form of anything, so there is no paradigm to
    -- check it against (cf. the replay of the event log, which deletes and rewrites
    -- in one transaction).
    if not exists (select 1 from public.kashubian_entry e where e.id = new.kashubian_entry_id) then
        return new;
    end if;
    if not exists (
        select 1
        from public.form_slot_paradigm fsp
                 join public.paradigm_sub_type pst on pst.paradigm = fsp.paradigm
                 join public.kashubian_entry e on e.id = new.kashubian_entry_id
        where fsp.slot = new.slot
          and pst.sub_type = e.part_of_speech_sub_type
    ) then
        raise exception 'the form of slot % is not a form of a % entry', new.slot,
                (select part_of_speech_sub_type from public.kashubian_entry where id = new.kashubian_entry_id);
    end if;
    return new;
end;
$$ language plpgsql;

create constraint trigger trg_word_form_slot_matches_entry_sub_type
    after insert or update on public.word_form
    deferrable initially deferred
    for each row execute function public.word_form_slot_matches_entry_sub_type();
""")

with open(out_file, "w", encoding="utf-8") as handle:
    handle.write("\n".join(out))

kinds = {}
for kind, _ in slot_rows.values():
    kinds[kind] = kinds.get(kind, 0) + 1
print(f"wrote {os.path.basename(out_file)}: {len(kept['form_slot'])} form_slot rows "
      f"({kinds.get('section', 0)} groups, {kinds.get('text', 0)} forms, {kinds.get('choice', 0)} choice), "
      f"{len(pairs)} slot/paradigm pairs, {sum(len(s) for s in SUB_TYPES_OF_PARADIGM.values())} "
      f"paradigm/sub type pairs")

FOLLOW_UP_HEADER = """-- the vocabulary of the family this dictionary added after the first one (SENSE_PLAN.md D5)
--
-- GENERATED by scripts/generate-form-slots.sh from the model classes in
-- entry/out/values/*.kt; do not edit by hand. The inflection half of the vocabulary is in
-- V1_0_14__inflection_vocabulary.sql. That file has run on every database, so it cannot gain a
-- row without Flyway refusing the schema; what the classes declare beyond it is this file, and
-- re-running the script leaves the first one byte for byte as it is.
--
-- A spelling variant is a form of the word, not a note about it (D5): `variant.spelling` and
-- its family belong to the `lemma` paradigm - the one paradigm every part of speech is described
-- by, and where `word` lives for exactly that reason - because a preposition is spelled two
-- ways as easily as a noun is. The model classes declare the family for every part of speech,
-- since it is the shape the API accepts; the vocabulary states it once, so a client asking what
-- forms a noun has is not answered the same family twice. A word_form row naming one of these
-- slots carries the other spelling and its normalization, and that is what resolves the spelling
-- a reader typed to the article that states it — one hop, through the index the inflected-form
-- search already uses.
--
-- Nothing structural is added here: the foreign key from word_form.slot and the trigger that ties a
-- slot to the entry's part of speech are V1_0_14's, and rows are what they were waiting for."""

newly = [table for table, _, _, _ in VOCABULARY if added[table]]
if newly:
    follow_up = [FOLLOW_UP_HEADER]
    for table, columns, _, _ in VOCABULARY:
        if added[table]:
            follow_up.append(values_table(table, columns, [row_sql(row) for row in added[table]]))
    with open(follow_up_file, "w", encoding="utf-8") as handle:
        handle.write("\n".join(follow_up) + "\n")
    print(f"wrote {os.path.basename(follow_up_file)}: " + ", ".join(
        f"{len(added[table])} {table} rows" for table in newly))
elif os.path.exists(follow_up_file):
    sys.exit(f"the classes declare nothing beyond {os.path.basename(out_file)}, yet "
             f"{os.path.basename(follow_up_file)} exists: if those rows are really gone, the "
             f"vocabulary needs a migration that deletes them — an applied file is not edited away")

if corpus_file or check_dsn:
    if corpus_file:
        with open(corpus_file, encoding="utf-8") as handle:
            corpus = {line.strip() for line in handle if line.strip()}
        print(f"corpus read from {corpus_file}")
    else:
        import subprocess
        listing = subprocess.run(["psql", check_dsn, "-Atc", "select distinct slot from public.word_form"],
                                 capture_output=True, text=True)
        if listing.returncode:
            sys.exit(listing.stderr.strip())
        corpus = {line for line in listing.stdout.splitlines() if line}
    forms = {slot for slot, (kind, _) in slot_rows.items() if kind != "section"}
    outside, unused = sorted(corpus - forms), sorted(forms - corpus - {"word"})
    print(f"corpus: {len(corpus)} slots in use, {len(outside)} outside the vocabulary")
    if outside:
        print("  outside the vocabulary: " + ", ".join(outside))
    print(f"vocabulary: {len(forms)} form slots, {len(unused)} that no entry uses")
PY
