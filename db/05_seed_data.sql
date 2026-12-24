-- =====================================================================
-- library  |  05_seed_data.sql   (SAMPLE DATA - for demo / testing only)
--
-- * Needs 01..04 loaded first. Run on an EMPTY database (fresh 01_schema).
-- * All dates are relative to CURDATE(), so the analytics views always
--   have "recent" data whenever you load this.
-- * ISBNs are sample values - verify before using in production.
-- * Password hashes are placeholders, NOT real hashes.
-- * The history generator is deterministic: same data every run.
-- =====================================================================
USE library;

-- ---------------------------------------------------------------------
-- Reference data
-- ---------------------------------------------------------------------
INSERT INTO departments (department_id, code, name) VALUES
  ('D001', 'CSE',   'Computer Science and Engineering'),
  ('D002', 'ECE',   'Electronics and Communication Engineering'),
  ('D003', 'MECH',  'Mechanical Engineering'),
  ('D004', 'CIVIL', 'Civil Engineering'),
  ('D005', 'MBA',   'Master of Business Administration');

INSERT INTO categories (category_id, name, parent_category_id) VALUES
  ('C001', 'Engineering', NULL),
  ('C002', 'Computer Science', 'C001'),
  ('C003', 'Electronics', 'C001'),
  ('C004', 'Mechanical', 'C001'),
  ('C005', 'Mathematics', NULL),
  ('C006', 'Management', NULL);

INSERT INTO loan_policies (policy_id, name, max_books, loan_days, max_renewals, renewal_days,
                           fine_per_day, fine_block_limit, lost_book_fee) VALUES
  (1, 'UG',       3, 14, 2,  7, 2.00, 100.00, 100.00),
  (2, 'PG',       5, 21, 2,  7, 2.00, 200.00, 100.00),
  (3, 'RESEARCH', 10, 30, 3, 14, 1.00, 500.00, 100.00);

INSERT INTO publishers (publisher_id, name, city) VALUES
  ('P001', 'Prentice Hall', 'Upper Saddle River'),
  ('P002', 'MIT Press', 'Cambridge'),
  ('P003', 'Addison-Wesley', 'Boston'),
  ('P004', 'Pearson', 'London'),
  ('P005', 'Cambridge University Press', 'Cambridge'),
  ('P006', 'Pragmatic Bookshelf', 'Raleigh'),
  ('P007', 'Farrar, Straus and Giroux', 'New York'),
  ('P008', 'Crown Business', 'New York'),
  ('P009', 'Khanna Publishers', 'New Delhi'),
  ('P010', 'McGraw-Hill', 'New York');

INSERT INTO authors (author_id, full_name) VALUES
  (1, 'Robert C. Martin'), (2, 'Brian W. Kernighan'), (3, 'Dennis M. Ritchie'),
  (4, 'Thomas H. Cormen'), (5, 'Charles E. Leiserson'), (6, 'Ronald L. Rivest'), (7, 'Clifford Stein'),
  (8, 'Erich Gamma'), (9, 'Richard Helm'), (10, 'Ralph Johnson'), (11, 'John Vlissides'),
  (12, 'Joshua Bloch'), (13, 'Paul Horowitz'), (14, 'Winfield Hill'),
  (15, 'Harold Abelson'), (16, 'Gerald Jay Sussman'), (17, 'Andrew Hunt'), (18, 'David Thomas'),
  (19, 'Frederick P. Brooks Jr.'), (20, 'Daniel Kahneman'), (21, 'Peter Thiel'), (22, 'Blake Masters'),
  (23, 'B. S. Grewal'), (24, 'S. Timoshenko');

