CREATE TABLE measurements (
  id uuid PRIMARY KEY,
  label varchar(255),
  amount numeric(10,2),
  ratio double precision,
  tags text[],
  scores int[],
  payload jsonb,
  recorded_at timestamp with time zone NOT NULL,
  day date,
  active boolean NOT NULL DEFAULT true
);
