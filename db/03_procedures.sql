-- =====================================================================
-- library  |  03_procedures.sql
-- Application-facing operations. Applications / librarians should call
-- these instead of writing to transaction tables directly.
-- Each procedure runs in one transaction and rolls back on any error.
-- =====================================================================
USE library;
DELIMITER $$

-- ---------------------------------------------------------------------
-- Registration
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_register_student$$
CREATE PROCEDURE sp_register_student(
  IN p_email VARCHAR(190), IN p_password_hash VARCHAR(255), IN p_full_name VARCHAR(120),
  IN p_phone VARCHAR(20),  IN p_roll_no VARCHAR(20),        IN p_department_code VARCHAR(10),
  IN p_program VARCHAR(50), IN p_admission_year SMALLINT UNSIGNED,
  IN p_current_year TINYINT UNSIGNED, IN p_policy_name VARCHAR(30))
BEGIN
  DECLARE v_dept   VARCHAR(10) DEFAULT NULL;
  DECLARE v_policy TINYINT UNSIGNED  DEFAULT NULL;
  DECLARE v_uid    VARCHAR(10);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  SELECT department_id INTO v_dept   FROM departments   WHERE code = p_department_code;
  SELECT policy_id     INTO v_policy FROM loan_policies WHERE name = p_policy_name;
  IF v_dept   IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown department code'; END IF;
  IF v_policy IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown loan policy'; END IF;

  START TRANSACTION;
  INSERT INTO users (user_type, email, password_hash, full_name, phone)
  VALUES ('STUDENT', p_email, p_password_hash, p_full_name, p_phone);
  SET v_uid = @last_user_id;   -- set by trg_users_bi
  INSERT INTO students (user_id, roll_no, department_id, program, admission_year, current_year, policy_id)
  VALUES (v_uid, p_roll_no, v_dept, p_program, p_admission_year, p_current_year, v_policy);
  COMMIT;

  SELECT v_uid AS user_id, p_roll_no AS roll_no;
END$$

DROP PROCEDURE IF EXISTS sp_register_librarian$$
CREATE PROCEDURE sp_register_librarian(
  IN p_email VARCHAR(190), IN p_password_hash VARCHAR(255), IN p_full_name VARCHAR(120),
  IN p_phone VARCHAR(20),  IN p_employee_code VARCHAR(20), IN p_designation VARCHAR(25),
  IN p_can_waive_fines TINYINT(1), IN p_joined_on DATE)
BEGIN
  DECLARE v_uid VARCHAR(10);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  INSERT INTO users (user_type, email, password_hash, full_name, phone)
  VALUES ('LIBRARIAN', p_email, p_password_hash, p_full_name, p_phone);
  SET v_uid = @last_user_id;   -- set by trg_users_bi
  INSERT INTO librarians (user_id, employee_code, designation, can_waive_fines, joined_on)
  VALUES (v_uid, p_employee_code, p_designation, p_can_waive_fines, p_joined_on);
  COMMIT;

  SELECT v_uid AS user_id, p_employee_code AS employee_code;
END$$

