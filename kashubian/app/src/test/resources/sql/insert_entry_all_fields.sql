-- The entry every "all fields" read is checked against: two meanings, each with an example,
-- an idiom, a proverb and a quote. Its notes and definitions — no longer columns of those rows —
-- are `localized_text` rows, one per language, addressed by the row that owns them. Its paradigm
-- is a `word_form` row per slot: the read model composes exactly the JSON it used to read out of
-- one column, so the "all fields" expectations for `variation` are unchanged by that.
INSERT INTO public.kashubian_entry (id, priority, part_of_speech, part_of_speech_sub_type, word, normalized_word, base_id)
VALUES (nextval('kashubian_entry_id_sequence'), true, 'NOUN', 'NEUTER', 'test', 'test', NULL);
INSERT INTO public.word_form (kashubian_entry_id, slot, form, normalized_form)
VALUES (1, 'nounVariation.nominative', 'nominative', 'nominative'),
       (1, 'nounVariation.nominativePlural', 'nominativePlural', 'nominativeplural'),
       (1, 'nounVariation.genitive', 'genitive', 'genitive'),
       (1, 'nounVariation.genitivePlural', 'genitivePlural', 'genitiveplural'),
       (1, 'nounVariation.dative', 'dative', 'dative'),
       (1, 'nounVariation.dativePlural', 'dativePlural', 'dativeplural'),
       (1, 'nounVariation.accusative', 'accusative', 'accusative'),
       (1, 'nounVariation.accusativePlural', 'accusativePlural', 'accusativeplural'),
       (1, 'nounVariation.instrumental', 'instrumental', 'instrumental'),
       (1, 'nounVariation.instrumentalPlural', 'instrumentalPlural', 'instrumentalplural'),
       (1, 'nounVariation.locative', 'locative', 'locative'),
       (1, 'nounVariation.locativePlural', 'locativePlural', 'locativeplural'),
       (1, 'nounVariation.vocative', 'vocative', 'vocative'),
       (1, 'nounVariation.vocativePlural', 'vocativePlural', 'vocativeplural');
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'kashubian_entry', 1, 'note', 'pl', 'test');

INSERT INTO public.meaning (id, origin, hyperonym_id, kashubian_entry_id)
VALUES (nextval('meaning_id_sequence'), 'meaning_note_test_1', NULL, 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'meaning', 1, 'definition', 'pl', 'meaning_test_1');
INSERT INTO public.translation VALUES (1, 'translation_pl_test_1', 'translation_pl_test_1', 'translation_en_test_1', 'translation_en_test_1', 'translation_ge_test_1', 'translation_ge_test_1', 'translation_ua_test_1', 'translation_ua_test_1', 1);
INSERT INTO public.example VALUES (nextval('example_id_sequence'), 'example_test_1', 1);
INSERT INTO public.example VALUES (nextval('example_id_sequence'), 'example_test_2', 1);
INSERT INTO public.idiom VALUES (nextval('idiom_id_sequence'), 'idiom_test_1', 1);
INSERT INTO public.proverb VALUES (nextval('proverb_id_sequence'), 'proverb_test_1', 1);
INSERT INTO public.quote VALUES (nextval('quote_id_sequence'), 'quote_test_1', 1);

-- the notes of those child rows, in the order their rows above were inserted: ids come from
-- each table's sequence, so they are 1..4 / 1 / 1 / 1 here
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES
    (nextval('localized_text_id_sequence'), 'example', 1, 'note', 'pl', 'example_note_test_1'),
    (nextval('localized_text_id_sequence'), 'example', 2, 'note', 'pl', 'example_note_test_2'),
    (nextval('localized_text_id_sequence'), 'idiom', 1, 'note', 'pl', 'idiom_note_test_1'),
    (nextval('localized_text_id_sequence'), 'proverb', 1, 'note', 'pl', 'proverb_note_test_1'),
    (nextval('localized_text_id_sequence'), 'quote', 1, 'note', 'pl', 'quote_note_test_1');

INSERT INTO public.meaning (id, origin, hyperonym_id, kashubian_entry_id)
VALUES (nextval('meaning_id_sequence'), 'meaning_note_test_2', NULL, 1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'), 'meaning', 2, 'definition', 'pl', 'meaning_test_2');
INSERT INTO public.translation VALUES (2, 'translation_pl_test_2', 'translation_pl_test_2', 'translation_en_test_2', 'translation_en_test_2', 'translation_ge_test_2', 'translation_ge_test_2', 'translation_ua_test_2', 'translation_ua_test_2', 2);
INSERT INTO public.example VALUES (nextval('example_id_sequence'), 'example_test_3', 2);
INSERT INTO public.example VALUES (nextval('example_id_sequence'), 'example_test_4', 2);
INSERT INTO public.idiom VALUES (nextval('idiom_id_sequence'), 'idiom_test_2', 2);
INSERT INTO public.proverb VALUES (nextval('proverb_id_sequence'), 'proverb_test_2', 2);
INSERT INTO public.quote VALUES (nextval('quote_id_sequence'), 'quote_test_2', 2);

INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES
    (nextval('localized_text_id_sequence'), 'example', 3, 'note', 'pl', 'example_note_test_3'),
    (nextval('localized_text_id_sequence'), 'example', 4, 'note', 'pl', 'example_note_test_4'),
    (nextval('localized_text_id_sequence'), 'idiom', 2, 'note', 'pl', 'idiom_note_test_2'),
    (nextval('localized_text_id_sequence'), 'proverb', 2, 'note', 'pl', 'proverb_note_test_2'),
    (nextval('localized_text_id_sequence'), 'quote', 2, 'note', 'pl', 'quote_note_test_2');
