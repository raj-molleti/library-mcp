# College Library Database — `library_db` (MySQL 8)

Design document for the college library database: catalogue, users, circulation, fines and damages, accounts, and the analytics layer. Every table, trigger, procedure and view described here is implemented in the SQL files in [`sql/`](sql/) and was tested on **MySQL 8.0.46** (see [§12](#12-how-this-was-verified)).

---

## 1. Scope and assumptions

| Area | Requested | How it is modelled |
|---|---|---|
| **Library database** | Books | `books` (title/edition) + `book_copies` (each physical item) |
| | Users: students, librarians | `users` supertype + `students` / `librarians` subtypes |
| | Transactions: issue / return | `book_loans` (+ `loan_renewals`) |
| | Transactions: fines and damages | `fines`, `fine_payments`, `damage_reports` |
| | Accounts: user account | `user_accounts` + `account_ledger` — one **fine account per student** |
| | Accounts: consolidated library account | `library_account` (single row) + `library_ledger` |
| **Analytics** | Top / under / low performing books | `v_top_…`, `v_under_…`, `v_low_performing_books` |
| | Monthly summary of fine collection | `v_monthly_fine_collection` |
| | Monthly summary of book ledger | `v_monthly_book_ledger` (fed by `book_stock_ledger`) |

**Interpretations I made — please confirm or change:**

1. **"User account"** means the student's *financial* account (fines charged, paid, waived, balance owed). Login credentials live in `users`; authentication itself is left to the application.
2. **Only students borrow and incur fines.** Librarians operate the desk and have no fine account.
3. **"Book ledger"** means a movement ledger of every stock and circulation event per copy (acquired, issued, returned, damaged, repaired, lost, recovered, withdrawn). The monthly summary gives opening stock, movements and closing stock.
4. **Currency** is INR; every money column is `DECIMAL(10,2)` or wider.
5. **Policy defaults** (all editable in `loan_policies`): UG 3 books / 14 days, PG 5 / 21, Research 10 / 30; fine ₹2/day (₹1 for research); lost-book fee ₹100 on top of replacement value.
6. **Performance tiers** use the thresholds in [§9](#9-analytics) (top 20 %, bottom 25 %, zero issues = low). These are my choice, not a library standard.

---

## 2. Design principles

- **Copies are not titles.** Popularity is a property of a *title* (`books`); availability, damage and loss belong to a *copy* (`book_copies`).
- **One user supertype, two subtypes.** A composite foreign key `(user_id, user_type)` makes it impossible to attach a `students` row to a librarian's user (or the reverse).
- **The database enforces the rules, not just the app.** Borrowing limits, overdue blocks, over-payment, closed-loan edits and double-issue are all rejected by triggers, `CHECK` constraints or unique keys.
- **Money is never edited — only appended.** `fine_payments`, `account_ledger`, `library_ledger` and `book_stock_ledger` are append-only (triggers reject `UPDATE`/`DELETE`). Corrections are new, offsetting entries.
- **Ledgers post automatically.** Application code calls a stored procedure; triggers write every ledger line, so the ledgers cannot drift from the transactions.
- **Business dates, not system time.** Ledger entries carry the date of the *business event* (issue date, return date, payment date). Back-dated or imported history therefore lands in the right month in the monthly reports.

---

## 3. Entity-relationship diagram

```mermaid
erDiagram
    departments ||--o{ students : "belongs to"
    loan_policies ||--o{ students : "governs"
    users ||--o| students : "is a"
    users ||--o| librarians : "is a"

    categories ||--o{ categories : "parent of"
    categories ||--o{ books : "classifies"
    publishers ||--o{ books : "publishes"
    books ||--o{ book_authors : "written by"
    authors ||--o{ book_authors : "writes"
    books ||--o{ book_copies : "has copies"

    book_copies ||--o{ book_loans : "lent in"
    students ||--o{ book_loans : "borrows"
    librarians ||--o{ book_loans : "issues / receives"
    book_loans ||--o{ loan_renewals : "renewed by"

    book_copies ||--o{ damage_reports : "damaged"
    book_loans |o--o{ damage_reports : "found during"
    students ||--o{ fines : "owes"
    book_loans |o--o{ fines : "caused by"
    damage_reports |o--o| fines : "charged as"
    fines ||--o{ fine_payments : "settled by"

    students ||--|| user_accounts : "has account"
    user_accounts ||--o{ account_ledger : "entries"
    fine_payments ||--o{ library_ledger : "credits"
    book_copies ||--o{ library_ledger : "purchase / repair"
    book_copies ||--o{ book_stock_ledger : "events"

    users {
        int user_id PK
        varchar user_type "STUDENT or LIBRARIAN"
        varchar email UK
        varchar password_hash
        enum status
    }
    students {
        int user_id "PK, FK"
        varchar roll_no UK
        int department_id FK
        int policy_id FK
        enum enrollment_status
    }
    librarians {
        int user_id "PK, FK"
        varchar employee_code UK
        enum designation
        bool can_waive_fines
    }
    books {
        int book_id PK
        varchar isbn UK
        varchar title
        decimal list_price "replacement value"
    }
    book_copies {
        int copy_id PK
        int book_id FK
        varchar accession_no UK
        enum status "AVAILABLE ISSUED DAMAGED LOST WITHDRAWN"
    }
    book_loans {
        bigint loan_id PK
        int copy_id FK
        int student_id FK
        date issued_on
        date due_date
        date returned_on
        enum status "ISSUED RETURNED LOST"
    }
    fines {
        bigint fine_id PK
        enum fine_type "OVERDUE DAMAGE LOST_BOOK OTHER"
        decimal amount
        decimal paid_amount
        decimal waived_amount
        decimal outstanding_amount "generated"
        enum status
    }
    fine_payments {
        bigint payment_id PK
        bigint fine_id FK
        decimal amount
        enum method
        varchar receipt_no UK
    }
    user_accounts {
        int account_id PK
        int student_id UK
        decimal outstanding_balance "generated"
    }
    library_account {
        tinyint account_id "always 1"
        decimal current_balance
    }
```

---

## 4. Table reference

Full DDL is in [`sql/01_schema.sql`](sql/01_schema.sql). Engine InnoDB, charset `utf8mb4`.

### 4.1 Catalogue

| Table | Purpose | Notable columns / constraints |
|---|---|---|
| `departments` | Academic departments | `code` unique |
| `categories` | Subject classification | self-reference `parent_category_id` |
| `publishers`, `authors` | Lookups | |
| `books` | A title/edition | `isbn` unique (nullable for institutional/old titles); `list_price` = replacement value; `FULLTEXT(title, subtitle)` for search |
| `book_authors` | Book ↔ author (M:N) | PK `(book_id, author_id)`, `author_order` |
| `book_copies` | One row per physical item | `accession_no` unique; `status` ∈ AVAILABLE, ISSUED, DAMAGED, LOST, WITHDRAWN; `purchase_price`, `acquired_on` |

### 4.2 Policies and users

| Table | Purpose | Notable columns / constraints |
|---|---|---|
| `loan_policies` | Borrowing rules per student category | `max_books`, `loan_days`, `max_renewals`, `renewal_days`, `fine_per_day`, `fine_block_limit`, `lost_book_fee` |
| `users` | Supertype for everyone who logs in | `user_type` ∈ STUDENT, LIBRARIAN; `email` unique; **`password_hash` only — never plain text**; unique `(user_id, user_type)` for the subtype FKs |
| `students` | Student profile | `roll_no` unique; department; program; `policy_id`; `enrollment_status`; FK `(user_id, user_type='STUDENT')` |
| `librarians` | Staff profile | `employee_code` unique; `designation`; `can_waive_fines` privilege flag |

### 4.3 Transactions

| Table | Purpose | Notable columns / constraints |
|---|---|---|
| `book_loans` | Issue and return | `issued_on`, `due_date`, `returned_on`, `lost_on`, `status`; **generated `open_copy_id` + UNIQUE** = a copy can never be on two open loans; `CHECK` ties `status` to `returned_on` / `lost_on` |
| `loan_renewals` | Audit trail of due-date extensions | previous / new due date, who renewed |
| `damage_reports` | Damage found on a copy | `severity` ∈ MINOR…UNUSABLE; `repair_cost` (library expense) vs `student_charge` (billed); `resolution` OPEN / REPAIRED / WRITTEN_OFF; `loan_id` nullable (found on shelf) |
| `fines` | Anything a student owes | `fine_type` ∈ OVERDUE, DAMAGE, LOST_BOOK, OTHER; `amount`, `paid_amount`, `waived_amount`, **generated `outstanding_amount`**; status derived by trigger; unique guards: one OVERDUE and one LOST_BOOK fine per loan, one fine per damage report |
| `fine_payments` | Money received (append-only) | `amount`, `paid_on`, `method` (CASH, UPI, CARD, NET_BANKING, DEMAND_DRAFT), `reference_no`, `receipt_no` unique |

### 4.4 Accounts and ledgers

| Table | Purpose | Notes |
|---|---|---|
| `user_accounts` | **Student account** — running totals | One per student, created automatically; `total_fined`, `total_paid`, `total_waived`, generated `outstanding_balance`; `CHECK` paid + waived ≤ fined |
| `account_ledger` | **Student ledger** (append-only) | `debit_amount` raises what the student owes (fine charge); `credit_amount` lowers it (payment, waiver); `balance_after` |
| `library_account` | **Consolidated library account** | Exactly one row (`account_id = 1`, enforced by `CHECK`); `current_balance` kept by trigger |
| `library_ledger` | **Library cash ledger** (append-only) | Credits: FINE_COLLECTION, DAMAGE_RECOVERY, LOST_BOOK_RECOVERY, OTHER_INCOME. Debits: BOOK_PURCHASE, REPAIR_EXPENSE, OTHER_EXPENSE. `CHECK` forces the right direction per type; `balance_after` |
| `book_stock_ledger` | **Book ledger** (append-only) | One row per event: ACQUIRED, ISSUED, RETURNED, DAMAGED, REPAIRED, LOST, RECOVERED, WITHDRAWN; carries `book_id` (denormalised for fast analytics) and `value_amount` |

> **Stock vs movement.** Stock events change what the library holds: ACQUIRED +1, RECOVERED +1, LOST −1, WITHDRAWN −1. ISSUED / RETURNED / DAMAGED / REPAIRED are movement events and do not change the holding.

---

## 5. Business rules and where they are enforced

| Rule | Enforced by |
|---|---|
| A copy can be issued only if `AVAILABLE` | `trg_book_loans_bi` |
| A copy cannot be on two open loans (backstop for two desks issuing at once) | `UNIQUE(open_copy_id)` |
| Student must be ACTIVE and ENROLLED | `trg_book_loans_bi` |
| Borrowing limit per policy (`max_books`) | `trg_book_loans_bi` |
| No new issue while the student has an overdue open loan | `trg_book_loans_bi` |
| No new issue while dues exceed the policy's `fine_block_limit` | `trg_book_loans_bi` |
| Renew only open, not-yet-overdue loans, up to `max_renewals` | `sp_renew_loan` |
| Overdue fine = days late × `fine_per_day`, **capped at the book's `list_price`** | `sp_return_book` |
| Lost book fine = `list_price` + policy `lost_book_fee` | `sp_mark_lost` |
| Damage can be reported only on a copy that is back on the shelf; a student charge needs a returned loan | `sp_report_damage` |
| UNUSABLE damage writes the copy off (WITHDRAWN) | `sp_report_damage` |
| Payment cannot exceed the outstanding amount | `trg_fine_payments_bi` (+ `CHECK` on `fines`) |
| Only librarians with `can_waive_fines = 1` may waive, and a reason is mandatory | `sp_waive_fine` |
| Fine amount and student cannot be edited; paid / waived can only grow | `trg_fines_bu` |
| Closed loans are immutable | `trg_book_loans_bu` |
| WITHDRAWN copies are final; a LOST copy can only be recovered (→ AVAILABLE) | `trg_book_copies_bu` |
| Ledgers and payments are append-only | `*_bu` / `*_bd` triggers |
| A student row can only reference a STUDENT user, a librarian row a LIBRARIAN user | composite FK + `CHECK` |

---

## 6. Workflows and automatic postings

Applications call the procedure; the triggers do the rest.

| Event | Procedure | Loan / copy | Book ledger | Fine | Student ledger | Library ledger |
|---|---|---|---|---|---|---|
| New copy bought | *insert into `book_copies`* | copy AVAILABLE | ACQUIRED | | | BOOK_PURCHASE (debit) |
| Issue | `sp_issue_book` | loan ISSUED, copy ISSUED | ISSUED | | | |
| Renew | `sp_renew_loan` | due date moves; renewal row | | | | |
| Return on time | `sp_return_book` | loan RETURNED, copy AVAILABLE | RETURNED | | | |
| Return late | `sp_return_book` | as above | RETURNED | OVERDUE fine | FINE_CHARGE (debit) | |
| Book lost | `sp_mark_lost` | loan LOST, copy LOST | LOST | LOST_BOOK fine | FINE_CHARGE (debit) | |
| Damage, billed | `sp_report_damage` | copy DAMAGED | DAMAGED | DAMAGE fine | FINE_CHARGE (debit) | |
| Damage, unusable | `sp_report_damage` | copy WITHDRAWN | WITHDRAWN | (optional) | | |
| Repair done | `sp_repair_copy` | copy AVAILABLE | REPAIRED | | | REPAIR_EXPENSE (debit) |
| Fine payment | `sp_record_payment` | | | paid ↑, status updates | PAYMENT (credit) | FINE_COLLECTION / DAMAGE_RECOVERY / LOST_BOOK_RECOVERY (credit) |
| Waiver | `sp_waive_fine` | | | waived ↑ | WAIVER (credit) | |
| Lost copy found | *update copy to AVAILABLE* | copy AVAILABLE | RECOVERED | | | |

**Fine status** is always derived: `PENDING` → `PARTIALLY_PAID` → `PAID`; `WAIVED` means fully waived with nothing paid. A fine that is partly paid and then has the remainder waived shows `PAID` (fully settled).

---

## 7. Triggers (24)

| Group | Triggers | Job |
|---|---|---|
| Students | `trg_students_ai` | Create the student's `user_accounts` row |
| Copies | `trg_book_copies_bi / ai / bu / au` | Force new copies AVAILABLE; log ACQUIRED + purchase debit; block illegal status moves; log LOST / WITHDRAWN / DAMAGED / REPAIRED / RECOVERED |
| Loans | `trg_book_loans_bi / ai / bu / au` | Validate issue; set copy status; log ISSUED / RETURNED; keep closed loans immutable |
| Fines | `trg_fines_bi / ai / bu / au` | Validate; post FINE_CHARGE; derive status; post WAIVER |
| Payments | `trg_fine_payments_bi / ai / bu / bd` | Block overpayment; update fine, student account, both ledgers; append-only |
| Library ledger | `trg_library_ledger_bi` | Maintain `library_account.current_balance` and `balance_after` |
| Append-only | `trg_account_ledger_*`, `trg_library_ledger_bu/bd`, `trg_book_stock_ledger_*` | Reject `UPDATE` / `DELETE` |

Bulk-importing *closed* historical loans (status RETURNED) is supported: the trigger logs both ISSUED and RETURNED events at the original dates and skips the issue validation.

---

## 8. Stored procedures (12)

| Procedure | Parameters | Result |
|---|---|---|
| `sp_register_student` | email, password_hash, name, phone, roll_no, dept code, program, admission year, current year, policy name | new `user_id` |
| `sp_register_librarian` | email, password_hash, name, phone, employee code, designation, can_waive, joined_on | new `user_id` |
| `sp_issue_book` | accession_no, student_id, librarian_id | loan id, title, due date |
| `sp_renew_loan` | loan_id, librarian_id | old / new due date, renewals used |
| `sp_return_book` | loan_id, librarian_id, return_date (NULL = today) | days late, fine amount, fine id |
| `sp_mark_lost` | loan_id, librarian_id | fine id and amount |
| `sp_report_damage` | copy_id, loan_id (NULL ok), severity, description, repair_cost, student_charge, librarian_id | damage id, fine id, new copy status |
| `sp_repair_copy` | damage_id, actual_cost, librarian_id | copy back on shelf |
| `sp_record_payment` | fine_id, amount, method, reference_no, librarian_id | payment id, receipt no, remaining |
| `sp_waive_fine` | fine_id, amount (NULL = all outstanding), reason, librarian_id | updated fine |
| `sp_student_account_statement` | student_id, from, to (NULL = all) | summary + ledger lines |
| `sp_book_performance` | from, to, tier (NULL = all) | performance report for **any window** |

All write procedures run in a single transaction and roll back on any error.

---

## 9. Analytics

### 9.1 Book performance — top / under / low

Window: **rolling 12 months** (`v_book_performance_12m`); use `sp_book_performance(from, to, tier)` for any other window.

- **Eligible:** active book with at least one non-withdrawn copy acquired ≥ 60 days before the window ends (new arrivals are not judged).
- **Metric:** `issues_per_copy` = issues in window ÷ non-withdrawn copies, so a title with 4 copies is not unfairly rated against one with 1. Also reported: total issues, distinct borrowers, average days held, last issue date.

| Tier | Rule | View |
|---|---|---|
| **TOP** | Among books with ≥ 1 issue, in the **top 20 %** of `issues_per_copy` (`CUME_DIST > 0.80`) | `v_top_performing_books` |
| **AVERAGE** | Everything in between | `v_book_performance_12m` |
| **UNDER** | Among books with ≥ 1 issue, in the **bottom 25 %** (`CUME_DIST ≤ 0.25`) | `v_under_performing_books` |
| **LOW** | **Zero issues** in the window (dead stock) | `v_low_performing_books` |

Percentiles are computed only among books that were actually borrowed, so a large block of never-borrowed titles cannot distort the TOP / UNDER cut-offs. To change the percentages, edit the `0.80` / `0.25` constants in the view and in `sp_book_performance`.

*Sample output (seed data):* TOP = Clean Code (28 issues, 3 copies), Introduction to Algorithms (24), The Pragmatic Programmer (14); UNDER = Design Patterns, The Mythical Man-Month; LOW = Clean Architecture, The Art of Electronics, Thinking, Fast and Slow.

### 9.2 Monthly summary of fine collection — `v_monthly_fine_collection`

One row per month from the first fine to today (idle months show zeros):

| Column | Meaning |
|---|---|
| `assessed_amount`, `fines_raised` | Fines charged that month (from `account_ledger`) |
| `collected_amount`, `payments_count`, `paying_students` | Cash received that month |
| `collected_overdue / _damage / _lost_book / _other` | Collection split by fine type |
| `waived_amount` | Dues written off that month |
| `collected_vs_assessed_pct` | Collection ratio |
| `closing_outstanding` | Running total of assessed − collected − waived = **what students owe at month end** |

`v_monthly_fine_collection_by_method` splits collections into cash / UPI / card / net banking / demand draft.

*Sample (December, seed data):* assessed ₹1,112 · collected ₹650 · waived ₹8 · closing outstanding ₹508, which equals the receivable shown in `v_library_account_summary`.

### 9.3 Monthly summary of the book ledger — `v_monthly_book_ledger`

One row per month from the first event to today:

`opening_stock` · `acquired` · `recovered` · `lost` · `withdrawn` · `closing_stock` · `issued` · `returned` · `damaged` · `repaired` · `acquisition_value` · `write_off_value`

`closing_stock` always equals the number of copies that are neither LOST nor WITHDRAWN (checked in [`06_analytics_queries.sql`](sql/06_analytics_queries.sql), query F4).

### 9.4 Consolidated library account

| View | Shows |
|---|---|
| `v_library_account_summary` | One row: cash balance, credits / debits, lifetime fines assessed / collected / waived, **receivable from students**, titles and copies held, copies on loan, stock cost value |
| `v_library_account_statement` | Ledger with debit / credit / running balance |
| `v_monthly_library_account` | Monthly income by source vs expenses (purchases, repairs) |

### 9.5 Operational views

`v_book_availability` (copies available per title) · `v_overdue_loans` (with the fine if returned today) · `v_student_dues` (with a "borrowing blocked" flag) · `v_user_directory` (users without password hashes).

---

## 10. SQL files

Run from the `sql/` folder.

| File | Contents |
|---|---|
| [`install_all.sql`](sql/install_all.sql) | One-shot installer (01 → 05) |
| [`01_schema.sql`](sql/01_schema.sql) | Database, 21 tables, constraints, indexes |
| [`02_triggers.sql`](sql/02_triggers.sql) | 24 triggers |
| [`03_procedures.sql`](sql/03_procedures.sql) | 12 stored procedures |
| [`04_views_analytics.sql`](sql/04_views_analytics.sql) | 14 views (operational + analytics) |
| [`05_seed_data.sql`](sql/05_seed_data.sql) | Sample data: 14 titles, 27 copies, 3 librarians, 9 students, ~12 months of loans, and scenarios that exercise every procedure |
| [`06_analytics_queries.sql`](sql/06_analytics_queries.sql) | Ready-to-run reports and integrity checks (read-only) |
| [`07_security_roles.sql`](sql/07_security_roles.sql) | Optional MySQL roles: admin, librarian, analyst, app read-only |

```bash
cd sql
mysql -u root -p < install_all.sql        # schema + triggers + procedures + views + sample data
mysql -u root -p library_db < 06_analytics_queries.sql
```

**Requires MySQL 8.0.16+** (enforced `CHECK` constraints, window functions, recursive CTEs, roles). MariaDB was not tested. **`01_schema.sql` drops and recreates every table**, so remove the `05_seed_data.sql` line from `install_all.sql` for a production install and never re-run on a live database.

---

## 11. Security

- Passwords: store only a bcrypt / argon2 hash in `users.password_hash`. The seed file uses obvious placeholder strings.
- Roles in `07_security_roles.sql`: librarians get read access, catalogue edits, and `EXECUTE` on the circulation procedures — **no direct write access to loans, fines, payments or ledgers**. Procedures run with definer rights, so this works.
- Librarians read users through `v_user_directory` (no password hash). Students should only reach the database through the application, which filters by the logged-in `student_id`.
- Fine waivers require the `can_waive_fines` flag and a written reason, and the waiver itself is a permanent ledger entry.

---

## 12. How this was verified

Everything was loaded into a real MySQL 8.0.46 server, from scratch, via `install_all.sql`.

- **Reconciliation after loading the seed data (all passed):** student account totals = sum of `fines`; payments = `fines.paid_amount` = library credits from payments; last `balance_after` = outstanding balance for every student; `library_account.current_balance` = recomputed ledger sum; copies marked ISSUED = open loans; book-ledger closing stock = live copies; December's closing fine receivable = the `v_library_account_summary` receivable.
- **17 negative tests — every invalid operation was rejected with the intended message** (the one valid operation in the set, recovering a lost copy, succeeded): issue above dues limit, issue with overdue book, issue an already-issued copy, exceed borrowing limit, renew overdue loan, exceed renewal limit, over-pay a fine, waive without privilege, edit or delete any ledger or payment, return a closed loan, change a withdrawn copy, duplicate overdue fine, student-as-librarian, tamper with a fine amount, malformed loan state, damage on a copy not on the shelf, illegal LOST transition.
- `sp_book_performance` returns exactly the same tiers as the view for the same window.
- Every view returns cleanly on an **empty** database (day one of production).

---

## 13. Known limits and possible extensions

- **Fine calculation** counts calendar days. Library holidays / weekends are not excluded; add a `holidays` table and use it in `sp_return_book` if needed.
- **Reservations / holds** (queue for a borrowed title) are not modelled.
- **Event dates for copy-status changes** (LOST, DAMAGED, WITHDRAWN, REPAIRED, RECOVERED) are stamped with the day the status changed, not a back-dated date.
- **Current copy counts** are used for `issues_per_copy`, so a copy bought mid-window is counted for the whole window.
- **Scale:** the indexes are sized for a college library (hundreds of thousands of loans). For millions of rows, consider partitioning `book_loans` and `book_stock_ledger` by year.
- **Possible additions:** member categories beyond students (faculty), an e-resources table, SMS / e-mail overdue notifications driven from `v_overdue_loans`, and a periodic month-end closing table if you need frozen monthly snapshots rather than live views.
