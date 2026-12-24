-- =====================================================================
-- library  |  02_triggers.sql
-- Business-rule enforcement + automatic ledger postings.
-- Triggers use BUSINESS dates from the row (issued_on, returned_on,
-- assessed_on, paid_on) so back-dated / imported history posts to the
-- right month in the monthly reports.
-- Load with the mysql client (it understands DELIMITER).
-- =====================================================================
USE library;
DELIMITER $$

-- ---------------------------------------------------------------------
-- STUDENTS: every student automatically gets a fine account
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_students_ai$$
CREATE TRIGGER trg_students_ai AFTER INSERT ON students FOR EACH ROW
BEGIN
  INSERT INTO user_accounts (student_id, opened_on) VALUES (NEW.user_id, CURDATE());
END$$

-- ---------------------------------------------------------------------
-- BOOK COPIES
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_book_copies_bi$$
CREATE TRIGGER trg_book_copies_bi BEFORE INSERT ON book_copies FOR EACH ROW
BEGIN
  IF NEW.status <> 'AVAILABLE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New copies must be inserted with status AVAILABLE';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_copies_ai$$
CREATE TRIGGER trg_book_copies_ai AFTER INSERT ON book_copies FOR EACH ROW
BEGIN
  INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
  VALUES (NEW.acquired_on, 'ACQUIRED', NEW.copy_id, NEW.book_id, NEW.purchase_price,
          CONCAT('Accession ', NEW.accession_no));

  IF NEW.purchase_price IS NOT NULL AND NEW.purchase_price > 0 THEN
    INSERT INTO library_ledger (entry_date, entry_type, direction, amount, copy_id, description)
    VALUES (CAST(NEW.acquired_on AS DATETIME), 'BOOK_PURCHASE', 'DEBIT', NEW.purchase_price,
            NEW.copy_id, CONCAT('Purchase of copy ', NEW.accession_no));
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_copies_bu$$
CREATE TRIGGER trg_book_copies_bu BEFORE UPDATE ON book_copies FOR EACH ROW
BEGIN
  IF NEW.book_id <> OLD.book_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A copy cannot be moved to a different book';
  END IF;
  IF OLD.status <> NEW.status THEN
    IF OLD.status = 'WITHDRAWN' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Withdrawn copies are final and cannot change status';
    ELSEIF OLD.status = 'LOST' AND NEW.status <> 'AVAILABLE' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A lost copy can only be marked recovered (AVAILABLE)';
    END IF;
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_copies_au$$
CREATE TRIGGER trg_book_copies_au AFTER UPDATE ON book_copies FOR EACH ROW
BEGIN
  DECLARE v_value DECIMAL(10,2);
  IF OLD.status <> NEW.status THEN
    SELECT list_price INTO v_value FROM books WHERE book_id = NEW.book_id;

    IF NEW.status = 'LOST' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'LOST', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'WITHDRAWN' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'WITHDRAWN', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'DAMAGED' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, notes)
      VALUES (CURDATE(), 'DAMAGED', NEW.copy_id, NEW.book_id, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'AVAILABLE' AND OLD.status = 'LOST' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, value_amount, notes)
      VALUES (CURDATE(), 'RECOVERED', NEW.copy_id, NEW.book_id, v_value, CONCAT('Accession ', NEW.accession_no));
    ELSEIF NEW.status = 'AVAILABLE' AND OLD.status = 'DAMAGED' THEN
      INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, notes)
      VALUES (CURDATE(), 'REPAIRED', NEW.copy_id, NEW.book_id, CONCAT('Accession ', NEW.accession_no));
    END IF;
  END IF;
END$$

