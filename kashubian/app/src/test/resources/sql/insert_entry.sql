-- The entry, its meaning and their texts. A meaning is a pair since `V1_0_18__sense.sql`: the
-- `sense` row carries the etymology and owns the definition (a `localized_text` row per
-- language, addressed by ('sense', id, 'definition', language)), and the `meaning` link joins
-- it to the entry at a position. Its paradigm is a `word_form` row per slot:
-- `normalized_form` is what the search matches, so it is not written here at all — the fixture
-- states the word and `public.normalize_text()`, the rule the store and the migrations share
-- (V1_0_47's CHECK), derives the key from it.
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', public.normalize_text('test_word'), NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (1, 'gerundium', 'RTzziBjTVesYHPeRqqnRMqkrUBXhc', public.normalize_text('RTzziBjTVesYHPeRqqnRMqkrUBXhc')),
       (1, 'infinitive', 'k', public.normalize_text('k'));
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 1, 'note', 'pl', 'adipisci1');

INSERT INTO public.sense (id, origin, hyperonym_id)
VALUES (nextval('sense_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL);
INSERT INTO public.meaning (id, entry_id, sense_id, position)
VALUES (nextval('meaning_id_sequence'), 1, currval('sense_id_sequence'), 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'sense', 1, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 1, 'pl', 'Greta1', public.normalize_text('Greta1')),
(nextval('translation_id_sequence'), 1, 'en', 'Leśnica1', public.normalize_text('Leśnica1')),
(nextval('translation_id_sequence'), 1, 'de', 'Pan1', public.normalize_text('Pan1')),
(nextval('translation_id_sequence'), 1, 'uk', 'Nowe Miasteczko1', public.normalize_text('Nowe Miasteczko1'));
