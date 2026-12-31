-- Five entries, each one meaning, linked in a base chain and a hypernym chain (the hypernym
-- edge sits on the `sense` since V1_0_18 — with the paired ids these are the same values the
-- `meaning` chain used to hold).
--
-- A search key is never written by hand here: the fixture states the word and
-- `public.normalize_text()` derives it — the rule V1_0_47's CHECK asks of every row, this table's
-- included. All five words fold to one key, which is the point of a fixture about the base chain:
-- a search reaches them all, and the ids are what the tests address them by.
INSERT INTO public.kashubian_entry (id,priority,part_of_speech,part_of_speech_sub_type,word,normalized_word,base_id) VALUES
(nextval('kashubian_entry_id_sequence'),false,'PRONOUN','NUMERAL_PRONOUN','test_word_1', public.normalize_text('test_word_1'),NULL);
INSERT INTO public.sense (id, hyperonym_id) VALUES
(nextval('sense_id_sequence'),NULL);
INSERT INTO public.meaning (id, entry_id, sense_id, position) VALUES
(nextval('meaning_id_sequence'),1,currval('sense_id_sequence'),1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'),'sense',1,'definition','pl','def1');
INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 1, 'pl', 'test_pl', public.normalize_text('test_pl'));

INSERT INTO public.kashubian_entry (id,priority,part_of_speech,part_of_speech_sub_type,word,normalized_word,base_id) VALUES
(nextval('kashubian_entry_id_sequence'),true,'PRONOUN','NUMERAL_PRONOUN','test_word_2', public.normalize_text('test_word_2'),1);
INSERT INTO public.sense (id, hyperonym_id) VALUES
(nextval('sense_id_sequence'),1);
INSERT INTO public.meaning (id, entry_id, sense_id, position) VALUES
(nextval('meaning_id_sequence'),2,currval('sense_id_sequence'),1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'),'sense',2,'definition','pl','def5');
INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 2, 'pl', 'test_pl', public.normalize_text('test_pl'));

INSERT INTO public.kashubian_entry (id,priority,part_of_speech,part_of_speech_sub_type,word,normalized_word,base_id) VALUES
(nextval('kashubian_entry_id_sequence'),true,'PRONOUN','NUMERAL_PRONOUN','test_word_3', public.normalize_text('test_word_3'),2);
INSERT INTO public.sense (id, hyperonym_id) VALUES
(nextval('sense_id_sequence'),2);
INSERT INTO public.meaning (id, entry_id, sense_id, position) VALUES
(nextval('meaning_id_sequence'),3,currval('sense_id_sequence'),1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'),'sense',3,'definition','pl','def5');
INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 3, 'pl', 'test_pl', public.normalize_text('test_pl'));

INSERT INTO public.kashubian_entry (id,priority,part_of_speech,part_of_speech_sub_type,word,normalized_word,base_id) VALUES
(nextval('kashubian_entry_id_sequence'),true,'PRONOUN','NUMERAL_PRONOUN','test_word_4', public.normalize_text('test_word_4'),3);
INSERT INTO public.sense (id, hyperonym_id) VALUES
(nextval('sense_id_sequence'),3);
INSERT INTO public.meaning (id, entry_id, sense_id, position) VALUES
(nextval('meaning_id_sequence'),4,currval('sense_id_sequence'),1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'),'sense',4,'definition','pl','def5');
INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 4, 'pl', 'test_pl', public.normalize_text('test_pl'));

INSERT INTO public.kashubian_entry (id,priority,part_of_speech,part_of_speech_sub_type,word,normalized_word,base_id) VALUES
(nextval('kashubian_entry_id_sequence'),true,'PRONOUN','NUMERAL_PRONOUN','test_word_5', public.normalize_text('test_word_5'),4);
INSERT INTO public.sense (id, hyperonym_id) VALUES
(nextval('sense_id_sequence'),4);
INSERT INTO public.meaning (id, entry_id, sense_id, position) VALUES
(nextval('meaning_id_sequence'),5,currval('sense_id_sequence'),1);
INSERT INTO public.localized_text (id, owner_table, owner_id, field, language, content)
VALUES (nextval('localized_text_id_sequence'),'sense',5,'definition','pl','def5');
INSERT INTO public."translation" (id, sense_id, language, text, normalized_text) VALUES
(nextval('translation_id_sequence'), 5, 'pl', 'test_pl', public.normalize_text('test_pl'));