INSERT INTO books (book_id, isbn, title, edition, publisher_id, category_id, publication_year, pages, list_price) VALUES
  ('B001',  '9780132350884', 'Clean Code', NULL, 'P001', 'C002', 2008, 464, 1200.00),
  ('B002',  '9780131103627', 'The C Programming Language', '2nd', 'P001', 'C002', 1988, 272, 850.00),
  ('B003',  '9780262046305', 'Introduction to Algorithms', '4th', 'P002', 'C002', 2022, 1312, 1800.00),
  ('B004',  '9780201633610', 'Design Patterns', NULL, 'P003', 'C002', 1994, 416, 1100.00),
  ('B005',  '9780134685991', 'Effective Java', '3rd', 'P003', 'C002', 2018, 412, 1500.00),
  ('B006',  '9780134494166', 'Clean Architecture', NULL, 'P001', 'C002', 2017, 432, 1300.00),
  ('B007',  '9780521809269', 'The Art of Electronics', '3rd', 'P005', 'C003', 2015, 1192, 3500.00),
  ('B008',  '9780262510875', 'Structure and Interpretation of Computer Programs', '2nd', 'P002', 'C002', 1996, 657, 900.00),
  ('B009',  '9780135957059', 'The Pragmatic Programmer', '20th Anniversary', 'P006', 'C002', 2019, 352, 1400.00),
  ('B010', '9780201835953', 'The Mythical Man-Month', 'Anniversary', 'P003', 'C002', 1995, 336, 700.00),
  ('B011', '9780374533557', 'Thinking, Fast and Slow', NULL, 'P007', 'C006', 2011, 499, 600.00),
  ('B012', '9780804139298', 'Zero to One', NULL, 'P008', 'C006', 2014, 224, 500.00),
  ('B013', NULL,            'Higher Engineering Mathematics', '44th', 'P009', 'C005', 2017, 1300, 800.00),
  ('B014', NULL,            'Engineering Mechanics', NULL, 'P010', 'C004', 1956, 520, 650.00);

INSERT INTO book_authors (book_id, author_id, author_order) VALUES
  ('B001',1,1), ('B002',2,1), ('B002',3,2), ('B003',4,1), ('B003',5,2), ('B003',6,3), ('B003',7,4),
  ('B004',8,1), ('B004',9,2), ('B004',10,3), ('B004',11,4), ('B005',12,1), ('B006',1,1), ('B007',13,1), ('B007',14,2),
  ('B008',15,1), ('B008',16,2), ('B009',17,1), ('B009',18,2), ('B010',19,1), ('B011',20,1), ('B012',21,1), ('B012',22,2),
  ('B013',23,1), ('B014',24,1);

-- ---------------------------------------------------------------------
-- Users: librarians L001-L003, students S001-S008 (placeholder password hashes!)
-- ---------------------------------------------------------------------
INSERT INTO users (user_id, user_type, email, password_hash, full_name, phone) VALUES
  ('L001',  'LIBRARIAN', 'meera.iyer@college.example',  '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Meera Iyer',    '9000000001'),
  ('L002',  'LIBRARIAN', 'suresh.naidu@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Suresh Naidu',  '9000000002'),
  ('L003',  'LIBRARIAN', 'anita.rao@college.example',   '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Anita Rao',     '9000000003'),
  ('S001',  'STUDENT',   'aarav.sharma@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Aarav Sharma',  '9100000004'),
  ('S002',  'STUDENT',   'diya.reddy@college.example',  '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Diya Reddy',    '9100000005'),
  ('S003',  'STUDENT',   'rohan.verma@college.example', '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Rohan Verma',   '9100000006'),
  ('S004',  'STUDENT',   'sneha.patil@college.example', '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Sneha Patil',   '9100000007'),
  ('S005',  'STUDENT',   'karthik.nair@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Karthik Nair',  '9100000008'),
  ('S006',  'STUDENT',   'fatima.khan@college.example', '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Fatima Khan',   '9100000009'),
  ('S007', 'STUDENT',   'vikram.singh@college.example','$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Vikram Singh',  '9100000010'),
  ('S008', 'STUDENT',   'priya.menon@college.example', '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Priya Menon',   '9100000011');

INSERT INTO librarians (user_id, employee_code, designation, can_waive_fines, joined_on) VALUES
  ('L001', 'LIB-001', 'HEAD_LIBRARIAN',      1, '2015-06-01'),
  ('L002', 'LIB-002', 'ASSISTANT_LIBRARIAN', 0, '2019-08-12'),
  ('L003', 'LIB-003', 'LIBRARY_CLERK',       0, '2022-01-17');

