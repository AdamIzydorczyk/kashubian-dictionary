-- Two entries that differ only in their word: the pair the "word is not unique" validations
-- are written against. Their notes and definitions are `localized_text` rows (the definition
-- owned by the `sense`, V1_0_18), their paradigms `word_form` rows.
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word_1', 'testword', NULL);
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

INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 1, 'pl', 'Greta1', 'greta'),
(nextval('translation_id_sequence'), 1, 'en', 'Leśnica1', 'lesnica'),
(nextval('translation_id_sequence'), 1, 'de', 'Pan1', 'pan'),
(nextval('translation_id_sequence'), 1, 'uk', 'Nowe Miasteczko1', 'nowemiasteczko');

INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', 'testword', NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (2, 'gerundium', 'RTzziBjTVesYHPeRqqnRMqkrUBXhc', 'rtzzibjtvesyhperqqnrmqkrubxhc'),
       (2, 'infinitive', 'k', 'k');
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 2, 'note', 'pl', 'adipisci1');

INSERT INTO public.sense (id, origin, hyperonym_id)
VALUES (nextval('meaning_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL);
INSERT INTO public.meaning (id, entry_id, sense_id, position)
VALUES (currval('meaning_id_sequence'), 2, currval('meaning_id_sequence'), 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'sense', 2, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 2, 'pl', 'Greta1', 'greta'),
(nextval('translation_id_sequence'), 2, 'en', 'Leśnica1', 'lesnica'),
(nextval('translation_id_sequence'), 2, 'de', 'Pan1', 'pan'),
(nextval('translation_id_sequence'), 2, 'uk', 'Nowe Miasteczko1', 'nowemiasteczko');
