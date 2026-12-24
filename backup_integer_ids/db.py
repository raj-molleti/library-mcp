from contextlib import closing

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
            book_id = cur.lastrowid
            _set_authors(cur, book_id, authors)
            for number in range(1, copies + 1):
                cur.execute(
                    "INSERT INTO book_copies (book_id, accession_no, acquired_on) VALUES (%s, %s, CURDATE())",
                    (book_id, f"BK{book_id:06d}-{number:03d}"),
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


if __name__ == "__main__":
    with closing(connect()) as conn:
        for book in get_all_books(conn):
            print(book)

