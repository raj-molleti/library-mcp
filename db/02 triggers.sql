-- =====================================================================
-- library  |  04_views_analytics.sql
-- Operational views + the analytics layer.
--
-- PERFORMANCE TIERS (v_book_performance_12m, last 12 months to today)
--   Eligible : active book with a non-withdrawn copy acquired >= 60 days ago
--   Metric   : issues_per_copy = issues in window / non-withdrawn copies
--   LOW      : zero issues in the window ("dead stock")
--   TOP      : among books with >= 1 issue, issues_per_copy in the top 20 %  (CUME_DIST > 0.80)
--   UNDER    : among books with >= 1 issue, issues_per_copy in the bottom 25 % (CUME_DIST <= 0.25)
--   AVERAGE  : everything in between
-- For a custom window use:  CALL sp_book_performance(from, to, tier);
-- =====================================================================
USE library;

-- ---------------------------------------------------------------------
-- Operational views
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_book_availability AS
SELECT b.book_id, b.isbn, b.title, b.edition,
       cat.name AS category, pub.name AS publisher,
       (SELECT GROUP_CONCAT(a.full_name ORDER BY ba.author_order SEPARATOR ', ')
          FROM book_authors ba JOIN authors a ON a.author_id = ba.author_id
         WHERE ba.book_id = b.book_id) AS authors,
       COUNT(bc.copy_id)                                   AS total_copies,
       COALESCE(SUM(bc.status = 'AVAILABLE'), 0)           AS available_copies,
       COALESCE(SUM(bc.status = 'ISSUED'), 0)              AS issued_copies,
       COALESCE(SUM(bc.status IN ('DAMAGED','LOST')), 0)   AS unavailable_copies
  FROM books b
  JOIN categories cat ON cat.category_id = b.category_id
  LEFT JOIN publishers pub ON pub.publisher_id = b.publisher_id
  LEFT JOIN book_copies bc ON bc.book_id = b.book_id AND bc.status <> 'WITHDRAWN'
 WHERE b.is_active = 1
 GROUP BY b.book_id, b.isbn, b.title, b.edition, cat.name, pub.name;

CREATE OR REPLACE VIEW v_overdue_loans AS
SELECT bl.loan_id, s.user_id AS student_id, s.roll_no, u.full_name AS student_name, u.email,
       b.title, bc.accession_no, bl.issued_on, bl.due_date,
       DATEDIFF(CURDATE(), bl.due_date) AS days_overdue,
       LEAST(DATEDIFF(CURDATE(), bl.due_date) * p.fine_per_day, b.list_price) AS fine_if_returned_today
  FROM book_loans bl
  JOIN students s      ON s.user_id   = bl.student_id
  JOIN users u         ON u.user_id   = s.user_id
  JOIN loan_policies p ON p.policy_id = s.policy_id
  JOIN book_copies bc  ON bc.copy_id  = bl.copy_id
  JOIN books b         ON b.book_id   = bc.book_id
 WHERE bl.status = 'ISSUED' AND bl.due_date < CURDATE()
 ORDER BY days_overdue DESC;

CREATE OR REPLACE VIEW v_student_dues AS
SELECT s.user_id AS student_id, s.roll_no, u.full_name, d.code AS department, p.name AS policy,
       a.total_fined, a.total_paid, a.total_waived, a.outstanding_balance,
       (SELECT COUNT(*) FROM book_loans bl WHERE bl.student_id = s.user_id AND bl.status = 'ISSUED') AS open_loans,
       a.outstanding_balance > p.fine_block_limit AS borrowing_blocked_by_dues
  FROM students s
  JOIN users u         ON u.user_id       = s.user_id
  JOIN departments d   ON d.department_id = s.department_id
  JOIN loan_policies p ON p.policy_id     = s.policy_id
  JOIN user_accounts a ON a.student_id    = s.user_id;

