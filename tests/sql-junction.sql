CREATE TABLE students (id bigint PRIMARY KEY, name text NOT NULL);
CREATE TABLE courses (id bigint PRIMARY KEY, code varchar(12) UNIQUE NOT NULL, title text);
CREATE TABLE enrollments (
  student_id bigint NOT NULL REFERENCES students(id),
  course_id bigint NOT NULL REFERENCES courses(id),
  grade varchar(2),
  PRIMARY KEY (student_id, course_id)
);
