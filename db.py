from contextlib import closing

from contextlib import closing
from datetime import date, timedelta
import mysql.connector
import os
from dotenv import load_dotenv
import logging

load_dotenv()

# Connect to the MySQL database using environment variables
def connect():
    return mysql.connector.connect(
    host=os.getenv("MYSQL_HOST", "localhost"),  
    user=os.getenv("MYSQL_USERNAME", "root"),
    password=os.getenv("MYSQL_ROOT_PASSWORD", ""),  
    database=os.getenv("MYSQL_DATABASE", "library")
    )


def execute(conn, sql, params=None):
    """Run a statement.

    Returns a list of rows for SELECT, or the affected row count
    for INSERT, UPDATE and DELETE.
    """
    with closing(conn.cursor(dictionary=True)) as cursor:
        try:
            cursor.execute(sql, params)
            result = cursor.fetchall() if cursor.with_rows else cursor.rowcount
            conn.commit()
            return result
        except mysql.connector.Error:
            logging.exception("Error executing SQL")
            conn.rollback()
            raise


# One row per book, with its category, authors and number of available copies
BOOK_SELECT = """
    SELECT b.book_id, b.title, b.isbn, b.list_price, b.is_active,
           c.name AS category,
           (SELECT GROUP_CONCAT(a.full_name ORDER BY ba.author_order SEPARATOR ', ')
              FROM book_authors ba
              JOIN authors a ON a.author_id = ba.author_id
             WHERE ba.book_id = b.book_id) AS authors,
           (SELECT COUNT(*)
              FROM book_copies bc
             WHERE bc.book_id = b.book_id AND bc.status = 'AVAILABLE') AS available_copies
      FROM books b
      JOIN categories c ON c.category_id = b.category_id
"""

def _clean_book(book):
    """Convert MySQL types to plain Python types."""
    book["is_active"] = bool(book["is_active"])
    book["list_price"] = float(book["list_price"])
    book["authors"] = book["authors"] or "Unknown"
    return book


def get_book_by_title(conn, query, category=""):
    """Return active books whose title or author contains query."""
    sql = f"""
        SELECT * FROM ({BOOK_SELECT}) AS x
        WHERE is_active = 1
          AND (LOCATE(%s, title) > 0 OR LOCATE(%s, authors) > 0)
          AND (%s = '' OR LOCATE(%s, category) > 0)
        ORDER BY title
    """
    rows = execute(conn, sql, (query, query, category, category))
    return [_clean_book(row) for row in rows]


def get_all_books(conn):
    """Return all books in the database."""
    return [_clean_book(row) for row in execute(conn, BOOK_SELECT + " ORDER BY b.title")]


def get_book(conn, book_id):
    """Return one book, or None if it does not exist."""
    rows = execute(conn, BOOK_SELECT + " WHERE b.book_id = %s", (book_id,))
    return _clean_book(rows[0]) if rows else None


def get_availability(conn, query="", category="", only_available=False):
    """Return the copy counts of active books.

    Empty filters match every book. Withdrawn copies are not counted, and
    copies kept aside for a reservation are not counted as available.
    """
    sql = """
        SELECT * FROM (
            SELECT v.book_id, v.title, COALESCE(v.authors, 'Unknown') AS authors, v.category,
                   v.total_copies, v.issued_copies, v.unavailable_copies,
                   v.available_copies - COUNT(r.reservation_id) AS available_copies,
                   COUNT(r.reservation_id) AS reserved_copies,
                   (SELECT COUNT(*) FROM book_reservations w
                     WHERE w.book_id = v.book_id AND w.status = 'WAITING') AS waiting_list
              FROM v_book_availability v
              LEFT JOIN book_reservations r ON r.book_id = v.book_id AND r.status = 'READY'
             GROUP BY v.book_id, v.title, v.authors, v.category, v.total_copies,
                      v.issued_copies, v.unavailable_copies, v.available_copies
        ) AS x
         WHERE (%s = '' OR LOCATE(%s, title) > 0 OR LOCATE(%s, authors) > 0)
           AND (%s = '' OR LOCATE(%s, category) > 0)
           AND (%s = 0 OR available_copies > 0)
         ORDER BY title
    """
    rows = execute(conn, sql, (query, query, query, category, category, int(only_available)))
    for row in rows:
        # SUM() in the view returns Decimal, which is not a plain number in JSON
        for field in ("total_copies", "available_copies", "issued_copies", "unavailable_copies",
                      "reserved_copies", "waiting_list"):
            row[field] = int(row[field])
        row["available"] = row["available_copies"] > 0
    return rows


