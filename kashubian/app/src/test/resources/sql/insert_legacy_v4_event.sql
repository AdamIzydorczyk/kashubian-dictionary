-- A row of contract version 4: the shape just before a meaning became a link to a sense (D8 of
-- SENSE_PLAN.md). Its payload describes a meaning that is a sense and a link at once — the
-- definition, the etymology and the translations are all on the meaning, and no sense id exists
-- to name — so it cannot be read by this build's shapes, which put those fields on a `sense` and
-- leave the link a position and a target. D9 refuses to map it: deciding where such a meaning's
-- definition goes would be inventing a sense on the reader's behalf.
insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
values (nextval('event_id_sequence'),
        'CREATE_ENTRY',
        '{"entryDto": {"word": "a-word-from-v4", "priority": false,
                       "partOfSpeech": "NOUN", "partOfSpeechSubType": "NEUTER",
                       "meanings": [{"translation": {"polish": "słowo"},
                                     "definition": {"polish": "słowo"}}]},
          "entryId": 1, "meaningIds": [1], "homographNumber": 1}',
        'seeded', timestamp '2026-12-27 00:00:00', 4);