-- ---------------------------------------------------------------------
-- Issue a book. Validation (availability, limits, overdue books, dues
-- block) is done by trigger trg_book_loans_bi.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_issue_book$$
CREATE PROCEDURE sp_issue_book(
  IN p_accession_no VARCHAR(20), IN p_student_id VARCHAR(10), IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_copy INT UNSIGNED DEFAULT NULL;
  DECLARE v_days SMALLINT UNSIGNED DEFAULT NULL;
  DECLARE v_loan BIGINT UNSIGNED;

  SELECT copy_id INTO v_copy FROM book_copies WHERE accession_no = p_accession_no;
  IF v_copy IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown accession number';
  END IF;

  SELECT p.loan_days INTO v_days
    FROM students s JOIN loan_policies p ON p.policy_id = s.policy_id
   WHERE s.user_id = p_student_id;
  IF v_days IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown student';
  END IF;

  INSERT INTO book_loans (copy_id, student_id, issued_by, issued_on, due_date, status)
  VALUES (v_copy, p_student_id, p_librarian_id, CURDATE(), DATE_ADD(CURDATE(), INTERVAL v_days DAY), 'ISSUED');
  SET v_loan = LAST_INSERT_ID();

  SELECT bl.loan_id, b.title, bc.accession_no, bl.issued_on, bl.due_date
    FROM book_loans bl
    JOIN book_copies bc ON bc.copy_id = bl.copy_id
    JOIN books b        ON b.book_id  = bc.book_id
   WHERE bl.loan_id = v_loan;
END$$

-- ---------------------------------------------------------------------
-- Renew: only open, not-yet-overdue loans, within the policy limit.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_renew_loan$$
CREATE PROCEDURE sp_renew_loan(IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_status   VARCHAR(10) DEFAULT NULL;
  DECLARE v_due      DATE;
  DECLARE v_count    TINYINT UNSIGNED;
  DECLARE v_max      TINYINT UNSIGNED;
  DECLARE v_days     SMALLINT UNSIGNED;
  DECLARE v_new_due  DATE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT bl.status, bl.due_date, bl.renewal_count, p.max_renewals, p.renewal_days
    INTO v_status, v_due, v_count, v_max, v_days
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only open loans can be renewed'; END IF;
  IF v_due < CURDATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overdue loans cannot be renewed - return the book'; END IF;
  IF v_count >= v_max THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal limit reached'; END IF;

  SET v_new_due = DATE_ADD(v_due, INTERVAL v_days DAY);
  INSERT INTO loan_renewals (loan_id, renewed_on, previous_due_date, new_due_date, renewed_by)
  VALUES (p_loan_id, CURDATE(), v_due, v_new_due, p_librarian_id);
  UPDATE book_loans SET due_date = v_new_due, renewal_count = renewal_count + 1 WHERE loan_id = p_loan_id;
  COMMIT;

  SELECT p_loan_id AS loan_id, v_due AS previous_due_date, v_new_due AS new_due_date, v_count + 1 AS renewals_used;
END$$

-- ---------------------------------------------------------------------
-- Return a book. Raises an OVERDUE fine = days late x fine_per_day,
-- capped at the book's replacement value. p_return_date defaults to today
-- (allows recording a return that physically happened on an earlier day).
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_return_book$$
CREATE PROCEDURE sp_return_book(
  IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id VARCHAR(10), IN p_return_date DATE)
BEGIN
  DECLARE v_status  VARCHAR(10) DEFAULT NULL;
  DECLARE v_due     DATE;
  DECLARE v_issued  DATE;
  DECLARE v_student VARCHAR(10);
  DECLARE v_rate    DECIMAL(6,2);
  DECLARE v_price   DECIMAL(10,2);
  DECLARE v_ret     DATE;
  DECLARE v_late    INT DEFAULT 0;
  DECLARE v_fine    DECIMAL(10,2) DEFAULT 0;
  DECLARE v_fine_id BIGINT UNSIGNED DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  SET v_ret = COALESCE(p_return_date, CURDATE());

  START TRANSACTION;
  SELECT bl.status, bl.due_date, bl.issued_on, bl.student_id, p.fine_per_day, b.list_price
    INTO v_status, v_due, v_issued, v_student, v_rate, v_price
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
    JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
    JOIN books b         ON b.book_id   = bc.book_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan is already closed'; END IF;
  IF v_ret < v_issued THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date is before the issue date'; END IF;
  IF v_ret > CURDATE() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be in the future'; END IF;

  UPDATE book_loans
     SET status = 'RETURNED', returned_on = v_ret, received_by = p_librarian_id
   WHERE loan_id = p_loan_id;

  SET v_late = GREATEST(DATEDIFF(v_ret, v_due), 0);
  IF v_late > 0 THEN
    SET v_fine = LEAST(v_late * v_rate, v_price);
    IF v_fine > 0 THEN
      INSERT INTO fines (student_id, loan_id, fine_type, amount, overdue_days, assessed_on, assessed_by)
      VALUES (v_student, p_loan_id, 'OVERDUE', v_fine, v_late, v_ret, p_librarian_id);
      SET v_fine_id = LAST_INSERT_ID();
    END IF;
  END IF;
  COMMIT;

  SELECT p_loan_id AS loan_id, v_ret AS returned_on, v_late AS days_late,
         v_fine AS fine_amount, v_fine_id AS fine_id;
END$$

-- ---------------------------------------------------------------------
-- Lost book: closes the loan as LOST, marks the copy LOST (stock -1) and
-- raises a LOST_BOOK fine = replacement value + policy processing fee.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_mark_lost$$
CREATE PROCEDURE sp_mark_lost(IN p_loan_id BIGINT UNSIGNED, IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_status  VARCHAR(10) DEFAULT NULL;
  DECLARE v_student VARCHAR(10);
  DECLARE v_price   DECIMAL(10,2);
  DECLARE v_fee     DECIMAL(8,2);
  DECLARE v_amount  DECIMAL(10,2);
  DECLARE v_fine_id BIGINT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT bl.status, bl.student_id, b.list_price, p.lost_book_fee
    INTO v_status, v_student, v_price, v_fee
    FROM book_loans bl
    JOIN students s      ON s.user_id   = bl.student_id
    JOIN loan_policies p ON p.policy_id = s.policy_id
    JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
    JOIN books b         ON b.book_id   = bc.book_id
   WHERE bl.loan_id = p_loan_id
     FOR UPDATE;

  IF v_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found'; END IF;
  IF v_status <> 'ISSUED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only open loans can be marked lost'; END IF;

  SET v_amount = v_price + v_fee;
  UPDATE book_loans SET status = 'LOST', lost_on = CURDATE(), received_by = p_librarian_id WHERE loan_id = p_loan_id;
  INSERT INTO fines (student_id, loan_id, fine_type, amount, assessed_on, assessed_by, notes)
  VALUES (v_student, p_loan_id, 'LOST_BOOK', v_amount, CURDATE(), p_librarian_id,
          CONCAT('Replacement value ', v_price, ' + processing fee ', v_fee));
  SET v_fine_id = LAST_INSERT_ID();
  COMMIT;

  SELECT p_loan_id AS loan_id, v_fine_id AS fine_id, v_amount AS fine_amount;
END$$

-- ---------------------------------------------------------------------
-- Damage found on a copy that is back on the shelf (AVAILABLE).
--   p_loan_id        : the RETURNED loan responsible (NULL = found on shelf)
--   p_severity       : MINOR | MODERATE | SEVERE | UNUSABLE
--   p_student_charge : amount billed to the borrower (0 = none)
-- UNUSABLE copies are written off (status WITHDRAWN); others go to DAMAGED.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_report_damage$$
CREATE PROCEDURE sp_report_damage(
  IN p_copy_id INT UNSIGNED, IN p_loan_id BIGINT UNSIGNED, IN p_severity VARCHAR(10),
  IN p_description VARCHAR(500), IN p_repair_cost DECIMAL(10,2), IN p_student_charge DECIMAL(10,2),
  IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_copy_status VARCHAR(10) DEFAULT NULL;
  DECLARE v_loan_copy   INT UNSIGNED DEFAULT NULL;
  DECLARE v_loan_status VARCHAR(10) DEFAULT NULL;
  DECLARE v_student     VARCHAR(10) DEFAULT NULL;
  DECLARE v_damage_id   INT UNSIGNED;
  DECLARE v_fine_id     BIGINT UNSIGNED DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_severity NOT IN ('MINOR','MODERATE','SEVERE','UNUSABLE') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Severity must be MINOR, MODERATE, SEVERE or UNUSABLE';
  END IF;

  START TRANSACTION;
  SELECT status INTO v_copy_status FROM book_copies WHERE copy_id = p_copy_id FOR UPDATE;
  IF v_copy_status IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy not found'; END IF;
  IF v_copy_status <> 'AVAILABLE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage can only be reported on a copy that is back on the shelf (AVAILABLE)';
  END IF;

  IF p_loan_id IS NOT NULL THEN
    SELECT copy_id, status, student_id INTO v_loan_copy, v_loan_status, v_student
      FROM book_loans WHERE loan_id = p_loan_id;
    IF v_loan_copy IS NULL OR v_loan_copy <> p_copy_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan does not belong to this copy';
    END IF;
    IF v_loan_status <> 'RETURNED' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage can only be linked to a RETURNED loan';
    END IF;
  ELSEIF p_student_charge > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A student charge needs a loan to bill against';
  END IF;

  INSERT INTO damage_reports (copy_id, loan_id, reported_by, reported_on, severity, description,
                              repair_cost, student_charge, resolution, resolved_on)
  VALUES (p_copy_id, p_loan_id, p_librarian_id, CURDATE(), p_severity, p_description,
          p_repair_cost, p_student_charge,
          IF(p_severity = 'UNUSABLE', 'WRITTEN_OFF', 'OPEN'),
          IF(p_severity = 'UNUSABLE', CURDATE(), NULL));
  SET v_damage_id = LAST_INSERT_ID();

  IF p_student_charge > 0 THEN
    INSERT INTO fines (student_id, loan_id, damage_id, fine_type, amount, assessed_on, assessed_by, notes)
    VALUES (v_student, p_loan_id, v_damage_id, 'DAMAGE', p_student_charge, CURDATE(), p_librarian_id,
            CONCAT(p_severity, ' damage: ', LEFT(p_description, 180)));
    SET v_fine_id = LAST_INSERT_ID();
  END IF;

  UPDATE book_copies SET status = IF(p_severity = 'UNUSABLE', 'WITHDRAWN', 'DAMAGED') WHERE copy_id = p_copy_id;
  COMMIT;

  SELECT v_damage_id AS damage_id, v_fine_id AS fine_id,
         IF(p_severity = 'UNUSABLE', 'WITHDRAWN', 'DAMAGED') AS new_copy_status;
END$$

-- Repair finished: copy returns to the shelf, repair cost is booked as library expense.
DROP PROCEDURE IF EXISTS sp_repair_copy$$
CREATE PROCEDURE sp_repair_copy(
  IN p_damage_id INT UNSIGNED, IN p_actual_cost DECIMAL(10,2), IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_copy INT UNSIGNED DEFAULT NULL;
  DECLARE v_res  VARCHAR(12);
  DECLARE v_acc  VARCHAR(20);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT d.copy_id, d.resolution, c.accession_no INTO v_copy, v_res, v_acc
    FROM damage_reports d JOIN book_copies c ON c.copy_id = d.copy_id
   WHERE d.damage_id = p_damage_id FOR UPDATE;

  IF v_copy IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage report not found'; END IF;
  IF v_res <> 'OPEN' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Damage report is already resolved'; END IF;

  UPDATE damage_reports SET resolution = 'REPAIRED', resolved_on = CURDATE(), repair_cost = p_actual_cost
   WHERE damage_id = p_damage_id;
  UPDATE book_copies SET status = 'AVAILABLE' WHERE copy_id = v_copy AND status = 'DAMAGED';

  IF p_actual_cost > 0 THEN
    INSERT INTO library_ledger (entry_date, entry_type, direction, amount, copy_id, damage_id, description)
    VALUES (NOW(), 'REPAIR_EXPENSE', 'DEBIT', p_actual_cost, v_copy, p_damage_id,
            CONCAT('Repair of copy ', v_acc));
  END IF;
  COMMIT;

  SELECT p_damage_id AS damage_id, v_copy AS copy_id, 'AVAILABLE' AS new_copy_status, p_actual_cost AS repair_cost;
END$$

-- ---------------------------------------------------------------------
-- Payments and waivers
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_record_payment$$
CREATE PROCEDURE sp_record_payment(
  IN p_fine_id BIGINT UNSIGNED, IN p_amount DECIMAL(10,2), IN p_method VARCHAR(15),
  IN p_reference_no VARCHAR(60), IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_pay BIGINT UNSIGNED;
  DECLARE v_receipt VARCHAR(30);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  INSERT INTO fine_payments (fine_id, amount, paid_on, method, reference_no, received_by)
  VALUES (p_fine_id, p_amount, NOW(), p_method, p_reference_no, p_librarian_id);
  SET v_pay = LAST_INSERT_ID();
  SET v_receipt = CONCAT('RCT-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(v_pay, 6, '0'));
  UPDATE fine_payments SET receipt_no = v_receipt WHERE payment_id = v_pay;
  COMMIT;

  SELECT v_pay AS payment_id, v_receipt AS receipt_no, f.status AS fine_status, f.outstanding_amount
    FROM fines f WHERE f.fine_id = p_fine_id;
END$$

-- Waive (all or part of) what is still outstanding. Needs librarians.can_waive_fines = 1.
DROP PROCEDURE IF EXISTS sp_waive_fine$$
CREATE PROCEDURE sp_waive_fine(
  IN p_fine_id BIGINT UNSIGNED, IN p_amount DECIMAL(10,2), IN p_reason VARCHAR(255), IN p_librarian_id VARCHAR(10))
BEGIN
  DECLARE v_can  TINYINT(1) DEFAULT NULL;
  DECLARE v_out  DECIMAL(10,2) DEFAULT NULL;
  DECLARE v_amt  DECIMAL(10,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason)) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A reason is required to waive a fine';
  END IF;

  START TRANSACTION;
  SELECT can_waive_fines INTO v_can FROM librarians WHERE user_id = p_librarian_id;
  IF v_can IS NULL OR v_can = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This librarian is not authorised to waive fines';
  END IF;

  SELECT outstanding_amount INTO v_out FROM fines WHERE fine_id = p_fine_id FOR UPDATE;
  IF v_out IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found'; END IF;
  IF v_out = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nothing outstanding on this fine'; END IF;

  SET v_amt = COALESCE(p_amount, v_out);            -- NULL = waive everything outstanding
  IF v_amt <= 0 OR v_amt > v_out THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Waiver amount must be between 0 and the outstanding amount';
  END IF;

  UPDATE fines
     SET waived_amount = waived_amount + v_amt, waive_reason = p_reason,
         waived_by = p_librarian_id, waived_on = CURDATE()
   WHERE fine_id = p_fine_id;
  COMMIT;

  SELECT fine_id, status, waived_amount, outstanding_amount FROM fines WHERE fine_id = p_fine_id;
END$$

-- ---------------------------------------------------------------------
-- Student account statement (2 result sets: summary, ledger lines)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_student_account_statement$$
CREATE PROCEDURE sp_student_account_statement(
  IN p_student_id VARCHAR(10), IN p_from DATE, IN p_to DATE)
BEGIN
  SELECT s.user_id AS student_id, s.roll_no, u.full_name, d.code AS department,
         a.total_fined, a.total_paid, a.total_waived, a.outstanding_balance
    FROM students s
    JOIN users u ON u.user_id = s.user_id
    JOIN departments d ON d.department_id = s.department_id
    JOIN user_accounts a ON a.student_id = s.user_id
   WHERE s.user_id = p_student_id;

  SELECT l.entry_date, l.entry_type, l.debit_amount, l.credit_amount, l.balance_after, l.description
    FROM account_ledger l
    JOIN user_accounts a ON a.account_id = l.account_id
   WHERE a.student_id = p_student_id
     AND l.entry_date >= COALESCE(p_from, '1000-01-01')
     AND l.entry_date <  DATE_ADD(COALESCE(p_to, '9999-12-30'), INTERVAL 1 DAY)
   ORDER BY l.entry_date, l.entry_id;
END$$

-- ---------------------------------------------------------------------
-- Book performance for ANY window (same rules as view v_book_performance_12m)
--   p_tier : 'TOP' | 'AVERAGE' | 'UNDER' | 'LOW' | NULL (all tiers)
-- Eligible books: active, with a non-withdrawn copy acquired >= 60 days before p_to.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_book_performance$$
CREATE PROCEDURE sp_book_performance(IN p_from DATE, IN p_to DATE, IN p_tier VARCHAR(10))
BEGIN
  WITH copies AS (
    SELECT book_id, COUNT(*) AS active_copies, MIN(acquired_on) AS first_acquired_on
      FROM book_copies WHERE status <> 'WITHDRAWN' GROUP BY book_id
  ), loans AS (
    SELECT bc.book_id, COUNT(*) AS total_issues, COUNT(DISTINCT bl.student_id) AS distinct_borrowers,
           ROUND(AVG(DATEDIFF(COALESCE(bl.returned_on, bl.lost_on, p_to), bl.issued_on)), 1) AS avg_days_held,
           MAX(bl.issued_on) AS last_issued_in_window
      FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id
     WHERE bl.issued_on BETWEEN p_from AND p_to
     GROUP BY bc.book_id
  ), last_ever AS (
    SELECT bc.book_id, MAX(bl.issued_on) AS last_issued_ever
      FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id GROUP BY bc.book_id
  ), metrics AS (
    SELECT b.book_id, b.isbn, b.title, c.active_copies,
           COALESCE(l.total_issues, 0) AS total_issues,
           COALESCE(l.distinct_borrowers, 0) AS distinct_borrowers,
           l.avg_days_held, le.last_issued_ever,
           ROUND(COALESCE(l.total_issues, 0) / c.active_copies, 2) AS issues_per_copy
      FROM books b
      JOIN copies c ON c.book_id = b.book_id
      LEFT JOIN loans l      ON l.book_id  = b.book_id
      LEFT JOIN last_ever le ON le.book_id = b.book_id
     WHERE b.is_active = 1 AND c.first_acquired_on <= DATE_SUB(p_to, INTERVAL 60 DAY)
  ), ranked AS (
    SELECT m.*, CUME_DIST() OVER (PARTITION BY (total_issues > 0) ORDER BY issues_per_copy) AS cd
      FROM metrics m
  ), tiered AS (
    SELECT r.*, CASE WHEN total_issues = 0 THEN 'LOW'
                     WHEN cd > 0.80 THEN 'TOP'
                     WHEN cd <= 0.25 THEN 'UNDER'
                     ELSE 'AVERAGE' END AS performance_tier
      FROM ranked r
  )
  SELECT book_id, isbn, title, active_copies, total_issues, distinct_borrowers, avg_days_held,
         issues_per_copy, last_issued_ever, performance_tier
    FROM tiered
   WHERE p_tier IS NULL OR performance_tier = p_tier
   ORDER BY issues_per_copy DESC, total_issues DESC, title;
END$$

DELIMITER ;
