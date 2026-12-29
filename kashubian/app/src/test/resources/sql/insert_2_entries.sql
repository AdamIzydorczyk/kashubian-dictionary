-- Two entries that differ only in their word: the pair the "word is not unique" validations
-- are written against. Their notes and definitions are `localized_text` rows.
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, variation, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word_1', 'testword',
        '{"gerundium": "RTzziBjTVesYHPeRqqnRMqkrUBXhc", "infinitive": "k"}', NULL);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 1, 'note', 'pl', 'adipisci1');

INSERT INTO public.meaning (id, origin, hyperonym_id, kashubian_entry_id)
VALUES (nextval('meaning_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL, 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'meaning', 1, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, english, normalized_english, german, normalized_german, polish, normalized_polish, ukrainian, normalized_ukrainian, meaning_id)
VALUES (nextval('translation_id_sequence'), 'Leśnica1', 'lesnica', 'Pan1', 'pan', 'Greta1', 'greta', 'Nowe Miasteczko1', 'nowemiasteczko', 1);

INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, variation, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', 'testword',
        '{"gerundium": "RTzziBjTVesYHPeRqqnRMqkrUBXhc", "infinitive": "k"}', NULL);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 2, 'note', 'pl', 'adipisci1');

INSERT INTO public.meaning (id, origin, hyperonym_id, kashubian_entry_id)
VALUES (nextval('meaning_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL, 2);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'meaning', 2, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, english, normalized_english, german, normalized_german, polish, normalized_polish, ukrainian, normalized_ukrainian, meaning_id)
VALUES (nextval('translation_id_sequence'), 'Leśnica1', 'lesnica', 'Pan1', 'pan', 'Greta1', 'greta', 'Nowe Miasteczko1', 'nowemiasteczko', 2);
