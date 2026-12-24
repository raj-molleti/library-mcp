-- =====================================================================
-- library  |  01_schema.sql
-- College Library Management - core schema (MySQL 8.0.16+, InnoDB)
--
-- Run order: 01_schema -> 02_triggers -> 03_procedures -> 04_views_analytics
--            -> 05_seed_data (optional) -> 06_analytics_queries (examples)
--            -> 07_security_roles (optional)
--
-- WARNING: re-running this file DROPS and recreates every table
--          (and therefore all data). Do not run on a live database.
-- Currency: all money columns are in INR (DECIMAL(10,2)).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS library
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;
USE library;

SET @old_fk_checks = @@FOREIGN_KEY_CHECKS;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS book_stock_ledger;
DROP TABLE IF EXISTS library_ledger;
DROP TABLE IF EXISTS library_account;
DROP TABLE IF EXISTS account_ledger;
DROP TABLE IF EXISTS user_accounts;
DROP TABLE IF EXISTS fine_payments;
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS damage_reports;
DROP TABLE IF EXISTS loan_renewals;
DROP TABLE IF EXISTS book_loans;
DROP TABLE IF EXISTS librarians;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS loan_policies;
DROP TABLE IF EXISTS book_copies;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS publishers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS id_sequences;

SET FOREIGN_KEY_CHECKS = @old_fk_checks;

-- =====================================================================
-- 1. REFERENCE / CATALOGUE
-- =====================================================================

-- String IDs: D001 department, C001 category, P001 publisher, B001 book,
-- S001 student, L001 librarian. MySQL cannot AUTO_INCREMENT a string, so the
-- *_bi triggers in 02_triggers.sql take the next number from this table.
CREATE TABLE id_sequences (
  prefix       CHAR(1)      NOT NULL,
  last_number  INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (prefix)
) ENGINE=InnoDB COMMENT='Last number used for each string ID prefix';

INSERT INTO id_sequences (prefix) VALUES ('B'), ('C'), ('D'), ('L'), ('P'), ('S');

CREATE TABLE departments (
  department_id  VARCHAR(10) NOT NULL DEFAULT '',
  code           VARCHAR(10)  NOT NULL,
  name           VARCHAR(100) NOT NULL,
  PRIMARY KEY (department_id),
  UNIQUE KEY uq_departments_code (code),
  UNIQUE KEY uq_departments_name (name),
  CONSTRAINT ck_departments_id CHECK (department_id REGEXP '^D[0-9]{3,9}$')
) ENGINE=InnoDB COMMENT='College departments (students belong to one)';

CREATE TABLE categories (
  category_id         VARCHAR(10) NOT NULL DEFAULT '',
  name                VARCHAR(100) NOT NULL,
  parent_category_id  VARCHAR(10) NULL,
  PRIMARY KEY (category_id),
  UNIQUE KEY uq_categories_name (name),
  KEY ix_categories_parent (parent_category_id),
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_category_id) REFERENCES categories (category_id),
  CONSTRAINT ck_categories_id CHECK (category_id REGEXP '^C[0-9]{3,9}$')
) ENGINE=InnoDB COMMENT='Subject classification, optional one-level-up hierarchy';

CREATE TABLE publishers (
  publisher_id  VARCHAR(10) NOT NULL DEFAULT '',
  name          VARCHAR(150) NOT NULL,
  city          VARCHAR(80)  NULL,
  PRIMARY KEY (publisher_id),
  UNIQUE KEY uq_publishers_name (name),
  CONSTRAINT ck_publishers_id CHECK (publisher_id REGEXP '^P[0-9]{3,9}$')
) ENGINE=InnoDB;

CREATE TABLE authors (
  author_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name  VARCHAR(150) NOT NULL,
  PRIMARY KEY (author_id),
  KEY ix_authors_name (full_name)
) ENGINE=InnoDB;