-- trg_students_ai creates each student's fine account automatically
INSERT INTO students (user_id, roll_no, department_id, program, admission_year, current_year, policy_id) VALUES
  ('S001',  'CSE21B001',  'D001', 'B.Tech', 2021, 4, 1),
  ('S002',  'CSE22B014',  'D001', 'B.Tech', 2022, 3, 1),
  ('S003',  'ECE22B007',  'D002', 'B.Tech', 2022, 3, 1),
  ('S004',  'ECE23B021',  'D002', 'B.Tech', 2023, 2, 1),
  ('S005',  'MEC23B005',  'D003', 'B.Tech', 2023, 2, 1),
  ('S006',  'CIV24B011',  'D004', 'B.Tech', 2024, 1, 1),
  ('S007', 'MBA24P003',  'D005', 'MBA',    2024, 2, 2),
  ('S008', 'CSE23R002',  'D001', 'PhD',    2023, 3, 3);

-- ---------------------------------------------------------------------
-- Library funds + stock. Opening grant first, so purchases (DEBITs
-- posted automatically by trg_book_copies_ai) have money to draw on.
-- ---------------------------------------------------------------------
INSERT INTO library_ledger (entry_date, entry_type, direction, amount, description)
VALUES (TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 760 DAY), '10:00:00'), 'OTHER_INCOME', 'CREDIT', 150000.00,
        'Annual library grant');

-- Copies per book (27 in total). Purchase price = 90 % of list price.
INSERT INTO book_copies (book_id, accession_no, shelf_location, acquired_on, purchase_price, vendor)
SELECT b.book_id,
       CONCAT('ACC-', LPAD(ROW_NUMBER() OVER (ORDER BY b.book_id, n.i), 4, '0')),
       CONCAT('R', SUBSTRING(b.book_id, 2), '-S', n.i),
       DATE_SUB(CURDATE(), INTERVAL (700 - CAST(SUBSTRING(b.book_id, 2) AS UNSIGNED) * 17 - n.i * 3) DAY),
       ROUND(b.list_price * 0.90, 2),
       'Campus Books Pvt Ltd'
  FROM books b
  JOIN (SELECT 1 AS i UNION ALL SELECT 2 UNION ALL SELECT 3) n
    ON n.i <= CASE b.book_id WHEN 'B001' THEN 3 WHEN 'B002' THEN 2 WHEN 'B003' THEN 3 WHEN 'B004' THEN 2 WHEN 'B005' THEN 2
                             WHEN 'B006' THEN 1 WHEN 'B007' THEN 2 WHEN 'B008' THEN 1 WHEN 'B009' THEN 2 WHEN 'B010' THEN 1
                             WHEN 'B011' THEN 2 WHEN 'B012' THEN 1 WHEN 'B013' THEN 3 WHEN 'B014' THEN 2 END
 ORDER BY b.book_id, n.i;
-- Accessions: b1=0001-0003, b2=0004-0005, b3=0006-0008, b4=0009-0010, b5=0011-0012, b6=0013,
--             b7=0014-0015, b8=0016, b9=0017-0018, b10=0019, b11=0020-0021, b12=0022,
--             b13=0023-0025, b14=0026-0027