-- ---------------------------------------------------------------------
-- BOOK LOANS
-- ---------------------------------------------------------------------
-- Validates every NEW issue (status = 'ISSUED'). Closed rows inserted with
-- status RETURNED / LOST are treated as historical imports and not re-validated.
DROP TRIGGER IF EXISTS trg_book_loans_bi$$
CREATE TRIGGER trg_book_loans_bi BEFORE INSERT ON book_loans FOR EACH ROW
BEGIN
  DECLARE v_copy_status VARCHAR(10);
  DECLARE v_user_status VARCHAR(10);
  DECLARE v_enrollment  VARCHAR(10);
  DECLARE v_max_books   TINYINT UNSIGNED;
  DECLARE v_block_limit DECIMAL(10,2);
  DECLARE v_open_loans  INT DEFAULT 0;
  DECLARE v_overdue     INT DEFAULT 0;
  DECLARE v_dues        DECIMAL(12,2) DEFAULT 0;

  IF NEW.status = 'ISSUED' THEN
    SELECT status INTO v_copy_status FROM book_copies WHERE copy_id = NEW.copy_id;
    IF v_copy_status IS NULL OR v_copy_status <> 'AVAILABLE' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy is not available for issue';
    END IF;

    SELECT u.status, s.enrollment_status, p.max_books, p.fine_block_limit
      INTO v_user_status, v_enrollment, v_max_books, v_block_limit
      FROM students s
      JOIN users u         ON u.user_id   = s.user_id
      JOIN loan_policies p ON p.policy_id = s.policy_id
     WHERE s.user_id = NEW.student_id;

    IF v_user_status IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown student';
    END IF;
    IF v_user_status <> 'ACTIVE' OR v_enrollment <> 'ENROLLED' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student account is not active / not enrolled';
    END IF;

    SELECT COUNT(*) INTO v_open_loans FROM book_loans
     WHERE student_id = NEW.student_id AND status = 'ISSUED';
    IF v_open_loans >= v_max_books THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Borrowing limit reached for this student';
    END IF;

    SELECT COUNT(*) INTO v_overdue FROM book_loans
     WHERE student_id = NEW.student_id AND status = 'ISSUED' AND due_date < CURDATE();
    IF v_overdue > 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student has overdue books - return them before borrowing';
    END IF;

    SELECT outstanding_balance INTO v_dues FROM user_accounts WHERE student_id = NEW.student_id;
    IF v_dues > v_block_limit THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Outstanding dues exceed the borrowing block limit';
    END IF;
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_loans_ai$$
CREATE TRIGGER trg_book_loans_ai AFTER INSERT ON book_loans FOR EACH ROW
BEGIN
  DECLARE v_book INT UNSIGNED;
  SELECT book_id INTO v_book FROM book_copies WHERE copy_id = NEW.copy_id;

  INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
  VALUES (NEW.issued_on, 'ISSUED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);

  IF NEW.status = 'ISSUED' THEN
    UPDATE book_copies SET status = 'ISSUED' WHERE copy_id = NEW.copy_id;
  ELSEIF NEW.status = 'RETURNED' THEN          -- historical import
    INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
    VALUES (NEW.returned_on, 'RETURNED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_loans_bu$$
CREATE TRIGGER trg_book_loans_bu BEFORE UPDATE ON book_loans FOR EACH ROW
BEGIN
  IF NEW.copy_id <> OLD.copy_id OR NEW.student_id <> OLD.student_id OR NEW.issued_on <> OLD.issued_on THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy, student and issue date of a loan cannot be changed';
  END IF;
  IF OLD.status <> 'ISSUED' THEN
    IF NEW.status <> OLD.status
       OR NOT (NEW.returned_on <=> OLD.returned_on)
       OR NOT (NEW.lost_on <=> OLD.lost_on) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Closed loans are immutable';
    END IF;
  ELSEIF NEW.status = 'RETURNED' AND NEW.returned_on < OLD.issued_on THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be before issue date';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_book_loans_au$$
CREATE TRIGGER trg_book_loans_au AFTER UPDATE ON book_loans FOR EACH ROW
BEGIN
  DECLARE v_book INT UNSIGNED;
  IF OLD.status = 'ISSUED' AND NEW.status = 'RETURNED' THEN
    SELECT book_id INTO v_book FROM book_copies WHERE copy_id = NEW.copy_id;
    UPDATE book_copies SET status = 'AVAILABLE' WHERE copy_id = NEW.copy_id AND status = 'ISSUED';
    INSERT INTO book_stock_ledger (event_date, event_type, copy_id, book_id, loan_id, student_id)
    VALUES (NEW.returned_on, 'RETURNED', NEW.copy_id, v_book, NEW.loan_id, NEW.student_id);
  ELSEIF OLD.status = 'ISSUED' AND NEW.status = 'LOST' THEN
    UPDATE book_copies SET status = 'LOST' WHERE copy_id = NEW.copy_id;   -- copy trigger writes the LOST ledger row
  END IF;
END$$

-- ---------------------------------------------------------------------
-- FINES
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_fines_bi$$
CREATE TRIGGER trg_fines_bi BEFORE INSERT ON fines FOR EACH ROW
BEGIN
  DECLARE v_loan_student INT UNSIGNED;
  IF NEW.paid_amount <> 0 OR NEW.waived_amount <> 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New fines must start with nothing paid or waived';
  END IF;
  IF NEW.loan_id IS NOT NULL THEN
    SELECT student_id INTO v_loan_student FROM book_loans WHERE loan_id = NEW.loan_id;
    IF v_loan_student IS NULL OR v_loan_student <> NEW.student_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine student does not match the loan borrower';
    END IF;
  END IF;
  SET NEW.status = 'PENDING';
END$$

DROP TRIGGER IF EXISTS trg_fines_ai$$
CREATE TRIGGER trg_fines_ai AFTER INSERT ON fines FOR EACH ROW
BEGIN
  DECLARE v_acc INT UNSIGNED;
  DECLARE v_bal DECIMAL(12,2);

  UPDATE user_accounts SET total_fined = total_fined + NEW.amount WHERE student_id = NEW.student_id;
  SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = NEW.student_id;

  INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                              balance_after, fine_id, description)
  VALUES (v_acc, CAST(NEW.assessed_on AS DATETIME), 'FINE_CHARGE', NEW.amount, 0,
          v_bal, NEW.fine_id, CONCAT(NEW.fine_type, ' fine #', NEW.fine_id));
END$$

-- Status is always derived from the amounts; amount itself is immutable.
DROP TRIGGER IF EXISTS trg_fines_bu$$
CREATE TRIGGER trg_fines_bu BEFORE UPDATE ON fines FOR EACH ROW
BEGIN
  IF NEW.amount <> OLD.amount OR NEW.student_id <> OLD.student_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine amount / student cannot be changed - waive and re-raise instead';
  END IF;
  IF NEW.paid_amount < OLD.paid_amount OR NEW.waived_amount < OLD.waived_amount THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paid / waived amounts can only increase';
  END IF;
  SET NEW.status = CASE
    WHEN NEW.amount - NEW.paid_amount - NEW.waived_amount <= 0
         THEN IF(NEW.paid_amount > 0, 'PAID', 'WAIVED')
    WHEN NEW.paid_amount > 0 THEN 'PARTIALLY_PAID'
    ELSE 'PENDING'
  END;
END$$

DROP TRIGGER IF EXISTS trg_fines_au$$
CREATE TRIGGER trg_fines_au AFTER UPDATE ON fines FOR EACH ROW
BEGIN
  DECLARE v_delta DECIMAL(10,2);
  DECLARE v_acc INT UNSIGNED;
  DECLARE v_bal DECIMAL(12,2);

  IF NEW.waived_amount > OLD.waived_amount THEN
    SET v_delta = NEW.waived_amount - OLD.waived_amount;
    UPDATE user_accounts SET total_waived = total_waived + v_delta WHERE student_id = NEW.student_id;
    SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = NEW.student_id;

    INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                                balance_after, fine_id, description)
    VALUES (v_acc, CAST(COALESCE(NEW.waived_on, CURDATE()) AS DATETIME), 'WAIVER', 0, v_delta,
            v_bal, NEW.fine_id, CONCAT('Waiver on fine #', NEW.fine_id, ': ', COALESCE(NEW.waive_reason, '')));
  END IF;