-- ---------------------------------------------------------------------
-- ANALYTICS 1-3: book performance
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_book_performance_12m AS
WITH copies AS (
  SELECT book_id, COUNT(*) AS active_copies, MIN(acquired_on) AS first_acquired_on
    FROM book_copies WHERE status <> 'WITHDRAWN' GROUP BY book_id
), loans AS (
  SELECT bc.book_id, COUNT(*) AS total_issues, COUNT(DISTINCT bl.student_id) AS distinct_borrowers,
         ROUND(AVG(DATEDIFF(COALESCE(bl.returned_on, bl.lost_on, CURDATE()), bl.issued_on)), 1) AS avg_days_held,
         MAX(bl.issued_on) AS last_issued_in_window
    FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id
   WHERE bl.issued_on BETWEEN DATE_SUB(CURDATE(), INTERVAL 12 MONTH) AND CURDATE()
   GROUP BY bc.book_id
), last_ever AS (
  SELECT bc.book_id, MAX(bl.issued_on) AS last_issued_ever
    FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id GROUP BY bc.book_id
), metrics AS (
  SELECT b.book_id, b.isbn, b.title, c.active_copies,
         COALESCE(l.total_issues, 0)       AS total_issues,
         COALESCE(l.distinct_borrowers, 0) AS distinct_borrowers,
         l.avg_days_held, le.last_issued_ever,
         ROUND(COALESCE(l.total_issues, 0) / c.active_copies, 2) AS issues_per_copy
    FROM books b
    JOIN copies c ON c.book_id = b.book_id
    LEFT JOIN loans l      ON l.book_id  = b.book_id
    LEFT JOIN last_ever le ON le.book_id = b.book_id
   WHERE b.is_active = 1 AND c.first_acquired_on <= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
), ranked AS (
  SELECT m.*, CUME_DIST() OVER (PARTITION BY (total_issues > 0) ORDER BY issues_per_copy) AS cd
    FROM metrics m
)
SELECT book_id, isbn, title, active_copies, total_issues, distinct_borrowers, avg_days_held,
       issues_per_copy, last_issued_ever,
       CASE WHEN total_issues = 0 THEN 'LOW'
            WHEN cd > 0.80        THEN 'TOP'
            WHEN cd <= 0.25       THEN 'UNDER'
            ELSE 'AVERAGE' END AS performance_tier
  FROM ranked;

CREATE OR REPLACE VIEW v_top_performing_books AS
SELECT * FROM v_book_performance_12m WHERE performance_tier = 'TOP'
 ORDER BY issues_per_copy DESC, total_issues DESC, title;

CREATE OR REPLACE VIEW v_under_performing_books AS
SELECT * FROM v_book_performance_12m WHERE performance_tier = 'UNDER'
 ORDER BY issues_per_copy, total_issues, title;

CREATE OR REPLACE VIEW v_low_performing_books AS
SELECT * FROM v_book_performance_12m WHERE performance_tier = 'LOW'
 ORDER BY last_issued_ever IS NULL DESC, last_issued_ever, title;

-- ---------------------------------------------------------------------
-- ANALYTICS 4: monthly summary of fine collection
--   assessed  = fines raised that month      (account_ledger FINE_CHARGE)
--   collected = cash received that month     (fine_payments, by fine type)
--   waived    = dues written off that month  (account_ledger WAIVER)
--   closing_outstanding = cumulative assessed - collected - waived (= student dues at month end)
--   Every month from the first fine to the current month is listed (idle months show zeros).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_monthly_fine_collection AS
WITH RECURSIVE assessed AS (
  SELECT DATE_SUB(DATE(entry_date), INTERVAL DAYOFMONTH(entry_date) - 1 DAY) AS month_start,
         SUM(debit_amount) AS assessed_amount, COUNT(*) AS fines_raised
    FROM account_ledger WHERE entry_type = 'FINE_CHARGE' GROUP BY month_start
), collected AS (
  SELECT DATE_SUB(DATE(p.paid_on), INTERVAL DAYOFMONTH(p.paid_on) - 1 DAY) AS month_start,
         SUM(p.amount) AS collected_amount,
         COUNT(*) AS payments_count,
         COUNT(DISTINCT f.student_id) AS paying_students,
         SUM(CASE WHEN f.fine_type = 'OVERDUE'   THEN p.amount ELSE 0 END) AS collected_overdue,
         SUM(CASE WHEN f.fine_type = 'DAMAGE'    THEN p.amount ELSE 0 END) AS collected_damage,
         SUM(CASE WHEN f.fine_type = 'LOST_BOOK' THEN p.amount ELSE 0 END) AS collected_lost_book,
         SUM(CASE WHEN f.fine_type = 'OTHER'     THEN p.amount ELSE 0 END) AS collected_other
    FROM fine_payments p JOIN fines f ON f.fine_id = p.fine_id GROUP BY month_start
), waived AS (
  SELECT DATE_SUB(DATE(entry_date), INTERVAL DAYOFMONTH(entry_date) - 1 DAY) AS month_start,
         SUM(credit_amount) AS waived_amount
    FROM account_ledger WHERE entry_type = 'WAIVER' GROUP BY month_start
), first_month AS (
  SELECT MIN(month_start) AS month_start
    FROM (SELECT month_start FROM assessed UNION ALL SELECT month_start FROM collected
          UNION ALL SELECT month_start FROM waived) x
), months AS (               -- every month from the first activity to now, idle months included
  SELECT month_start FROM first_month
  UNION ALL
  SELECT DATE_ADD(month_start, INTERVAL 1 MONTH) FROM months
   WHERE month_start < DATE_SUB(CURDATE(), INTERVAL DAYOFMONTH(CURDATE()) - 1 DAY)
), monthly AS (
  SELECT m.month_start,
         COALESCE(a.assessed_amount, 0)      AS assessed_amount,
         COALESCE(a.fines_raised, 0)         AS fines_raised,
         COALESCE(c.collected_amount, 0)     AS collected_amount,
         COALESCE(c.payments_count, 0)       AS payments_count,
         COALESCE(c.paying_students, 0)      AS paying_students,
         COALESCE(c.collected_overdue, 0)    AS collected_overdue,
         COALESCE(c.collected_damage, 0)     AS collected_damage,
         COALESCE(c.collected_lost_book, 0)  AS collected_lost_book,
         COALESCE(c.collected_other, 0)      AS collected_other,
         COALESCE(w.waived_amount, 0)        AS waived_amount
    FROM months m
    LEFT JOIN assessed a  ON a.month_start = m.month_start
    LEFT JOIN collected c ON c.month_start = m.month_start
    LEFT JOIN waived w    ON w.month_start = m.month_start
   WHERE m.month_start IS NOT NULL
)
SELECT DATE_FORMAT(month_start, '%Y-%m') AS month, month_start,
       assessed_amount, fines_raised,
       collected_amount, payments_count, paying_students,
       collected_overdue, collected_damage, collected_lost_book, collected_other,
       waived_amount,
       ROUND(100 * collected_amount / NULLIF(assessed_amount, 0), 1) AS collected_vs_assessed_pct,
       SUM(assessed_amount - collected_amount - waived_amount) OVER (ORDER BY month_start) AS closing_outstanding
  FROM monthly
 ORDER BY month_start;