def issue_book(conn, book_id, student_id, librarian_id):
    """Issue a copy of a book to a student. Returns the new loan.

    A copy kept aside for this student's reservation is used first. Copies
    kept aside for other students are not issued.
    """
    with _cursor(conn) as cur:
        try:
            _expire_holds(cur)

            # Step 1: is a copy kept aside for this student?
            cur.execute("""
                SELECT reservation_id, copy_id
                  FROM book_reservations
                 WHERE book_id = %s AND student_id = %s AND status = 'READY'
                   FOR UPDATE
            """, (book_id, student_id))
            held = cur.fetchone()
            copy_id = held["copy_id"] if held else _free_copy(cur, book_id)
            if copy_id is None:
                raise ValueError(f"No copy of book {book_id} is available. Reserve it instead.")

            cur.execute("SELECT accession_no FROM book_copies WHERE copy_id = %s", (copy_id,))
            accession_no = cur.fetchone()["accession_no"]

            # Step 2: let the stored procedure create the loan
            cur.callproc("sp_issue_book", (accession_no, student_id, librarian_id))
            loan = next(cur.stored_results()).fetchone()    # a dict, read by column name

            # Step 3: the reservation is done
            if held:
                cur.execute("""
                    UPDATE book_reservations SET status = 'FULFILLED', closed_at = NOW()
                     WHERE reservation_id = %s
                """, (held["reservation_id"],))
            conn.commit()
        except Exception:
            conn.rollback()
            raise

    return {
        "loan_id": loan["loan_id"],
        "title": loan["title"],
        "accession_no": loan["accession_no"],
        "issue_on": str(loan["issued_on"]),
        "due_date": str(loan["due_date"]),
        "reservation_id": held["reservation_id"] if held else None,
    }

# ---------------------------------------------------------------------
# Reservations
# ---------------------------------------------------------------------
HOLD_DAYS = 3   # days a student has to collect a copy kept aside for them


def _cursor(conn):
    # buffered=True reads every row at once, so a query that returns more
    # rows than we fetch does not block the next query
    return closing(conn.cursor(dictionary=True, buffered=True))


def _free_copy(cur, book_id):
    """Return a copy_id that is on the shelf and not kept aside, or None."""
    cur.execute("""
        SELECT bc.copy_id
          FROM book_copies bc
          JOIN books b ON b.book_id = bc.book_id
         WHERE bc.book_id = %s AND bc.status = 'AVAILABLE' AND b.is_active = 1
           AND NOT EXISTS (SELECT 1 FROM book_reservations r
                            WHERE r.copy_id = bc.copy_id AND r.status = 'READY')
         ORDER BY bc.acquired_on, bc.accession_no
         LIMIT 1
    """, (book_id,))
    row = cur.fetchone()
    return row["copy_id"] if row else None


def _hold_for_next(cur, book_id):
    """Keep a free copy aside for the first student waiting for the book.

    Returns that reservation, or None if nobody is waiting or no copy is free.
    """
    cur.execute("""
        SELECT reservation_id, student_id
          FROM book_reservations
         WHERE book_id = %s AND status = 'WAITING'
         ORDER BY reservation_id
         LIMIT 1
           FOR UPDATE
    """, (book_id,))
    first = cur.fetchone()
    if first is None:
        return None
    copy_id = _free_copy(cur, book_id)
    if copy_id is None:
        return None
    cur.execute("""
        UPDATE book_reservations
           SET status = 'READY', copy_id = %s, ready_on = CURDATE(),
               hold_until = DATE_ADD(CURDATE(), INTERVAL %s DAY)
         WHERE reservation_id = %s
    """, (copy_id, HOLD_DAYS, first["reservation_id"]))
    first["hold_until"] = str(date.today() + timedelta(days=HOLD_DAYS))
    return first


def _expire_holds(cur):
    """Close holds that were not collected in time and pass the copy on."""
    cur.execute("""
        SELECT reservation_id, book_id
          FROM book_reservations
         WHERE status = 'READY' AND hold_until < CURDATE()
           FOR UPDATE
    """)
    for expired in cur.fetchall():
        cur.execute("""
            UPDATE book_reservations SET status = 'EXPIRED', closed_at = NOW()
             WHERE reservation_id = %s
        """, (expired["reservation_id"],))
        _hold_for_next(cur, expired["book_id"])


