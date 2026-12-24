from contextlib import closing
from mcp.server.mcpserver import MCPServer
from datetime import date
from dotenv import load_dotenv
import mysql.connector
import logging
import smtplib

from db import (connect, fetch_student, get_book_by_title, get_all_books, insert_book, issue_book,
    update_book, get_book, get_availability, register_student, register_librarian,
    reserve_book, cancel_reservation, process_return, due_loans)
from mailer import email_configured, send_emails

mcp = MCPServer("library-mcp-server")


@mcp.tool(name="search_books", description="Searches the active books by title or author")
def search_books(query: str, category: str = "") -> list[dict]:
    """Searches the active books by title or author.

    Args:
        query (str): Search keyword (title/author)
        category (str): Optional category filter

    Returns:
        list[dict]: list of books
    """
    try:
        with closing(connect()) as conn:
            results = get_book_by_title(conn, query.strip(), category.strip())
    except mysql.connector.Error:
        logging.exception("Error searching books")
        return [{"message": "Could not search books. Check that MySQL is running."}]

    return results or [{"message": "No book found"}]


@mcp.tool(
    name="check_availability",
    description="Lists how many copies of each book are available, issued or unavailable. "
                "Call it without arguments to list every active book.",
)
def check_availability(query: str = "", category: str = "", only_available: bool = False) -> list[dict]:
    """Lists the availability of active books.

    Args:
        query (str): Optional keyword (title/author)
        category (str): Optional category filter
        only_available (bool): True to list only books with a copy available now

    Returns:
        list[dict]: list of books with their copy counts
    """
    try:
        with closing(connect()) as conn:
            results = get_availability(conn, query.strip(), category.strip(), only_available)
    except mysql.connector.Error:
        logging.exception("Error checking availability")
        return [{"message": "Could not check availability. Check that MySQL is running."}]

    return results or [{"message": "No book found"}]


@mcp.tool(name="create_book", description="Creates a new book in the database")
def create_book(
    title: str,
    authors: list[str],
    category: str,
    list_price: float,
    isbn: str | None = None,
    copies: int = 1,
) -> dict:
    """Creates a book with its authors and copies. The category must already exist."""
    if list_price < 0 or copies < 0:
        return {"success": False, "message": "list_price and copies cannot be negative."}
    try:
        with closing(connect()) as conn:
            book_id = insert_book(conn, title, authors, category, list_price, isbn, copies)
    except ValueError as err:
        return {"success": False, "message": str(err)}
    except mysql.connector.IntegrityError:
        logging.exception("Error creating book")
        return {"success": False, "message": "Could not create book. The ISBN may already exist."}
    except mysql.connector.Error:
        logging.exception("Error creating book")
        return {"success": False, "message": "Could not create book. Check that MySQL is running."}

    return {"success": True, "book_id": book_id, "message": f"Book '{title}' created successfully."}


@mcp.tool(name="update_book", description="Updates an existing book in the database")
def update_book_tool(
    book_id: str,
    title: str | None = None,
    authors: list[str] | None = None,
    category: str | None = None,
    list_price: float | None = None,
    isbn: str | None = None,
    is_active: bool | None = None,
) -> dict:
    """Update an existing book by ID. Only pass the fields that should change."""
    if list_price is not None and list_price < 0:
        return {"success": False, "message": "list_price cannot be negative."}
    try:
        with closing(connect()) as conn:
            if get_book(conn, book_id) is None:
                return {"success": False, "message": f"Book with ID {book_id} not found."}
            update_book(conn, book_id, title, authors, category, list_price, isbn, is_active)
    except ValueError as err:
        return {"success": False, "message": str(err)}
    except mysql.connector.Error:
        logging.exception("Error updating book with ID %s", book_id)
        return {"success": False, "message": "Could not update book."}

    return {"success": True, "message": f"Book with ID {book_id} updated successfully."}