-- ---------------------------------------------------------------------
-- ~12 months of borrowing history (closed loans, imported as RETURNED).
-- Popularity is deliberately skewed so every performance tier appears:
--   busy : books 1,3,9,5,13   quiet : 2,8,14,12   rare : 4,10   never borrowed : 6,7,11
-- ---------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_seed_loans;
CREATE TEMPORARY TABLE tmp_seed_loans AS
WITH RECURSIVE n AS (SELECT 1 AS k UNION ALL SELECT k + 1 FROM n WHERE k < 10),
stu AS (SELECT user_id, policy_id, ROW_NUMBER() OVER (ORDER BY user_id) - 1 AS rn FROM students),
lib AS (SELECT user_id, ROW_NUMBER() OVER (ORDER BY user_id) - 1 AS rn FROM librarians),
per_copy AS (
  SELECT bc.copy_id,
         CASE bc.book_id WHEN 'B001' THEN 9 WHEN 'B003' THEN 8 WHEN 'B009' THEN 7 WHEN 'B005' THEN 6 WHEN 'B013' THEN 5
                         WHEN 'B012' THEN 4 WHEN 'B002' THEN 3 WHEN 'B008' THEN 2 WHEN 'B014' THEN 2
                         WHEN 'B004' THEN 1 WHEN 'B010' THEN 1 ELSE 0 END AS loans_per_copy
    FROM book_copies bc
)
SELECT pc.copy_id, n.k,
       st.user_id AS student_id,
       lb.user_id AS issuer_id,
       lb2.user_id AS receiver_id,
       DATE_SUB(CURDATE(), INTERVAL (340 - MOD(pc.copy_id, 9) - (n.k - 1) * 34) DAY) AS issued_on,
       p.loan_days,
       4 + MOD(pc.copy_id * 3 + n.k * 5, 16) AS days_held
  FROM per_copy pc
  JOIN n ON n.k <= pc.loans_per_copy
  JOIN stu st ON st.rn  = MOD(pc.copy_id + n.k, (SELECT COUNT(*) FROM students))
  JOIN loan_policies p ON p.policy_id = st.policy_id
  JOIN lib lb  ON lb.rn  = MOD(pc.copy_id + n.k, (SELECT COUNT(*) FROM librarians))
  JOIN lib lb2 ON lb2.rn = MOD(pc.copy_id + n.k + 1, (SELECT COUNT(*) FROM librarians));

INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, returned_on, received_by, status)
SELECT copy_id, student_id, issuer_id, issued_on,
       DATE_ADD(issued_on, INTERVAL loan_days DAY),
       DATE_ADD(issued_on, INTERVAL days_held DAY),
       receiver_id, 'RETURNED'
  FROM tmp_seed_loans
 ORDER BY copy_id, k;
DROP TEMPORARY TABLE tmp_seed_loans;

-- Overdue fines for every late historical return (days late x rate, capped at book price)
DROP TEMPORARY TABLE IF EXISTS tmp_seed_fines;
CREATE TEMPORARY TABLE tmp_seed_fines AS
SELECT bl.student_id, bl.loan_id, bl.returned_on, bl.received_by,
       DATEDIFF(bl.returned_on, bl.due_date) AS late_days,
       LEAST(DATEDIFF(bl.returned_on, bl.due_date) * p.fine_per_day, b.list_price) AS amount
  FROM book_loans bl
  JOIN students s      ON s.user_id   = bl.student_id
  JOIN loan_policies p ON p.policy_id = s.policy_id
  JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
  JOIN books b         ON b.book_id   = bc.book_id
 WHERE bl.status = 'RETURNED' AND bl.returned_on > bl.due_date;

INSERT INTO fines (student_id, loan_id, fine_type, amount, overdue_days, assessed_on, assessed_by)
SELECT student_id, loan_id, 'OVERDUE', amount, late_days, returned_on, received_by
  FROM tmp_seed_fines ORDER BY loan_id;
DROP TEMPORARY TABLE tmp_seed_fines;

-- Payments: fine_id%5 in (1,2,3) paid in full, 4 half paid, 0 left unpaid
DROP TEMPORARY TABLE IF EXISTS tmp_seed_payments;
CREATE TEMPORARY TABLE tmp_seed_payments AS
SELECT f.fine_id,
       IF(MOD(f.fine_id, 5) = 4, ROUND(f.amount / 2, 2), f.amount) AS amount,
       TIMESTAMP(DATE_ADD(f.assessed_on, INTERVAL MOD(f.fine_id, 6) DAY), '11:30:00') AS paid_on,
       ELT(MOD(f.fine_id, 4) + 1, 'CASH', 'UPI', 'CARD', 'NET_BANKING') AS method,
       f.assessed_by AS received_by
  FROM fines f
 WHERE MOD(f.fine_id, 5) IN (1, 2, 3, 4);

INSERT INTO fine_payments (fine_id, amount, paid_on, method, reference_no, received_by)
SELECT fine_id, amount, paid_on, method,
       IF(method = 'CASH', NULL, CONCAT('TXN', LPAD(fine_id, 8, '0'))), received_by
  FROM tmp_seed_payments ORDER BY paid_on, fine_id;
DROP TEMPORARY TABLE tmp_seed_payments;