-- A "book" is the bibliographic title/edition. Physical items are book_copies.
CREATE TABLE books (
  book_id           VARCHAR(10) NOT NULL DEFAULT '',
  isbn              VARCHAR(17)  NULL,
  title             VARCHAR(255) NOT NULL,
  subtitle          VARCHAR(255) NULL,
  edition           VARCHAR(30)  NULL,
  publisher_id      VARCHAR(10) NULL,
  category_id       VARCHAR(10) NOT NULL,
  publication_year  SMALLINT UNSIGNED NULL,
  language_code     CHAR(2)      NOT NULL DEFAULT 'en',
  pages             SMALLINT UNSIGNED NULL,
  list_price        DECIMAL(10,2) NOT NULL COMMENT 'Replacement value; basis for lost-book fine and overdue-fine cap',
  description       TEXT NULL,
  is_active         TINYINT(1) NOT NULL DEFAULT 1,
  created_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (book_id),
  UNIQUE KEY uq_books_isbn (isbn),
  KEY ix_books_category (category_id),
  KEY ix_books_publisher (publisher_id),
  KEY ix_books_title (title),
  FULLTEXT KEY ft_books_search (title, subtitle),
  CONSTRAINT fk_books_publisher FOREIGN KEY (publisher_id) REFERENCES publishers (publisher_id),
  CONSTRAINT fk_books_category  FOREIGN KEY (category_id)  REFERENCES categories (category_id),
  CONSTRAINT ck_books_price CHECK (list_price >= 0),
  CONSTRAINT ck_books_id CHECK (book_id REGEXP '^B[0-9]{3,9}$')
) ENGINE=InnoDB;

CREATE TABLE book_authors (
  book_id       VARCHAR(10) NOT NULL,
  author_id     INT UNSIGNED NOT NULL,
  author_order  TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (book_id, author_id),
  KEY ix_book_authors_author (author_id),
  CONSTRAINT fk_book_authors_book   FOREIGN KEY (book_id)   REFERENCES books (book_id),
  CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id) REFERENCES authors (author_id)
) ENGINE=InnoDB;

-- Each physical copy has its own accession number and lifecycle status.
-- Status changes are driven by loan/damage procedures + triggers.
CREATE TABLE book_copies (
  copy_id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  book_id          VARCHAR(10) NOT NULL,
  accession_no     VARCHAR(20)  NOT NULL,
  status           ENUM('AVAILABLE','ISSUED','DAMAGED','LOST','WITHDRAWN') NOT NULL DEFAULT 'AVAILABLE',
  condition_grade  ENUM('NEW','GOOD','FAIR','POOR') NOT NULL DEFAULT 'NEW',
  shelf_location   VARCHAR(30)  NULL,
  acquired_on      DATE NOT NULL,
  purchase_price   DECIMAL(10,2) NULL,
  vendor           VARCHAR(120) NULL,
  remarks          VARCHAR(255) NULL,
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (copy_id),
  UNIQUE KEY uq_book_copies_accession (accession_no),
  KEY ix_book_copies_book_status (book_id, status),
  KEY ix_book_copies_acquired (acquired_on),
  CONSTRAINT fk_book_copies_book FOREIGN KEY (book_id) REFERENCES books (book_id),
  CONSTRAINT ck_book_copies_price CHECK (purchase_price IS NULL OR purchase_price >= 0)
) ENGINE=InnoDB;

-- =====================================================================
-- 2. POLICIES
-- =====================================================================

CREATE TABLE loan_policies (
  policy_id                TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name                     VARCHAR(30)  NOT NULL,
  max_books                TINYINT UNSIGNED NOT NULL,
  loan_days                SMALLINT UNSIGNED NOT NULL,
  max_renewals             TINYINT UNSIGNED NOT NULL DEFAULT 1,
  renewal_days             SMALLINT UNSIGNED NOT NULL DEFAULT 7,
  fine_per_day             DECIMAL(6,2) NOT NULL,
  fine_block_limit         DECIMAL(10,2) NOT NULL COMMENT 'Cannot borrow while outstanding dues exceed this',
  lost_book_fee            DECIMAL(8,2)  NOT NULL DEFAULT 0 COMMENT 'Processing fee added to replacement cost of a lost book',
  PRIMARY KEY (policy_id),
  UNIQUE KEY uq_loan_policies_name (name),
  CONSTRAINT ck_loan_policies CHECK (max_books > 0 AND loan_days > 0 AND fine_per_day >= 0 AND fine_block_limit >= 0 AND lost_book_fee >= 0)
) ENGINE=InnoDB COMMENT='Borrowing rules per student category (UG / PG / Research ...)';

