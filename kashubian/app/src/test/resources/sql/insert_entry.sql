-- The entry, its meaning and their texts. A meaning is a pair since `V1_0_18__sense.sql`: the
-- `sense` row carries the etymology and owns the definition (a `localized_text` row per
-- language, addressed by ('sense', id, 'definition', language)), and the `meaning` link joins
-- it to the entry at a position. Its paradigm is a `word_form` row per slot:
-- `normalized_form` is what the search matches, so it is written here the way
-- the store writes it (lower case, no accents, no spaces or punctuation).
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', 'testword', NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (1, 'gerundium', 'RTzziBjTVesYHPeRqqnRMqkrUBXhc', 'rtzzibjtvesyhperqqnrmqkrubxhc'),
       (1, 'infinitive', 'k', 'k');
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 1, 'note', 'pl', 'adipisci1');

INSERT INTO public.sense (id, origin, hyperonym_id)
VALUES (nextval('meaning_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL);
INSERT INTO public.meaning (id, entry_id, sense_id, position)
VALUES (currval('meaning_id_sequence'), 1, currval('meaning_id_sequence'), 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'sense', 1, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, english, normalized_english, german, normalized_german, polish, normalized_polish, ukrainian, normalized_ukrainian, sense_id)
VALUES (nextval('translation_id_sequence'), 'Leśnica1', 'lesnica', 'Pan1', 'pan', 'Greta1', 'greta', 'Nowe Miasteczko1', 'nowemiasteczko', 1);
