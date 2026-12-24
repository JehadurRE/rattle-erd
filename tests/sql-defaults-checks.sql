CREATE TABLE products (
  id bigint PRIMARY KEY,
  price numeric(10,2) NOT NULL CHECK (price >= 0),
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','live')),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE reviews (
  id bigint PRIMARY KEY,
  product_id bigint NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  stars int NOT NULL CHECK (stars BETWEEN 1 AND 5),
  UNIQUE (product_id, stars)
);