def reserve_book(conn, book_id, student_id):
    """Put a student in the queue for a book. Returns the reservation."""
    with _cursor(conn) as cur:
        try:
            _expire_holds(cur)

            cur.execute("SELECT is_active FROM books WHERE book_id = %s", (book_id,))
            book = cur.fetchone()
            if book is None or not book["is_active"]:
                raise ValueError(f"Book {book_id} not found.")

            cur.execute("""
                SELECT u.status, s.enrollment_status
                  FROM students s JOIN users u ON u.user_id = s.user_id
                 WHERE s.user_id = %s
            """, (student_id,))
            student = cur.fetchone()
            if student is None:
                raise ValueError(f"Student {student_id} not found.")
            if student["status"] != "ACTIVE" or student["enrollment_status"] != "ENROLLED":
                raise ValueError(f"Student {student_id} is not active.")

            if _free_copy(cur, book_id) is not None:
                raise ValueError(f"A copy of {book_id} is on the shelf. Issue it instead of reserving.")

            cur.execute("""
                SELECT 1
                  FROM book_loans bl JOIN book_copies bc ON bc.copy_id = bl.copy_id
                 WHERE bl.student_id = %s AND bc.book_id = %s AND bl.status = 'ISSUED'
            """, (student_id, book_id))
            if cur.fetchone():
                raise ValueError(f"Student {student_id} already has book {book_id}.")

            cur.execute(
                "INSERT INTO book_reservations (book_id, student_id) VALUES (%s, %s)",
                (book_id, student_id),
            )
            reservation_id = cur.lastrowid

            cur.execute("""
                SELECT COUNT(*) AS position
                  FROM book_reservations
                 WHERE book_id = %s AND status = 'WAITING' AND reservation_id <= %s
            """, (book_id, reservation_id))
            position = cur.fetchone()["position"]
            conn.commit()
        except Exception:
            conn.rollback()
            raise

    return {"reservation_id": reservation_id, "book_id": book_id, "queue_position": position}


def cancel_reservation(conn, reservation_id, student_id):
    """Cancel an open reservation. A copy kept aside goes to the next student."""
    with _cursor(conn) as cur:
        try:
            _expire_holds(cur)

            cur.execute("""
                SELECT book_id, student_id, status
                  FROM book_reservations
                 WHERE reservation_id = %s
                   FOR UPDATE
            """, (reservation_id,))
            reservation = cur.fetchone()
            if reservation is None or reservation["student_id"] != student_id:
                raise ValueError(f"Reservation {reservation_id} not found for student {student_id}.")
            if reservation["status"] not in ("WAITING", "READY"):
                raise ValueError(f"Reservation {reservation_id} is already {reservation['status'].lower()}.")

            cur.execute("""
                UPDATE book_reservations SET status = 'CANCELLED', closed_at = NOW()
                 WHERE reservation_id = %s
            """, (reservation_id,))

            next_in_line = None
            if reservation["status"] == "READY":    # its copy is free again
                next_in_line = _hold_for_next(cur, reservation["book_id"])
            conn.commit()
        except Exception:
            conn.rollback()
            raise

    return {"reservation_id": reservation_id, "book_id": reservation["book_id"],
            "next_in_line": next_in_line}


# ---------------------------------------------------------------------
# Returns and reminders
# ---------------------------------------------------------------------
def process_return(conn, loan_id, librarian_id, return_date=None):
    """Record a return, with any late fine, and keep the copy for the next reservation."""
    with _cursor(conn) as cur:
        try:
            # The procedure closes the loan, adds the fine and commits by itself
            cur.callproc("sp_return_book", (loan_id, librarian_id, return_date))
            result = next(cur.stored_results()).fetchone()    # a dict, read by column name

            cur.execute("""
                SELECT bc.book_id, b.title
                  FROM book_loans bl
                  JOIN book_copies bc ON bc.copy_id = bl.copy_id
                  JOIN books b        ON b.book_id = bc.book_id
                 WHERE bl.loan_id = %s
            """, (loan_id,))
            book = cur.fetchone()

            _expire_holds(cur)
            reserved_for = _hold_for_next(cur, book["book_id"])
            conn.commit()
        except Exception:
            conn.rollback()
            raise

    return {
        "loan_id": loan_id,
        "book_id": book["book_id"],
        "title": book["title"],
        "returned_on": str(result["returned_on"]),
        "days_late": int(result["days_late"]),
        "fine_amount": float(result["fine_amount"]),
        "fine_id": result["fine_id"],
        "reserved_for": reserved_for,
    }


def due_loans(conn, days_ahead=2):
    """Open loans that are overdue or due within days_ahead days."""
    rows = execute(conn, """
        SELECT bl.loan_id, u.user_id AS student_id, u.full_name, u.email,
               b.title, bl.due_date, DATEDIFF(bl.due_date, CURDATE()) AS days_left
          FROM book_loans bl
          JOIN users u        ON u.user_id = bl.student_id
          JOIN book_copies bc ON bc.copy_id = bl.copy_id
          JOIN books b        ON b.book_id = bc.book_id
         WHERE bl.status = 'ISSUED'
           AND bl.due_date <= DATE_ADD(CURDATE(), INTERVAL %s DAY)
         ORDER BY u.user_id, bl.due_date
    """, (days_ahead,))
    for row in rows:
        row["due_date"] = str(row["due_date"])
    return rows

