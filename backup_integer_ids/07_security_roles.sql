-- =====================================================================
-- library  |  07_security_roles.sql   (OPTIONAL, MySQL 8.0+ roles)
--
-- Principle: people never write to the financial / ledger tables directly.
-- They call stored procedures, which run with the DEFINER's rights
-- (SQL SECURITY DEFINER is the default) and are protected by triggers.
-- Create real accounts and assign roles, e.g.
--   CREATE USER 'meera'@'%' IDENTIFIED BY '********'; GRANT 'library_librarian' TO 'meera'@'%';
--   SET DEFAULT ROLE ALL TO 'meera'@'%';
-- =====================================================================
USE library;

CREATE ROLE IF NOT EXISTS 'library_admin', 'library_librarian', 'library_analyst', 'library_app_readonly';

-- ---- DBA / system owner --------------------------------------------
GRANT ALL PRIVILEGES ON library.* TO 'library_admin';

-- ---- Librarian desk ------------------------------------------------
-- read most things (NOT users.password_hash: they get v_user_directory instead)
GRANT SELECT ON library.v_user_directory      TO 'library_librarian';
GRANT SELECT ON library.departments           TO 'library_librarian';
GRANT SELECT ON library.categories            TO 'library_librarian';
GRANT SELECT ON library.publishers            TO 'library_librarian';
GRANT SELECT ON library.authors               TO 'library_librarian';
GRANT SELECT ON library.books                 TO 'library_librarian';
GRANT SELECT ON library.book_authors          TO 'library_librarian';
GRANT SELECT ON library.book_copies           TO 'library_librarian';
GRANT SELECT ON library.loan_policies         TO 'library_librarian';
GRANT SELECT ON library.students              TO 'library_librarian';
GRANT SELECT ON library.librarians            TO 'library_librarian';
GRANT SELECT ON library.book_loans            TO 'library_librarian';
GRANT SELECT ON library.loan_renewals         TO 'library_librarian';
GRANT SELECT ON library.damage_reports        TO 'library_librarian';
GRANT SELECT ON library.fines                 TO 'library_librarian';
GRANT SELECT ON library.fine_payments         TO 'library_librarian';
GRANT SELECT ON library.user_accounts         TO 'library_librarian';
GRANT SELECT ON library.account_ledger        TO 'library_librarian';
-- catalogue maintenance: direct writes allowed on catalogue tables only
GRANT INSERT, UPDATE ON library.books         TO 'library_librarian';
GRANT INSERT, UPDATE ON library.authors       TO 'library_librarian';
GRANT INSERT, UPDATE ON library.publishers    TO 'library_librarian';
GRANT INSERT, UPDATE ON library.categories    TO 'library_librarian';
GRANT INSERT, UPDATE ON library.book_authors  TO 'library_librarian';
GRANT INSERT         ON library.book_copies   TO 'library_librarian';
GRANT UPDATE (shelf_location, condition_grade, remarks, vendor) ON library.book_copies TO 'library_librarian';
-- circulation, fines, payments, damage: ONLY through procedures
GRANT EXECUTE ON PROCEDURE library.sp_register_student           TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_issue_book                 TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_renew_loan                 TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_return_book                TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_mark_lost                  TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_report_damage              TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_repair_copy                TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_record_payment             TO 'library_librarian';
GRANT EXECUTE ON PROCEDURE library.sp_waive_fine                 TO 'library_librarian';  -- also needs librarians.can_waive_fines = 1
GRANT EXECUTE ON PROCEDURE library.sp_student_account_statement  TO 'library_librarian';
-- librarian-facing operational views
GRANT SELECT ON library.v_book_availability   TO 'library_librarian';
GRANT SELECT ON library.v_overdue_loans       TO 'library_librarian';
GRANT SELECT ON library.v_student_dues        TO 'library_librarian';

-- ---- Management / analytics (read-only, no personal data tables) -----
GRANT SELECT ON library.v_book_performance_12m             TO 'library_analyst';
GRANT SELECT ON library.v_top_performing_books             TO 'library_analyst';
GRANT SELECT ON library.v_under_performing_books           TO 'library_analyst';
GRANT SELECT ON library.v_low_performing_books             TO 'library_analyst';
GRANT SELECT ON library.v_monthly_fine_collection          TO 'library_analyst';
GRANT SELECT ON library.v_monthly_fine_collection_by_method TO 'library_analyst';
GRANT SELECT ON library.v_monthly_book_ledger              TO 'library_analyst';
GRANT SELECT ON library.v_monthly_library_account          TO 'library_analyst';
GRANT SELECT ON library.v_library_account_summary          TO 'library_analyst';
GRANT SELECT ON library.v_library_account_statement        TO 'library_analyst';
GRANT EXECUTE ON PROCEDURE library.sp_book_performance     TO 'library_analyst';

-- ---- Student-facing web app (catalogue search only) -----------------
-- Per-student data (own loans / dues) should be served by the application
-- using a service account that filters on the logged-in student_id.
GRANT SELECT ON library.v_book_availability TO 'library_app_readonly';
