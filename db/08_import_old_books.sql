-- =====================================================================
-- library  |  08_import_old_books.sql
-- Converts rows from the OLD books table to the new structure.
--
-- Paste old rows into the INSERT INTO old_books below, unchanged.
-- A book whose ISBN already exists is skipped, so re-running is safe.
-- Any error stops the import and nothing is saved.
-- =====================================================================
SET NAMES utf8mb4;
USE library;

-- The old table had no price, but the new one requires it. It limits
-- overdue fines and sets the lost-book fine, so correct it later.
SET @default_price = 1000.00;

DROP TEMPORARY TABLE IF EXISTS old_books;
CREATE TEMPORARY TABLE old_books (
  id                VARCHAR(10)  NOT NULL PRIMARY KEY,
  title             VARCHAR(255) NOT NULL,
  author            VARCHAR(500) NOT NULL,
  available_copies  INT          NOT NULL,
  genre             VARCHAR(100) NOT NULL,
  active            TINYINT(1)   NOT NULL,
  available         TINYINT(1)   NOT NULL,
  isbn              VARCHAR(17)  NOT NULL UNIQUE
);

INSERT INTO old_books (id, title, author, available_copies, genre, active, available, isbn) VALUES
('B001',	'The C Programming Language',	'Brian W. Kernighan, Dennis M. Ritchie',	10,	'Programming',	1,	1,	'9780131103627'),
('B002',	'Introduction to Algorithms',	'Thomas H. Cormen, Charles E. Leiserson, Ronald L. Rivest, Clifford Stein',	8,	'Algorithms',	1,	1,	'9780262046305'),
('B003',	'Algorithms (4th Edition)',	'Robert Sedgewick, Kevin Wayne',	6,	'Algorithms',	1,	1,	'9780321573513'),
('B004',	'The Algorithm Design Manual',	'Steven S. Skiena',	4,	'Algorithms',	1,	1,	'9783030542559'),
('B005',	'Cracking the Coding Interview',	'Gayle Laakmann McDowell',	9,	'Interview Prep',	1,	1,	'9780984782857');

START TRANSACTION;

-- Show the books that already exist, then leave them out
SELECT o.id AS skipped_id, o.title, b.book_id AS existing_book_id
  FROM old_books o JOIN books b ON b.isbn = o.isbn;
DELETE o FROM old_books o JOIN books b ON b.isbn = o.isbn;

-- 1. genre -> categories
INSERT INTO categories (name)
SELECT DISTINCT o.genre
  FROM old_books o LEFT JOIN categories c ON c.name = o.genre
 WHERE c.category_id IS NULL;

-- 2. books (trg_books_bi gives each one the next ID; the old IDs are not
--    reused, because B001 etc. may already belong to another book)
INSERT INTO books (isbn, title, category_id, list_price, is_active)
SELECT o.isbn, o.title, c.category_id, @default_price, o.active
  FROM old_books o JOIN categories c ON c.name = o.genre
 ORDER BY o.id;

-- 3. 'Author A, Author B' -> one row per author
DROP TEMPORARY TABLE IF EXISTS old_book_authors;
CREATE TEMPORARY TABLE old_book_authors (
  book_id       VARCHAR(10)      NOT NULL,
  author_order  TINYINT UNSIGNED NOT NULL,
  full_name     VARCHAR(150)     NOT NULL
);
INSERT INTO old_book_authors (book_id, author_order, full_name)
SELECT b.book_id, j.author_order, TRIM(j.full_name) AS full_name
  FROM old_books o
  JOIN books b ON b.isbn = o.isbn
  JOIN JSON_TABLE(
         CONCAT('["', REPLACE(REPLACE(REPLACE(o.author, '\\', '\\\\'), '"', '\\"'), ',', '","'), '"]'),
         '$[*]' COLUMNS (author_order FOR ORDINALITY,
                         full_name VARCHAR(150) PATH '$')) AS j;

INSERT INTO authors (full_name)
SELECT DISTINCT x.full_name
  FROM old_book_authors x LEFT JOIN authors a ON a.full_name = x.full_name
 WHERE a.author_id IS NULL;

INSERT INTO book_authors (book_id, author_id, author_order)
SELECT x.book_id, MIN(a.author_id), x.author_order
  FROM old_book_authors x JOIN authors a ON a.full_name = x.full_name
 GROUP BY x.book_id, x.full_name, x.author_order;

-- 4. available_copies -> one row per physical copy
INSERT INTO book_copies (book_id, accession_no, acquired_on)
WITH RECURSIVE numbers AS (
  SELECT 1 AS n UNION ALL SELECT n + 1 FROM numbers WHERE n < 500
)
SELECT b.book_id, CONCAT(b.book_id, '-', LPAD(n, 3, '0')), CURDATE()
  FROM old_books o
  JOIN books b   ON b.isbn = o.isbn
  JOIN numbers   ON n <= o.available_copies;

COMMIT;

-- Books imported by this run
SELECT o.id AS old_id, b.book_id, b.title, c.name AS category,
       (SELECT GROUP_CONCAT(a.full_name ORDER BY ba.author_order SEPARATOR ', ')
          FROM book_authors ba JOIN authors a ON a.author_id = ba.author_id
         WHERE ba.book_id = b.book_id) AS authors,
       (SELECT COUNT(*) FROM book_copies bc WHERE bc.book_id = b.book_id) AS copies
  FROM old_books o
  JOIN books b      ON b.isbn = o.isbn
  JOIN categories c ON c.category_id = b.category_id
 ORDER BY o.id;
