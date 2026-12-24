-- Blog schema (PostgreSQL)
CREATE TABLE users (
  id bigint PRIMARY KEY,
  email varchar(255) UNIQUE NOT NULL,
  display_name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE posts (
  id bigint PRIMARY KEY,
  author_id bigint NOT NULL REFERENCES users(id),
  editor_id bigint REFERENCES users(id),
  title text NOT NULL,
  body text,
  published_at timestamptz
);
CREATE TABLE comments (
  id bigint PRIMARY KEY,
  post_id bigint NOT NULL REFERENCES posts(id),
  author_id bigint NOT NULL REFERENCES users(id),
  parent_id bigint REFERENCES comments(id),
  body text NOT NULL
);
CREATE TABLE tags (
  id bigint PRIMARY KEY,
  label varchar(60) UNIQUE NOT NULL
);
CREATE TABLE post_tags (
  post_id bigint NOT NULL REFERENCES posts(id),
  tag_id bigint NOT NULL REFERENCES tags(id),
  PRIMARY KEY (post_id, tag_id)
);
CREATE TABLE categories (
  id bigint PRIMARY KEY,
  parent_id bigint REFERENCES categories(id),
  name text NOT NULL
);
