-- a leading comment
CREATE TABLE widgets (
  id int PRIMARY KEY, -- the key
  /* block
     comment */
  name text NOT NULL
);
COMMENT ON TABLE widgets IS 'All the widgets';
COMMENT ON COLUMN widgets.name IS 'Display name';