-- =====================================================================
-- 3. USERS (supertype) + STUDENTS / LIBRARIANS (subtypes)
--    Composite FK (user_id, user_type) guarantees a students row can only
--    point at a user whose user_type = 'STUDENT' (same for librarians).
-- =====================================================================

CREATE TABLE users (
  user_id        VARCHAR(10) NOT NULL DEFAULT '',
  user_type      VARCHAR(10)  NOT NULL,
  email          VARCHAR(190) NOT NULL,
  password_hash  VARCHAR(255) NOT NULL COMMENT 'bcrypt/argon2 hash only - never store plain text',
  full_name      VARCHAR(120) NOT NULL,
  phone          VARCHAR(20)  NULL,
  status         ENUM('ACTIVE','SUSPENDED','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  last_login_at  DATETIME NULL,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_users_email (email),
  UNIQUE KEY uq_users_id_type (user_id, user_type),
  CONSTRAINT ck_users_type CHECK (user_type IN ('STUDENT','LIBRARIAN')),
  CONSTRAINT ck_users_id CHECK ((user_type = 'STUDENT'   AND user_id REGEXP '^S[0-9]{3,9}$')
                             OR (user_type = 'LIBRARIAN' AND user_id REGEXP '^L[0-9]{3,9}$'))
) ENGINE=InnoDB;

CREATE TABLE students (
  user_id            VARCHAR(10) NOT NULL,
  user_type          VARCHAR(10)  NOT NULL DEFAULT 'STUDENT',
  roll_no            VARCHAR(20)  NOT NULL,
  department_id      VARCHAR(10) NOT NULL,
  program            VARCHAR(50)  NOT NULL COMMENT 'e.g. B.Tech, M.Tech, MBA, PhD',
  admission_year     SMALLINT UNSIGNED NOT NULL,
  current_year       TINYINT UNSIGNED NOT NULL DEFAULT 1,
  policy_id          TINYINT UNSIGNED NOT NULL,
  enrollment_status  ENUM('ENROLLED','GRADUATED','WITHDRAWN') NOT NULL DEFAULT 'ENROLLED',
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_students_roll (roll_no),
  KEY ix_students_department (department_id),
  KEY ix_students_policy (policy_id),
  CONSTRAINT fk_students_user       FOREIGN KEY (user_id, user_type) REFERENCES users (user_id, user_type),
  CONSTRAINT fk_students_department FOREIGN KEY (department_id) REFERENCES departments (department_id),
  CONSTRAINT fk_students_policy     FOREIGN KEY (policy_id)     REFERENCES loan_policies (policy_id),
  CONSTRAINT ck_students_type CHECK (user_type = 'STUDENT')
) ENGINE=InnoDB;

CREATE TABLE librarians (
  user_id          VARCHAR(10) NOT NULL,
  user_type        VARCHAR(10)  NOT NULL DEFAULT 'LIBRARIAN',
  employee_code    VARCHAR(20)  NOT NULL,
  designation      ENUM('HEAD_LIBRARIAN','ASSISTANT_LIBRARIAN','LIBRARY_CLERK') NOT NULL DEFAULT 'LIBRARY_CLERK',
  can_waive_fines  TINYINT(1) NOT NULL DEFAULT 0,
  joined_on        DATE NOT NULL,
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_librarians_code (employee_code),
  CONSTRAINT fk_librarians_user FOREIGN KEY (user_id, user_type) REFERENCES users (user_id, user_type),
  CONSTRAINT ck_librarians_type CHECK (user_type = 'LIBRARIAN')
) ENGINE=InnoDB;

-- =====================================================================
-- 4. TRANSACTIONS: loans, renewals, damage, fines, payments
-- =====================================================================

CREATE TABLE book_loans (
  loan_id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  copy_id        INT UNSIGNED NOT NULL,
  student_id     VARCHAR(10) NOT NULL,
  issued_by      VARCHAR(10) NOT NULL,
  issued_on      DATE NOT NULL,
  due_date       DATE NOT NULL,
  returned_on    DATE NULL,
  received_by    VARCHAR(10) NULL,
  lost_on        DATE NULL,
  status         ENUM('ISSUED','RETURNED','LOST') NOT NULL DEFAULT 'ISSUED',
  renewal_count  TINYINT UNSIGNED NOT NULL DEFAULT 0,
  notes          VARCHAR(255) NULL,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  -- Trick: unique only while the loan is open, so a copy can never be
  -- out on two open loans at once (NULLs are ignored by UNIQUE).
  open_copy_id   INT UNSIGNED GENERATED ALWAYS AS (IF(status = 'ISSUED', copy_id, NULL)) STORED,
  PRIMARY KEY (loan_id),
  UNIQUE KEY uq_loans_one_open_per_copy (open_copy_id),
  KEY ix_loans_student_status (student_id, status),
  KEY ix_loans_copy_issued (copy_id, issued_on),
  KEY ix_loans_issued_on (issued_on),
  KEY ix_loans_due (status, due_date),
  KEY ix_loans_issued_by (issued_by),
  KEY ix_loans_received_by (received_by),
  CONSTRAINT fk_loans_copy     FOREIGN KEY (copy_id)     REFERENCES book_copies (copy_id),
  CONSTRAINT fk_loans_student  FOREIGN KEY (student_id)  REFERENCES students (user_id),
  CONSTRAINT fk_loans_issuer   FOREIGN KEY (issued_by)   REFERENCES librarians (user_id),
  CONSTRAINT fk_loans_receiver FOREIGN KEY (received_by) REFERENCES librarians (user_id),
  CONSTRAINT ck_loans_dates CHECK (due_date >= issued_on),
  CONSTRAINT ck_loans_state CHECK (
       (status = 'ISSUED'   AND returned_on IS NULL     AND lost_on IS NULL)
    OR (status = 'RETURNED' AND returned_on IS NOT NULL AND lost_on IS NULL)
    OR (status = 'LOST'     AND lost_on IS NOT NULL     AND returned_on IS NULL))
) ENGINE=InnoDB;

CREATE TABLE loan_renewals (
  renewal_id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_id            BIGINT UNSIGNED NOT NULL,
  renewed_on         DATE NOT NULL,
  previous_due_date  DATE NOT NULL,
  new_due_date       DATE NOT NULL,
  renewed_by         VARCHAR(10) NOT NULL,
  PRIMARY KEY (renewal_id),
  KEY ix_renewals_loan (loan_id),
  KEY ix_renewals_by (renewed_by),
  CONSTRAINT fk_renewals_loan FOREIGN KEY (loan_id)    REFERENCES book_loans (loan_id),
  CONSTRAINT fk_renewals_by   FOREIGN KEY (renewed_by) REFERENCES librarians (user_id),
  CONSTRAINT ck_renewals_dates CHECK (new_due_date > previous_due_date)
) ENGINE=InnoDB COMMENT='Audit trail of due-date extensions';

CREATE TABLE damage_reports (
  damage_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  copy_id         INT UNSIGNED NOT NULL,
  loan_id         BIGINT UNSIGNED NULL COMMENT 'Loan during which the damage was found (NULL = found on shelf)',
  reported_by     VARCHAR(10) NOT NULL,
  reported_on     DATE NOT NULL,
  severity        ENUM('MINOR','MODERATE','SEVERE','UNUSABLE') NOT NULL,
  description     VARCHAR(500) NOT NULL,
  repair_cost     DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Estimated, later replaced by actual cost (library expense)',
  student_charge  DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Amount charged to the borrower (becomes a DAMAGE fine)',
  resolution      ENUM('OPEN','REPAIRED','WRITTEN_OFF') NOT NULL DEFAULT 'OPEN',
  resolved_on     DATE NULL,
  PRIMARY KEY (damage_id),
  KEY ix_damage_copy (copy_id),
  KEY ix_damage_loan (loan_id),
  KEY ix_damage_reported_on (reported_on),
  KEY ix_damage_reporter (reported_by),
  CONSTRAINT fk_damage_copy     FOREIGN KEY (copy_id)     REFERENCES book_copies (copy_id),
  CONSTRAINT fk_damage_loan     FOREIGN KEY (loan_id)     REFERENCES book_loans (loan_id),
  CONSTRAINT fk_damage_reporter FOREIGN KEY (reported_by) REFERENCES librarians (user_id),
  CONSTRAINT ck_damage_amounts CHECK (repair_cost >= 0 AND student_charge >= 0)
) ENGINE=InnoDB;

CREATE TABLE fines (
  fine_id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id          VARCHAR(10) NOT NULL,
  loan_id             BIGINT UNSIGNED NULL,
  damage_id           INT UNSIGNED NULL,
  fine_type           ENUM('OVERDUE','DAMAGE','LOST_BOOK','OTHER') NOT NULL,
  amount              DECIMAL(10,2) NOT NULL,
  paid_amount         DECIMAL(10,2) NOT NULL DEFAULT 0,
  waived_amount       DECIMAL(10,2) NOT NULL DEFAULT 0,
  outstanding_amount  DECIMAL(10,2) GENERATED ALWAYS AS (amount - paid_amount - waived_amount) STORED,
  status              ENUM('PENDING','PARTIALLY_PAID','PAID','WAIVED') NOT NULL DEFAULT 'PENDING',
  overdue_days        SMALLINT UNSIGNED NULL,
  assessed_on         DATE NOT NULL,
  assessed_by         VARCHAR(10) NULL,
  waive_reason        VARCHAR(255) NULL,
  waived_by           VARCHAR(10) NULL,
  waived_on           DATE NULL,
  notes               VARCHAR(255) NULL,
  created_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  -- Duplicate guards: one OVERDUE and one LOST_BOOK fine per loan, one fine per damage report.
  uniq_loan_fine      VARCHAR(40) GENERATED ALWAYS AS
                        (IF(loan_id IS NOT NULL AND fine_type IN ('OVERDUE','LOST_BOOK'), CONCAT(loan_id, ':', fine_type), NULL)) STORED,
  PRIMARY KEY (fine_id),
  UNIQUE KEY uq_fines_loan_type (uniq_loan_fine),
  UNIQUE KEY uq_fines_damage (damage_id),
  KEY ix_fines_student_status (student_id, status),
  KEY ix_fines_loan (loan_id),
  KEY ix_fines_assessed_on (assessed_on),
  KEY ix_fines_assessed_by (assessed_by),
  KEY ix_fines_waived_by (waived_by),
  CONSTRAINT fk_fines_student     FOREIGN KEY (student_id)  REFERENCES students (user_id),
  CONSTRAINT fk_fines_loan        FOREIGN KEY (loan_id)     REFERENCES book_loans (loan_id),
  CONSTRAINT fk_fines_damage      FOREIGN KEY (damage_id)   REFERENCES damage_reports (damage_id),
  CONSTRAINT fk_fines_assessed_by FOREIGN KEY (assessed_by) REFERENCES librarians (user_id),
  CONSTRAINT fk_fines_waived_by   FOREIGN KEY (waived_by)   REFERENCES librarians (user_id),
  CONSTRAINT ck_fines_amount  CHECK (amount > 0 AND paid_amount >= 0 AND waived_amount >= 0),
  CONSTRAINT ck_fines_balance CHECK (paid_amount + waived_amount <= amount),
  CONSTRAINT ck_fines_damage_ref CHECK (fine_type <> 'DAMAGE' OR damage_id IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE fine_payments (
  payment_id    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  fine_id       BIGINT UNSIGNED NOT NULL,
  amount        DECIMAL(10,2) NOT NULL,
  paid_on       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  method        ENUM('CASH','UPI','CARD','NET_BANKING','DEMAND_DRAFT') NOT NULL,
  reference_no  VARCHAR(60) NULL COMMENT 'UPI/bank transaction reference',
  receipt_no    VARCHAR(30) NULL,
  received_by   VARCHAR(10) NOT NULL,
  PRIMARY KEY (payment_id),
  UNIQUE KEY uq_payments_receipt (receipt_no),
  KEY ix_payments_fine (fine_id),
  KEY ix_payments_paid_on (paid_on),
  KEY ix_payments_received_by (received_by),
  CONSTRAINT fk_payments_fine FOREIGN KEY (fine_id)     REFERENCES fines (fine_id),
  CONSTRAINT fk_payments_by   FOREIGN KEY (received_by) REFERENCES librarians (user_id),
  CONSTRAINT ck_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB COMMENT='Append-only: payments are never edited or deleted (receipt_no is set once)';

-- =====================================================================
-- 5. ACCOUNTS
-- =====================================================================

-- 5a. Per-student account: running totals + double-entry style ledger.
CREATE TABLE user_accounts (
  account_id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id           VARCHAR(10) NOT NULL,
  total_fined          DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_paid           DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_waived         DECIMAL(12,2) NOT NULL DEFAULT 0,
  outstanding_balance  DECIMAL(12,2) GENERATED ALWAYS AS (total_fined - total_paid - total_waived) STORED,
  status               ENUM('ACTIVE','CLOSED') NOT NULL DEFAULT 'ACTIVE',
  opened_on            DATE NOT NULL,
  updated_at           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id),
  UNIQUE KEY uq_user_accounts_student (student_id),
  CONSTRAINT fk_user_accounts_student FOREIGN KEY (student_id) REFERENCES students (user_id),
  CONSTRAINT ck_user_accounts CHECK (total_fined >= 0 AND total_paid >= 0 AND total_waived >= 0
                                     AND total_paid + total_waived <= total_fined)
) ENGINE=InnoDB COMMENT='One per student, created automatically by trigger; maintained only by triggers';

CREATE TABLE account_ledger (
  entry_id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id     INT UNSIGNED NOT NULL,
  entry_date     DATETIME NOT NULL,
  entry_type     ENUM('FINE_CHARGE','PAYMENT','WAIVER','ADJUSTMENT') NOT NULL,
  debit_amount   DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Increases what the student owes',
  credit_amount  DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Reduces what the student owes (payment / waiver)',
  balance_after  DECIMAL(12,2) NOT NULL,
  fine_id        BIGINT UNSIGNED NULL,
  payment_id     BIGINT UNSIGNED NULL,
  description    VARCHAR(255) NULL,
  PRIMARY KEY (entry_id),
  KEY ix_account_ledger_acct_date (account_id, entry_date),
  KEY ix_account_ledger_date (entry_date, entry_type),
  KEY ix_account_ledger_fine (fine_id),
  KEY ix_account_ledger_payment (payment_id),
  CONSTRAINT fk_account_ledger_account FOREIGN KEY (account_id) REFERENCES user_accounts (account_id),
  CONSTRAINT fk_account_ledger_fine    FOREIGN KEY (fine_id)    REFERENCES fines (fine_id),
  CONSTRAINT fk_account_ledger_payment FOREIGN KEY (payment_id) REFERENCES fine_payments (payment_id),
  CONSTRAINT ck_account_ledger_amt CHECK (debit_amount >= 0 AND credit_amount >= 0
                                          AND (debit_amount = 0 OR credit_amount = 0)
                                          AND (debit_amount + credit_amount) > 0)
) ENGINE=InnoDB COMMENT='Append-only student ledger';

-- 5b. Consolidated library account: ONE row (account_id = 1) + its ledger.
CREATE TABLE library_account (
  account_id       TINYINT UNSIGNED NOT NULL,
  name             VARCHAR(80) NOT NULL,
  opening_balance  DECIMAL(14,2) NOT NULL DEFAULT 0,
  current_balance  DECIMAL(14,2) NOT NULL DEFAULT 0,
  updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id),
  CONSTRAINT ck_library_account_single CHECK (account_id = 1)
) ENGINE=InnoDB COMMENT='Single-row consolidated library account; balance maintained by trigger on library_ledger';

CREATE TABLE library_ledger (
  entry_id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  entry_date     DATETIME NOT NULL,
  entry_type     ENUM('FINE_COLLECTION','DAMAGE_RECOVERY','LOST_BOOK_RECOVERY','OTHER_INCOME',
                      'BOOK_PURCHASE','REPAIR_EXPENSE','OTHER_EXPENSE') NOT NULL,
  direction      ENUM('CREDIT','DEBIT') NOT NULL COMMENT 'CREDIT = money in, DEBIT = money out',
  amount         DECIMAL(12,2) NOT NULL,
  balance_after  DECIMAL(14,2) NOT NULL,
  payment_id     BIGINT UNSIGNED NULL,
  copy_id        INT UNSIGNED NULL,
  damage_id      INT UNSIGNED NULL,
  description    VARCHAR(255) NULL,
  PRIMARY KEY (entry_id),
  KEY ix_library_ledger_date (entry_date, entry_type),
  KEY ix_library_ledger_payment (payment_id),
  KEY ix_library_ledger_copy (copy_id),
  KEY ix_library_ledger_damage (damage_id),
  CONSTRAINT fk_library_ledger_payment FOREIGN KEY (payment_id) REFERENCES fine_payments (payment_id),
  CONSTRAINT fk_library_ledger_copy    FOREIGN KEY (copy_id)    REFERENCES book_copies (copy_id),
  CONSTRAINT fk_library_ledger_damage  FOREIGN KEY (damage_id)  REFERENCES damage_reports (damage_id),
  CONSTRAINT ck_library_ledger_amount CHECK (amount > 0),
  CONSTRAINT ck_library_ledger_dir CHECK (
       (entry_type IN ('FINE_COLLECTION','DAMAGE_RECOVERY','LOST_BOOK_RECOVERY','OTHER_INCOME') AND direction = 'CREDIT')
    OR (entry_type IN ('BOOK_PURCHASE','REPAIR_EXPENSE','OTHER_EXPENSE') AND direction = 'DEBIT'))
) ENGINE=InnoDB COMMENT='Append-only consolidated library cash ledger';

INSERT INTO library_account (account_id, name, opening_balance, current_balance)
VALUES (1, 'Consolidated Library Account', 0, 0);

-- 5c. Book ledger: every stock / circulation event of every copy.
--     Stock events change the holding (ACQUIRED +1, LOST -1, WITHDRAWN -1, RECOVERED +1);
--     ISSUED / RETURNED / DAMAGED / REPAIRED are movement events.
CREATE TABLE book_stock_ledger (
  ledger_id     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  event_date    DATE NOT NULL,
  event_type    ENUM('ACQUIRED','ISSUED','RETURNED','DAMAGED','REPAIRED','LOST','RECOVERED','WITHDRAWN') NOT NULL,
  copy_id       INT UNSIGNED NOT NULL,
  book_id       VARCHAR(10) NOT NULL COMMENT 'Denormalised from book_copies for fast analytics',
  loan_id       BIGINT UNSIGNED NULL,
  student_id    VARCHAR(10) NULL,
  value_amount  DECIMAL(10,2) NULL COMMENT 'Purchase price (ACQUIRED) or replacement value (LOST / WITHDRAWN)',
  notes         VARCHAR(255) NULL,
  recorded_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ledger_id),
  KEY ix_stock_ledger_date_type (event_date, event_type),
  KEY ix_stock_ledger_book_date (book_id, event_date),
  KEY ix_stock_ledger_copy (copy_id),
  KEY ix_stock_ledger_loan (loan_id),
  CONSTRAINT fk_stock_ledger_copy FOREIGN KEY (copy_id) REFERENCES book_copies (copy_id),
  CONSTRAINT fk_stock_ledger_book FOREIGN KEY (book_id) REFERENCES books (book_id)
) ENGINE=InnoDB COMMENT='Append-only book/copy movement ledger';
