#!/usr/bin/env bash
# P9 read against a running application and a real schema, with no mocks anywhere in the path:
# the app the build produced, the scratch schema it migrated, and the write contract as the
# editor uses it (PUT with a payload built from the rows). The specs prove the two halves apart —
# the ask in Testcontainers, the prompt against a mocked HTTP — so this is the one place they
# meet: an update is asked about, the senses this entry already links are not in the answer, the
# answer is found by the folded key, and taking it deletes the sense the moved link left behind
# (V1_0_25). Not part of the build: the gates already run the migrations and the specs.
#
# Measured on kas_e2e at 1.0.25 (the 100-word seed), 2026-12-30, entries 17 and 31 — the counts
# are the check; the sense ids are what that schema's sequence happened to hand out, and they start
# at 101 for a fresh seed:
#   ordinary save, links only          -> sensesWithTheSameDefinition: []
#   A  describes words nothing states  -> []; senses 100 -> 101 (it made sense 106)
#   A2 same entry, same words again    -> []; senses -> 102 (106 and 107 are that entry's own)
#   B  other entry, folded differently -> [106,107]; senses -> 103 (it made 108)
#   C  the answer taken, link moved    -> sense 108, the copy B wrote, is gone: senses -> 102
#   cleanup                            -> senses/links/texts back to 100/100/331, nothing else moved
set -euo pipefail

APP="${APP:-http://localhost:8080/kashubian-entry}"
DB="${DB:-kas_e2e}"
AUTH="${AUTH:-admin:admin}"
D='pòzwô dlô sprôwdzeniô p9'

q() { docker exec kas-db psql -U kas -d "$DB" -tAc "$1"; }
senses() { q "select count(*) from sense"; }

# the entry as its DTO, read back from the rows as they are, so this is a save the editor could
# really send. The paradigm is nested by slot the way the write contract asks for it; `word` and
# `base` are left out of it because those rows are the headword's own, which the store writes and
# the payload never carries.
payload_json() {
    local id=$1 flat
    flat=$(q "select coalesce(json_object_agg(w.slot, w.form), 'null') from word_form w
              where w.kashubian_entry_id = $id")
    q "select json_build_object(
            'word', e.word,
            'note', (select json_build_object('polish', lt.content, 'english', null, 'german', null,
                                              'ukrainian', null)
                     from localized_text lt
                     where lt.owner_table = 'kashubian_entry' and lt.owner_id = e.id
                           and lt.field = 'note' and lt.language = 'pl'),
            'priority', e.priority,
            'partOfSpeech', e.part_of_speech,
            'partOfSpeechSubType', e.part_of_speech_sub_type,
            'variation', (select json_object_agg(w.slot, w.form) from word_form w
                          where w.kashubian_entry_id = e.id),
            'base', e.base_id,
            'meanings', (select json_agg(json_build_object('senseId', m.sense_id,
                                                           'position', m.position)
                                         order by m.position)
                         from meaning m where m.entry_id = $id),
            'others', (select coalesce(json_agg(json_build_object('entryId', o.other_id,
                                                                  'note', null)), '[]'::json)
                       from other o where o.kashubian_entry_id = $id))
        from kashubian_entry e where e.id = $id" |
            jq -c --argjson v "$flat" '.variation = (if $v == null then null
                else reduce ($v | keys | map(select(. != "word" and . != "base"))[]) as $k
                     ({}; setpath($k / "."; $v[$k])) end)'
}

# what a card that was typed into sends, next to the links it kept (D8: one of the two ways)
describing() { jq -c --argjson at "$1" --arg text "$2" '.meanings += [{sense: {
    definition: {polish: $text, english: null, german: null, ukrainian: null},
    translations: [], origin: null, hyperonym: null}, position: $at}]'; }
