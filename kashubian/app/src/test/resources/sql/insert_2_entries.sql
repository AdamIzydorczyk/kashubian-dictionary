-- Two entries that differ only in their word: the pair the "word is not unique" validations
-- are written against. Their notes and definitions are `localized_text` rows (the definition
-- owned by the `sense`, V1_0_18), their paradigms `word_form` rows.
--
-- A search key is never written by hand here: the fixture states the word and
-- `public.normalize_text()` derives it — the rule V1_0_47's CHECK asks of every row, this table's
-- included.
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word_1', public.normalize_text('test_word_1'), NULL);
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

INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', public.normalize_text('test_word'), NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (2, 'gerundium', 'RTzziBjTVesYHPeRqqnRMqkrUBXhc', public.normalize_text('RTzziBjTVesYHPeRqqnRMqkrUBXhc')),
       (2, 'infinitive', 'k', public.normalize_text('k'));
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 2, 'note', 'pl', 'adipisci1');

INSERT INTO public.sense (id, origin, hyperonym_id)
VALUES (nextval('sense_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL);
INSERT INTO public.meaning (id, entry_id, sense_id, position)
VALUES (nextval('meaning_id_sequence'), 2, currval('sense_id_sequence'), 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'sense', 2, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 2, 'pl', 'Greta1', public.normalize_text('Greta1')),
(nextval('translation_id_sequence'), 2, 'en', 'Leśnica1', public.normalize_text('Leśnica1')),
(nextval('translation_id_sequence'), 2, 'de', 'Pan1', public.normalize_text('Pan1')),
(nextval('translation_id_sequence'), 2, 'uk', 'Nowe Miasteczko1', public.normalize_text('Nowe Miasteczko1'));