CREATE OR REPLACE VIEW v_monthly_fine_collection_by_method AS
SELECT DATE_FORMAT(paid_on, '%Y-%m') AS month,
       SUM(CASE WHEN method = 'CASH'         THEN amount ELSE 0 END) AS cash,
       SUM(CASE WHEN method = 'UPI'          THEN amount ELSE 0 END) AS upi,
       SUM(CASE WHEN method = 'CARD'         THEN amount ELSE 0 END) AS card,
       SUM(CASE WHEN method = 'NET_BANKING'  THEN amount ELSE 0 END) AS net_banking,
       SUM(CASE WHEN method = 'DEMAND_DRAFT' THEN amount ELSE 0 END) AS demand_draft,
       SUM(amount) AS total_collected
  FROM fine_payments
 GROUP BY DATE_FORMAT(paid_on, '%Y-%m')
 ORDER BY month;

-- ---------------------------------------------------------------------
-- ANALYTICS 5: monthly summary of the book ledger
--   Every month from the first ledger event to the current month (zero-activity months included).
--   Stock = copies held by the library:  +acquired +recovered -lost -withdrawn
--   Movement columns (issued/returned/damaged/repaired) do not change stock.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_monthly_book_ledger AS
WITH RECURSIVE months AS (
  SELECT DATE_SUB(MIN(event_date), INTERVAL DAYOFMONTH(MIN(event_date)) - 1 DAY) AS month_start
    FROM book_stock_ledger
  UNION ALL
  SELECT DATE_ADD(month_start, INTERVAL 1 MONTH) FROM months
   WHERE month_start < DATE_SUB(CURDATE(), INTERVAL DAYOFMONTH(CURDATE()) - 1 DAY)
), agg AS (
  SELECT DATE_SUB(event_date, INTERVAL DAYOFMONTH(event_date) - 1 DAY) AS month_start,
         SUM(event_type = 'ACQUIRED')  AS acquired,
         SUM(event_type = 'RECOVERED') AS recovered,
         SUM(event_type = 'LOST')      AS lost,
         SUM(event_type = 'WITHDRAWN') AS withdrawn,
         SUM(event_type = 'ISSUED')    AS issued,
         SUM(event_type = 'RETURNED')  AS returned,
         SUM(event_type = 'DAMAGED')   AS damaged,
         SUM(event_type = 'REPAIRED')  AS repaired,
         SUM(CASE WHEN event_type = 'ACQUIRED' THEN COALESCE(value_amount, 0) ELSE 0 END) AS acquisition_value,
         SUM(CASE WHEN event_type IN ('LOST','WITHDRAWN') THEN COALESCE(value_amount, 0) ELSE 0 END) AS write_off_value
    FROM book_stock_ledger GROUP BY month_start
), monthly AS (
  SELECT m.month_start,
         COALESCE(a.acquired, 0) AS acquired, COALESCE(a.recovered, 0) AS recovered,
         COALESCE(a.lost, 0) AS lost, COALESCE(a.withdrawn, 0) AS withdrawn,
         COALESCE(a.issued, 0) AS issued, COALESCE(a.returned, 0) AS returned,
         COALESCE(a.damaged, 0) AS damaged, COALESCE(a.repaired, 0) AS repaired,
         COALESCE(a.acquisition_value, 0) AS acquisition_value,
         COALESCE(a.write_off_value, 0) AS write_off_value
    FROM months m LEFT JOIN agg a ON a.month_start = m.month_start
   WHERE m.month_start IS NOT NULL
)
SELECT DATE_FORMAT(month_start, '%Y-%m') AS month, month_start,
       SUM(acquired + recovered - lost - withdrawn) OVER (ORDER BY month_start)
         - (acquired + recovered - lost - withdrawn)                          AS opening_stock,
       acquired, recovered, lost, withdrawn,
       SUM(acquired + recovered - lost - withdrawn) OVER (ORDER BY month_start) AS closing_stock,
       issued, returned, damaged, repaired,
       acquisition_value, write_off_value
  FROM monthly
 ORDER BY month_start;

