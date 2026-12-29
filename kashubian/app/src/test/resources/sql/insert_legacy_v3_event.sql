-- A row of contract version 3: the shape just before the homograph sense number joined the
-- create payload. It reads like this build's shapes - its texts are already languages - so only
-- the version says it is not readable here: this build would have to invent a sense number for
-- it, and D5 of HOMOGRAPH_PLAN.md refuses to guess one.
insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
values (nextval('event_id_sequence'),
        'CREATE_ENTRY',
        '{"entryDto": {"word": "a-word-from-v3", "priority": false,
                       "partOfSpeech": "NOUN", "partOfSpeechSubType": "NEUTER",
                       "meanings": [{"translation": {"polish": "słowo"},
                                     "definition": {"polish": "słowo"}}]},
          "entryId": 1, "meaningIds": [1]}',
        'seeded', timestamp '2026-12-15 00:00:00', 3);
