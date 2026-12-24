CREATE TABLE public.users (id bigint PRIMARY KEY, email text UNIQUE);
CREATE TABLE billing.invoices (
  id bigint PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES public.users(id),
  total numeric(12,2) NOT NULL
);