# and what the same card sends once its editor links a meaning instead: an address, no content
linking() { jq -c --argjson id "$1" --argjson at "$2" '.meanings =
    ((.meanings | map(select(.position != $at))) + [{senseId: $id, position: $at}])'; }

# the save, and D11's answer to it: a list of ids, which is what the response carries
ask() { local body code answer
    body=$(curl -s -w '\n%{http_code}' -u "$AUTH" -H 'Content-Type: application/json' \
           -X PUT "$APP/$1" -d @-)
    code=${body##*$'\n'}
    body=${body%$'\n'*}
    if [[ $code != 200 ]]; then
        echo "refused ($code): $body" >&2
        return 1
    fi
    answer=$(printf '%s' "$body" | jq -c '.sensesWithTheSameDefinition')
    if [[ $answer == 'null' ]]; then
        echo "no answer in: $body" >&2
        return 1
    fi
    printf '%s\n' "$answer"
}

# two entries that round-trip: a no-op save of each is accepted. Some seeded rows are not — an
# entry whose only form row is its own headword has no paradigm to send back, and the validator
# refuses that payload for reasons that have nothing to do with this check.
FIRST='' SECOND=''
for candidate in $(q "select e.id from kashubian_entry e where e.word <> 'miesąc' order by e.id"); do
    code=$(payload_json "$candidate" | curl -s -o /dev/null -w '%{http_code}' -u "$AUTH" \
            -H 'Content-Type: application/json' -X PUT "$APP/$candidate" -d @-)
    if [[ $code == 200 ]]; then
        if [[ -z $FIRST ]]; then FIRST=$candidate
        elif [[ -z $SECOND ]]; then SECOND=$candidate; break
        fi
    fi
done
[[ -n $FIRST && -n $SECOND ]] || { echo "no two entries of $DB accept their own rows back"; exit 1; }
X=$FIRST Y=$SECOND
NEXT_X=$(q "select count(*) + 1 from meaning where entry_id = $X")
NEXT_Y=$(q "select count(*) + 1 from meaning where entry_id = $Y")
N0=$(senses); M0=$(q "select count(*) from meaning"); T0=$(q "select count(*) from localized_text")
echo "schema $DB: senses=$N0 links=$M0 texts=$T0"
echo "entries: $X (next position $NEXT_X) and $Y (next position $NEXT_Y)"
fail() { echo "NOT AS PLANNED: $1"; exit 1; }

echo "--- an ordinary save: every meaning is a link, nothing is described"
ANSWER=$(payload_json "$X" | ask "$X")
[[ $ANSWER == '[]' ]] || fail "a save that describes nothing was asked about: $ANSWER"

echo "--- A: $X describes words the dictionary does not state (position $NEXT_X)"
ANSWER=$(payload_json "$X" | describing "$NEXT_X" "$D" | ask "$X")
[[ $ANSWER == '[]' ]] || fail "a save was asked about words nothing states: $ANSWER"
S1=$(q "select s.id from sense s join localized_text lt on lt.owner_table = 'sense'
        and lt.owner_id = s.id and lt.field = 'definition' and lt.language = 'pl'
        where lt.content = '$D'")
N1=$(senses)
echo "    it made sense $S1; senses: $N0 -> $N1"
[[ $N1 == $((N0 + 1)) ]] || fail 'describing a meaning did not make exactly one sense'

echo "--- A2: the same entry describes those words again, spelled differently (position $((NEXT_X + 1)))"
ANSWER=$(payload_json "$X" | describing "$((NEXT_X + 1))" 'Pòzwô   Dlô   SPRÔWDZENIÔ P9' | ask "$X")
S3=$(q "select s.id from sense s join meaning m on m.sense_id = s.id
        where m.entry_id = $X and m.position = $((NEXT_X + 1))")
N2=$(senses)
echo "    it made sense $S3; senses: $N1 -> $N2; answer: $ANSWER"
# D11 as applied: the senses this entry already links are not in the answer. That is what keeps
# D7's shared edit silent — and here, what keeps a second card repeating this entry's own meaning
# from being told it might mean what it is already standing in.
[[ $ANSWER == '[]' ]] || fail "an editor was offered a meaning this entry already links: $ANSWER"

echo "--- B: $Y describes the same words, folded differently (position $NEXT_Y)"
ANSWER=$(payload_json "$Y" | describing "$NEXT_Y" 'pòzwô   dlô  sprôwdzeniô  P9' | ask "$Y")
S2=$(q "select s.id from sense s join meaning m on m.sense_id = s.id
        where m.entry_id = $Y and m.position = $NEXT_Y")
N3=$(senses)
echo "    it made sense $S2; senses: $N2 -> $N3; answer: $ANSWER"
for wanted in "$S1" "$S3"; do
    [[ $ANSWER == *"$wanted"* ]] || fail "the answer missed sense $wanted, which says those words"
done
[[ $ANSWER != *"$S2"* ]] || fail 'the answer named the sense this very write made'

echo "--- C: the answer taken — $Y's link at position $NEXT_Y moves onto $S1"
payload_json "$Y" | linking "$S1" "$NEXT_Y" | ask "$Y" > /dev/null
q "select '    links of ' || $Y || ': ' ||
   string_agg(m.position::text || ' -> sense ' || m.sense_id::text, ', ' order by m.position)
   from meaning m where m.entry_id = $Y"
LEFT=$(q "select count(*) from sense s where s.id = $S2")
N4=$(senses)
echo "    the copy $S2 still standing: $LEFT; senses: $N3 -> $N4"
[[ $LEFT == 0 ]] || fail "V1_0_25 left sense $S2 with no entry meaning it"
[[ $N4 == $N2 ]] || fail 'more or less than the copy went with the moved link'

echo "--- cleanup: both entries back to the links they had"
payload_json "$X" | jq -c --argjson keep "$NEXT_X" '.meanings |= map(select(.position < $keep))' |
        curl -s -o /dev/null -u "$AUTH" -H 'Content-Type: application/json' -X PUT "$APP/$X" -d @-
payload_json "$Y" | jq -c --argjson keep "$NEXT_Y" '.meanings |= map(select(.position < $keep))' |
        curl -s -o /dev/null -u "$AUTH" -H 'Content-Type: application/json' -X PUT "$APP/$Y" -d @-
echo "    senses=$(senses) links=$(q "select count(*) from meaning") texts=$(q "select count(*) from localized_text")"
[[ $(senses) == $N0 && $(q "select count(*) from meaning") == $M0 \
   && $(q "select count(*) from localized_text") == $T0 ]] || fail 'the probe left something behind'
echo "as planned: an update is asked about, its own meanings are not offered, the folded key finds"
echo "what says the words, and linking one instead leaves no meaning that nobody means"