-- ---------------------------------------------------------------------
-- CONSOLIDATED LIBRARY ACCOUNT
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_library_account_statement AS
SELECT entry_id, entry_date, entry_type, direction,
       IF(direction = 'CREDIT', amount, 0) AS credit,
       IF(direction = 'DEBIT',  amount, 0) AS debit,
       balance_after, description
  FROM library_ledger
 ORDER BY entry_id;

CREATE OR REPLACE VIEW v_monthly_library_account AS
SELECT DATE_FORMAT(entry_date, '%Y-%m') AS month,
       SUM(CASE WHEN entry_type = 'FINE_COLLECTION'     THEN amount ELSE 0 END) AS fine_collection,
       SUM(CASE WHEN entry_type = 'DAMAGE_RECOVERY'     THEN amount ELSE 0 END) AS damage_recovery,
       SUM(CASE WHEN entry_type = 'LOST_BOOK_RECOVERY'  THEN amount ELSE 0 END) AS lost_book_recovery,
       SUM(CASE WHEN entry_type = 'OTHER_INCOME'        THEN amount ELSE 0 END) AS other_income,
       SUM(IF(direction = 'CREDIT', amount, 0)) AS total_credits,
       SUM(CASE WHEN entry_type = 'BOOK_PURCHASE'       THEN amount ELSE 0 END) AS book_purchases,
       SUM(CASE WHEN entry_type = 'REPAIR_EXPENSE'      THEN amount ELSE 0 END) AS repair_expense,
       SUM(CASE WHEN entry_type = 'OTHER_EXPENSE'       THEN amount ELSE 0 END) AS other_expense,
       SUM(IF(direction = 'DEBIT', amount, 0)) AS total_debits,
       SUM(IF(direction = 'CREDIT', amount, -amount)) AS net_movement
  FROM library_ledger
 GROUP BY DATE_FORMAT(entry_date, '%Y-%m')
 ORDER BY month;

-- One-row consolidated position: cash account + student receivables + stock
CREATE OR REPLACE VIEW v_library_account_summary AS
SELECT la.name, la.opening_balance, la.current_balance,
       (SELECT COALESCE(SUM(amount), 0) FROM library_ledger WHERE direction = 'CREDIT') AS total_credits,
       (SELECT COALESCE(SUM(amount), 0) FROM library_ledger WHERE direction = 'DEBIT')  AS total_debits,
       (SELECT COALESCE(SUM(total_fined), 0)  FROM user_accounts) AS lifetime_fines_assessed,
       (SELECT COALESCE(SUM(total_paid), 0)   FROM user_accounts) AS lifetime_fines_collected,
       (SELECT COALESCE(SUM(total_waived), 0) FROM user_accounts) AS lifetime_fines_waived,
       (SELECT COALESCE(SUM(outstanding_balance), 0) FROM user_accounts) AS dues_receivable_from_students,
       (SELECT COUNT(*) FROM user_accounts WHERE outstanding_balance > 0) AS students_with_dues,
       (SELECT COUNT(*) FROM books WHERE is_active = 1) AS titles,
       (SELECT COUNT(*) FROM book_copies WHERE status <> 'WITHDRAWN') AS copies_held,
       (SELECT COUNT(*) FROM book_copies WHERE status = 'ISSUED')     AS copies_on_loan,
       (SELECT COALESCE(SUM(purchase_price), 0) FROM book_copies WHERE status <> 'WITHDRAWN') AS stock_cost_value
  FROM library_account la
 WHERE la.account_id = 1;

-- ---------------------------------------------------------------------
-- Safe directory of users (no password_hash) for librarian-facing screens
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_user_directory AS
SELECT u.user_id, u.user_type, u.full_name, u.email, u.phone, u.status,
       s.roll_no, d.code AS department, l.employee_code, l.designation
  FROM users u
  LEFT JOIN students s    ON s.user_id = u.user_id
  LEFT JOIN departments d ON d.department_id = s.department_id
  LEFT JOIN librarians l  ON l.user_id = u.user_id;