def fetch_student(conn, roll_no):
    """Return the student with the books they have on loan, or None."""
    rows = execute(conn, """
        SELECT s.user_id, s.roll_no, u.full_name, u.email, u.status,
               d.name AS department, s.program, s.current_year
          FROM students s
          JOIN users u       ON u.user_id = s.user_id
          JOIN departments d ON d.department_id = s.department_id
         WHERE s.roll_no = %s
    """, (roll_no,))
    if not rows:
        return None

    student = rows[0]
    student["loans"] = execute(conn, """
        SELECT b.title, bl.due_date
          FROM book_loans bl
          JOIN book_copies bc ON bc.copy_id = bl.copy_id
          JOIN books b        ON b.book_id = bc.book_id
         WHERE bl.student_id = %s AND bl.status = 'ISSUED'
         ORDER BY bl.due_date
    """, (student["user_id"],))
    return student


def _category_id(cur, name):
    cur.execute("SELECT category_id FROM categories WHERE name = %s", (name,))
    row = cur.fetchone()
    if row is None:
        raise ValueError(f"Unknown category '{name}'.")
    return row[0]


def _set_authors(cur, book_id, authors):
    """Replace the authors of a book, adding new authors when needed."""
    cur.execute("DELETE FROM book_authors WHERE book_id = %s", (book_id,))
    for order, name in enumerate(dict.fromkeys(authors), start=1):
        cur.execute("SELECT author_id FROM authors WHERE full_name = %s LIMIT 1", (name,))
        row = cur.fetchone()
        if row:
            author_id = row[0]
        else:
            cur.execute("INSERT INTO authors (full_name) VALUES (%s)", (name,))
            author_id = cur.lastrowid
        cur.execute(
            "INSERT IGNORE INTO book_authors (book_id, author_id, author_order) VALUES (%s, %s, %s)",
            (book_id, author_id, order),
        )


def insert_book(conn, title, authors, category, list_price, isbn=None, copies=1):
    """Insert a book, its authors and its physical copies. Returns the new book_id."""
    with closing(conn.cursor()) as cur:
        try:
            cur.execute(
                "INSERT INTO books (title, isbn, category_id, list_price) VALUES (%s, %s, %s, %s)",
                (title, isbn or None, _category_id(cur, category), list_price),
            )
            # The new ID (like B015) is set by the trigger trg_books_bi
            cur.execute("SELECT @last_book_id")
            book_id = cur.fetchone()[0]
            _set_authors(cur, book_id, authors)
            for number in range(1, copies + 1):
                cur.execute(
                    "INSERT INTO book_copies (book_id, accession_no, acquired_on) VALUES (%s, %s, CURDATE())",
                    (book_id, f"{book_id}-{number:03d}"),
                )
            conn.commit()
            return book_id
        except Exception:
            conn.rollback()
            raise


def update_book(conn, book_id, title=None, authors=None, category=None,
                list_price=None, isbn=None, is_active=None):
    """Update only the fields that are not None."""
    with closing(conn.cursor()) as cur:
        try:
            changes = {"title": title, "list_price": list_price,
                       "isbn": isbn, "is_active": is_active}
            if category is not None:
                changes["category_id"] = _category_id(cur, category)
            changes = {col: val for col, val in changes.items() if val is not None}

            if changes:
                # Column names come from the dict above, never from user input
                columns = ", ".join(f"{col} = %s" for col in changes)
                cur.execute(f"UPDATE books SET {columns} WHERE book_id = %s",
                            (*changes.values(), book_id))
            if authors is not None:
                _set_authors(cur, book_id, authors)
            conn.commit()
        except Exception:
            conn.rollback()
            raise


def delete_book(conn, book_id):
    """Retire a book. Copies and loans still refer to it, so the row stays."""
    return execute(conn, "UPDATE books SET is_active = 0 WHERE book_id = %s", (book_id,))


# No password is set here, so nobody can log in with this value
NO_PASSWORD = "!"


def call_procedure(conn, name, args):
    """Run a stored procedure and return the first row of its result."""
    with closing(conn.cursor()) as cur:
        cur.callproc(name, args)
        return next(cur.stored_results()).fetchone()


def register_student(conn, full_name, email, roll_no, department_code, program,
                     admission_year, current_year, policy_name, phone=None):
    """Add a student. Returns the new student ID, like S010."""
    row = call_procedure(conn, "sp_register_student", (
        email, NO_PASSWORD, full_name, phone, roll_no, department_code,
        program, admission_year, current_year, policy_name,
    ))
    return row[0]


def register_librarian(conn, full_name, email, employee_code, designation,
                       joined_on, phone=None):
    """Add a librarian. Returns the new librarian ID, like L004."""
    row = call_procedure(conn, "sp_register_librarian", (
        email, NO_PASSWORD, full_name, phone, employee_code, designation,
        False, joined_on,      # False = cannot waive fines
    ))
    return row[0]

if __name__ == "__main__":
    with closing(connect()) as conn:
        for book in get_all_books(conn):
            print(book)

