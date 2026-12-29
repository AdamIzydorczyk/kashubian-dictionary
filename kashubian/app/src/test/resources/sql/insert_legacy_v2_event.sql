-- A row of contract version 2: the shape before texts became languages, when a note or a
-- definition was one untyped string. This build writes version 3, where those fields are
-- objects naming their languages, so such a payload cannot be read here.
insert into event (id, event_type, event, invoked_by, invoked_at, event_version)
values (nextval('event_id_sequence'),
        'CREATE_ENTRY',
        '{"entryDto": {"word": "untyped-text-word", "note": "one string, no language",
                       "meanings": [{"translation": {"polish": "słowo"},
                                     "definition": "one string, no language"}]},
          "entryId": 1, "meaningIds": [1]}',
        'seeded', timestamp '2026-12-01 00:00:00', 2);
