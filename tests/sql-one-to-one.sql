CREATE TABLE users (id bigint PRIMARY KEY, email text UNIQUE NOT NULL);
CREATE TABLE profiles (
  user_id bigint PRIMARY KEY REFERENCES users(id),
  bio text,
  avatar_url text
);
CREATE TABLE settings (
  id bigint PRIMARY KEY,
  user_id bigint UNIQUE NOT NULL REFERENCES users(id),
  theme varchar(20) NOT NULL DEFAULT 'light'
);
