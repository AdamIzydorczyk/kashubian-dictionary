-- The entry, its meaning and their texts. A note or a definition is no longer a column:
-- it is a row of `localized_text`, addressed by (owner table, owner id, field, language).
-- Its paradigm is no longer a jsonb column either: one row per form, addressed by
-- (entry, slot); `normalized_form` is what the search matches, so it is written here the way
-- the store writes it (lower case, no accents, no spaces or punctuation).
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'VERB', 'CONJUGATION_I', 'test_word', 'testword', NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (1, 'gerundium', 'RTzziBjTVesYHPeRqqnRMqkrUBXhc', 'rtzzibjtvesyhperqqnrmqkrubxhc'),
       (1, 'infinitive', 'k', 'k');
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 1, 'note', 'pl', 'adipisci1');

INSERT INTO public.meaning (id, origin, hyperonym_id, kashubian_entry_id)
VALUES (nextval('meaning_id_sequence'), 'Aut est omnis non quia modi ut natus.1', NULL, 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'meaning', 1, 'definition', 'pl', 'Norwegia1');

INSERT INTO public."translation" (id, english, normalized_english, german, normalized_german, polish, normalized_polish, ukrainian, normalized_ukrainian, meaning_id)
VALUES (nextval('translation_id_sequence'), 'Leśnica1', 'lesnica', 'Pan1', 'pan', 'Greta1', 'greta', 'Nowe Miasteczko1', 'nowemiasteczko', 1);