@mcp.tool(name="issue_book", description="Issues a book copy to a student")
def issue_book_tool( book_id: str, student_id: str, librarian_id: str) -> dict:
    """Issues  an available copy of a book ito a student.
    Args:
        book_id (str): ID of the book to issue
        student_id (str): ID of the student to whom the book is issued
        librarian_id (str): ID of the librarian issuing the book, like L001
    """
    try:
        with closing(connect()) as conn:
            loan = issue_book(conn, book_id, student_id, librarian_id)
    except ValueError as err:
        return {"success": False, "message": str(err)}
    except mysql.connector.IntegrityError:
        logging.exception("Error issuing book with ID %s to student %s", book_id, student_id)
        return {"success": False, "message": "Could not issue book. Check that the student and librarian IDs are valid."}
    except mysql.connector.Error as err:
        if err.sqlstate == "45000":      # a library rule refused the loan
            return {"success": False, "message": err.msg}
        logging.exception("Error issuing book with ID %s to student %s", book_id, student_id)
        return {"success": False, "message": "Could not issue book. Check that MySQL is running."}

    return {
        "success": True,
        "loan_id": loan["loan_id"],
        "due_date": loan["due_date"],
        "message": f"Book with ID {book_id} issued to student {student_id} successfully.",
    }
  

def db_error_reply(err, action, duplicate_message=None):
    """Turn a database error into a reply for the user."""
    if err.sqlstate == "45000":                         # a library rule said no
        message = err.msg
    elif err.errno == 1062 and duplicate_message:       # duplicate unique value
        message = duplicate_message
    elif err.errno == 1452:                             # foreign key not found
        message = "The book, student or librarian ID does not exist."
    else:
        logging.error("Could not %s: %s", action, err)
        message = f"Could not {action}. Check the server log."
    return {"success": False, "message": message}


@mcp.tool(name="reserve_book", description="Reserves a book that has no copy on the shelf")
def reserve_book_tool(book_id: str, student_id: str) -> dict:
    """Puts a student in the queue for a book. When a copy is returned it is
    kept aside for the first student in the queue.

    Args:
        book_id (str): Book ID, like B004
        student_id (str): Student ID, like S001
    """
    try:
        with closing(connect()) as conn:
            reservation = reserve_book(conn, book_id, student_id)
    except ValueError as err:
        return {"success": False, "message": str(err)}
    except mysql.connector.Error as err:
        return db_error_reply(err, "reserve the book",
                              f"Student {student_id} has already reserved book {book_id}.")

    return {"success": True, **reservation,
            "message": f"Reserved. Position {reservation['queue_position']} in the queue."}


@mcp.tool(name="cancel_reservation", description="Cancels a student's reservation")
def cancel_reservation_tool(reservation_id: int, student_id: str) -> dict:
    """Cancels an open reservation. A copy kept aside goes to the next student.

    Args:
        reservation_id (int): Reservation number from reserve_book
        student_id (str): Student who made the reservation, like S001
    """
    try:
        with closing(connect()) as conn:
            result = cancel_reservation(conn, reservation_id, student_id)
    except ValueError as err:
        return {"success": False, "message": str(err)}
    except mysql.connector.Error as err:
        return db_error_reply(err, "cancel the reservation")

    return {"success": True, **result, "message": f"Reservation {reservation_id} cancelled."}


@mcp.tool(name="process_return", description="Records the return of a borrowed book")
def process_return_tool(loan_id: int, librarian_id: str, return_date: date | None = None) -> dict:
    """Closes a loan, adds a fine if it is late, and keeps the copy for the next reservation.

    Args:
        loan_id (int): Loan number from issue_book
        librarian_id (str): Librarian receiving the book, like L001
        return_date (date): YYYY-MM-DD if the book came back on an earlier day. Defaults to today.
    """
    try:
        with closing(connect()) as conn:
            result = process_return(conn, loan_id, librarian_id, return_date)
    except mysql.connector.Error as err:
        return db_error_reply(err, "process the return")

    message = f"'{result['title']}' returned."
    if result["fine_amount"] > 0:
        message += f" {result['days_late']} days late: fine of {result['fine_amount']:.2f}."
    if result["reserved_for"]:
        message += (f" Keep it aside for student {result['reserved_for']['student_id']}"
                    f" until {result['reserved_for']['hold_until']}.")
    return {"success": True, **result, "message": message}