UPDATE fine_payments
   SET receipt_no = CONCAT('RCT-', DATE_FORMAT(paid_on, '%Y%m'), '-', LPAD(payment_id, 6, '0'))
 WHERE receipt_no IS NULL;

-- ---------------------------------------------------------------------
-- Live scenarios: exercise every stored procedure (head librarian = L001,
-- assistant = L002, clerk = L003). Result sets from the CALLs print as output.
-- ---------------------------------------------------------------------

-- 1. Head librarian waives one unpaid fine (medical reason)
SET @waive_fine = (SELECT MIN(fine_id) FROM fines WHERE status = 'PENDING');
CALL sp_waive_fine(@waive_fine, NULL, 'Student hospitalised during due period', 'L001');

-- 2. A lost book: back-dated open loan, then reported lost today
-- (copy ids are resolved into variables first: MySQL does not allow reading book_copies in the
--  same statement whose trigger updates it)
SET @copy = (SELECT copy_id FROM book_copies WHERE accession_no = 'ACC-0005');
INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, status)
VALUES (@copy, 'S006', 'L002', DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 56 DAY), 'ISSUED');
SET @lost_loan = LAST_INSERT_ID();
CALL sp_mark_lost(@lost_loan, 'L002');
SET @lost_fine = (SELECT fine_id FROM fines WHERE loan_id = @lost_loan AND fine_type = 'LOST_BOOK');
CALL sp_record_payment(@lost_fine, 500.00, 'UPI', 'UPI-DEMO-0001', 'L003');       -- part payment

-- 3. An overdue open loan (shows up in v_overdue_loans)
SET @copy = (SELECT copy_id FROM book_copies WHERE accession_no = 'ACC-0009');
INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, status)
VALUES (@copy, 'S005', 'L003', DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_SUB(CURDATE(), INTERVAL 11 DAY), 'ISSUED');

-- 4. Normal issues today, and one renewal
CALL sp_issue_book('ACC-0010', 'S002', 'L001');
CALL sp_issue_book('ACC-0019', 'S003', 'L002');
CALL sp_issue_book('ACC-0016', 'S007', 'L003');
SET @renew_loan = (SELECT bl.loan_id FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id
                    WHERE bc.accession_no = 'ACC-0010' AND bl.status = 'ISSUED');
CALL sp_renew_loan(@renew_loan, 'L002');

-- 5. Late return today (6 days late -> OVERDUE fine) followed by a damage report + payment + repair
SET @copy = (SELECT copy_id FROM book_copies WHERE accession_no = 'ACC-0003');
INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, status)
VALUES (@copy, 'S004', 'L001', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY), 'ISSUED');
SET @late_loan = LAST_INSERT_ID();
CALL sp_return_book(@late_loan, 'L002', NULL);
CALL sp_report_damage(@copy, @late_loan,
                      'MODERATE', 'Coffee spill - pages 120-160 stained and warped', 200.00, 150.00, 'L002');
SET @dmg_fine = (SELECT fine_id FROM fines WHERE loan_id = @late_loan AND fine_type = 'DAMAGE');
CALL sp_record_payment(@dmg_fine, 150.00, 'CASH', NULL, 'L003');
SET @dmg_id = (SELECT damage_id FROM damage_reports WHERE loan_id = @late_loan);
CALL sp_repair_copy(@dmg_id, 180.00, 'L002');

-- 6. Shelf damage with no borrower: one unusable (written off), one awaiting repair
CALL sp_report_damage((SELECT copy_id FROM book_copies WHERE accession_no = 'ACC-0027'), NULL,
                      'UNUSABLE', 'Water damage - binding and pages destroyed', 0, 0, 'L001');
CALL sp_report_damage((SELECT copy_id FROM book_copies WHERE accession_no = 'ACC-0021'), NULL,
                      'MINOR', 'Loose cover - needs re-binding', 60.00, 0, 'L003');

-- 7. Register a new student with the procedure (no loans yet)
CALL sp_register_student('nikhil.rao@college.example', '$2b$12$SAMPLE_NOT_A_REAL_HASH', 'Nikhil Rao',
                         '9100000012', 'CSE25B030', 'CSE', 'B.Tech', 2025, 1, 'UG');
