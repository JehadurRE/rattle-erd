CREATE TABLE events (id bigint PRIMARY KEY, kind varchar(40) NOT NULL, at timestamptz NOT NULL);
CREATE INDEX events_kind_idx ON events(kind);
CREATE UNIQUE INDEX events_id_kind_idx ON events(id, kind);
INSERT INTO events VALUES (1, 'boot', now());
CREATE VIEW event_kinds AS SELECT DISTINCT kind FROM events;