@mcp.tool(
    name="send_return_reminders",
    description="Builds return reminders for overdue loans and loans due soon. "
                "Emails are sent only when send is true.",
)
def send_return_reminders(days_ahead: int = 2, send: bool = False) -> dict:
    """One reminder per student, listing their overdue books and books due soon.

    Args:
        days_ahead (int): Include loans due within this many days
        send (bool): False shows the reminders only. True emails them.
    """
    if days_ahead < 0:
        return {"success": False, "message": "days_ahead cannot be negative."}
    try:
        with closing(connect()) as conn:
            loans = due_loans(conn, days_ahead)
    except mysql.connector.Error as err:
        return db_error_reply(err, "find due loans")

    # Group the loans by student, so each student gets one email
    reminders = {}
    for loan in loans:
        reminder = reminders.setdefault(loan["student_id"], {
            "student_id": loan["student_id"], "name": loan["full_name"],
            "email": loan["email"], "books": [],
        })
        if loan["days_left"] < 0:
            when = f"was due on {loan['due_date']} ({-loan['days_left']} days overdue)"
        elif loan["days_left"] == 0:
            when = "is due today"
        else:
            when = f"is due on {loan['due_date']}"
        reminder["books"].append(f"{loan['title']} {when}")
    reminders = list(reminders.values())

    messages = [
        (r["email"], "Library books due for return",
         f"Dear {r['name']},\n\nPlease return these books to the library:\n- "
         + "\n- ".join(r["books"]) + "\n\nLate returns are fined per day.\n\nCollege Library")
        for r in reminders
    ]

    if not send:
        return {"success": True, "sent": False, "count": len(reminders), "reminders": reminders,
                "message": "Preview only. Call again with send=true to email these students."}
    if not messages:
        return {"success": True, "sent": True, "count": 0, "message": "No reminders to send."}
    if not email_configured():
        return {"success": False, "message": "Email is not set up. Add SMTP_HOST and SMTP_FROM to .env."}

    try:
        failed = send_emails(messages)
    except (OSError, smtplib.SMTPException):
        logging.exception("Could not connect to the email server")
        return {"success": False, "message": "Could not connect to the email server. Check the SMTP settings."}

    return {"success": not failed, "sent": True, "count": len(messages) - len(failed),
            "failed": failed, "message": f"Sent {len(messages) - len(failed)} of {len(messages)} reminders."}

@mcp.resource("library://full_catalog")
def get_full_catalog() -> str:
    """Returns full catalog of books from the database"""
    try:
        with closing(connect()) as conn:
            books = get_all_books(conn)
    except mysql.connector.Error:
        logging.exception("Error fetching catalog")
        return "Could not fetch catalog. Check that MySQL is running."

    if not books:
        return "No books found in the catalog."

    lines = ["-----Library Catalog-----"]

    for book in books:
        if not book["is_active"]:
            status = "RETIRED"
        elif book["available_copies"] == 0:
            status = "NOT AVAILABLE"
        else:
            status = f"AVAILABLE ({book['available_copies']})"
        lines.append(f"{book['book_id']}: {book['title']} by {book['authors']} [{book['category']}] - {status}")
    return "\n".join(lines)


@mcp.resource("library://student_profile/{roll_no}")
def get_student_profile(roll_no: str) -> str:
    """
    Student profile resource
    """
    try:
        with closing(connect()) as conn:
            student = fetch_student(conn, roll_no)
    except mysql.connector.Error:
        logging.exception("Error fetching student %s", roll_no)
        return "Could not fetch the student profile. Check that MySQL is running."

    if not student:
        return f"No student found with roll number {roll_no}"

    loans = ", ".join(f"{loan['title']} (due {loan['due_date']})" for loan in student["loans"])
    lines = [
        "---- Student Profile ---",
        f"Roll No: {student['roll_no']}",
        f"Name: {student['full_name']}",
        f"Email: {student['email']}",
        f"Department: {student['department']}",
        f"Program: {student['program']}",
        f"Year: {student['current_year']}",
        f"Books Borrowed: {loans or 'None'}",
        f"Status: {student['status']}",
    ]
    return "\n".join(lines)

@mcp.prompt(name="return_due_today", description="Return all books due toay")
def return_due_today() -> str:
    """Return all  books due today.
    """
    return (
        f"Today is {date.today()}. \n"
        "From Loans, identify: \n"
        " 1.Due today = due_date == today \n"
        " 2.Overdue = due_date < today \n"
        " 3.Due this week = due_date > today and due_date < today + 7 days \n"
        "Format the output as a prompt for the librarian."
    )


def main():
    #Initialize and run the server
    mcp.run(transport="streamable-http")

if __name__ == '__main__':
    main()