END$$

-- ---------------------------------------------------------------------
-- FINE PAYMENTS (append-only)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_fine_payments_bi$$
CREATE TRIGGER trg_fine_payments_bi BEFORE INSERT ON fine_payments FOR EACH ROW
BEGIN
  DECLARE v_outstanding DECIMAL(10,2);
  SELECT outstanding_amount INTO v_outstanding FROM fines WHERE fine_id = NEW.fine_id;
  IF v_outstanding IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found';
  END IF;
  IF NEW.amount > v_outstanding THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds the outstanding amount of the fine';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_fine_payments_ai$$
CREATE TRIGGER trg_fine_payments_ai AFTER INSERT ON fine_payments FOR EACH ROW
BEGIN
  DECLARE v_student INT UNSIGNED;
  DECLARE v_type    VARCHAR(10);
  DECLARE v_acc     INT UNSIGNED;
  DECLARE v_bal     DECIMAL(12,2);

  SELECT student_id, fine_type INTO v_student, v_type FROM fines WHERE fine_id = NEW.fine_id;

  UPDATE fines SET paid_amount = paid_amount + NEW.amount WHERE fine_id = NEW.fine_id;  -- status recomputed by trg_fines_bu
  UPDATE user_accounts SET total_paid = total_paid + NEW.amount WHERE student_id = v_student;
  SELECT account_id, outstanding_balance INTO v_acc, v_bal FROM user_accounts WHERE student_id = v_student;

  INSERT INTO account_ledger (account_id, entry_date, entry_type, debit_amount, credit_amount,
                              balance_after, fine_id, payment_id, description)
  VALUES (v_acc, NEW.paid_on, 'PAYMENT', 0, NEW.amount, v_bal, NEW.fine_id, NEW.payment_id,
          CONCAT('Payment (', NEW.method, ') on fine #', NEW.fine_id));

  INSERT INTO library_ledger (entry_date, entry_type, direction, amount, payment_id, description)
  VALUES (NEW.paid_on,
          CASE v_type WHEN 'OVERDUE'   THEN 'FINE_COLLECTION'
                      WHEN 'DAMAGE'    THEN 'DAMAGE_RECOVERY'
                      WHEN 'LOST_BOOK' THEN 'LOST_BOOK_RECOVERY'
                      ELSE 'OTHER_INCOME' END,
          'CREDIT', NEW.amount, NEW.payment_id,
          CONCAT(v_type, ' fine #', NEW.fine_id, ' paid by ', NEW.method));
