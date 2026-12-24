from contextlib import closing
from mcp.server.mcpserver import MCPServer
from datetime import date
from dotenv import load_dotenv
import mysql.connector
import logging

from db import connect, fetch_student, get_book_by_title, get_all_books, insert_book, update_book, get_book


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
    book_id: int,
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