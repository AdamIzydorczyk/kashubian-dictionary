-- A row as the event log looked before the version column existed (V1_0_5__event.sql):
-- no event_version, so the column's default marks it as contract version 1.
insert into event (id, event_type, event, invoked_by, invoked_at)
values (nextval('event_id_sequence'),
        'CREATE_ENTRY',
        '{"entryDto": {"word": "legacy-word"}, "auditingInformation": {"userName": "seeded", "executionTime": "2020-01-01T00:00:00"}}',
        'seeded',
        timestamp '2020-01-01 00:00:00');