END$$

DROP TRIGGER IF EXISTS trg_fine_payments_bu$$
CREATE TRIGGER trg_fine_payments_bu BEFORE UPDATE ON fine_payments FOR EACH ROW
BEGIN
  -- the only permitted change: stamping the receipt number once
  IF NOT (OLD.receipt_no IS NULL AND NEW.receipt_no IS NOT NULL
          AND NEW.fine_id = OLD.fine_id AND NEW.amount = OLD.amount
          AND NEW.paid_on = OLD.paid_on AND NEW.method = OLD.method) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payments are append-only';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_fine_payments_bd$$
CREATE TRIGGER trg_fine_payments_bd BEFORE DELETE ON fine_payments FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payments are append-only';
END$$

-- ---------------------------------------------------------------------
-- LIBRARY LEDGER: keeps the single-row consolidated account in step
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_library_ledger_bi$$
CREATE TRIGGER trg_library_ledger_bi BEFORE INSERT ON library_ledger FOR EACH ROW
BEGIN
  DECLARE v_bal DECIMAL(14,2);
  UPDATE library_account
     SET current_balance = current_balance + IF(NEW.direction = 'CREDIT', NEW.amount, -NEW.amount)
   WHERE account_id = 1;
  SELECT current_balance INTO v_bal FROM library_account WHERE account_id = 1;
  SET NEW.balance_after = v_bal;
END$$

-- ---------------------------------------------------------------------
-- LEDGERS ARE APPEND-ONLY (corrections = new offsetting entries)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_account_ledger_bu$$
CREATE TRIGGER trg_account_ledger_bu BEFORE UPDATE ON account_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'account_ledger is append-only'; END$$
DROP TRIGGER IF EXISTS trg_account_ledger_bd$$
CREATE TRIGGER trg_account_ledger_bd BEFORE DELETE ON account_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'account_ledger is append-only'; END$$

DROP TRIGGER IF EXISTS trg_library_ledger_bu$$
CREATE TRIGGER trg_library_ledger_bu BEFORE UPDATE ON library_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'library_ledger is append-only'; END$$
DROP TRIGGER IF EXISTS trg_library_ledger_bd$$
CREATE TRIGGER trg_library_ledger_bd BEFORE DELETE ON library_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'library_ledger is append-only'; END$$

DROP TRIGGER IF EXISTS trg_book_stock_ledger_bu$$
CREATE TRIGGER trg_book_stock_ledger_bu BEFORE UPDATE ON book_stock_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'book_stock_ledger is append-only'; END$$
DROP TRIGGER IF EXISTS trg_book_stock_ledger_bd$$
CREATE TRIGGER trg_book_stock_ledger_bd BEFORE DELETE ON book_stock_ledger FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'book_stock_ledger is append-only'; END$$

DELIMITER ;
