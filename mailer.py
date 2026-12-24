import logging
import os
import smtplib
from email.message import EmailMessage


def email_configured():
    """True when the SMTP settings are in .env."""
    return all(os.getenv(name) for name in ("SMTP_HOST", "SMTP_FROM"))


def send_emails(messages):
    """Send (to, subject, body) messages over one SMTP connection.

    Returns the list of addresses that could not be sent to.
    """
    failed = []
    port = int(os.getenv("SMTP_PORT", "587"))
    with smtplib.SMTP(os.environ["SMTP_HOST"], port, timeout=30) as smtp:
        smtp.starttls()
        if os.getenv("SMTP_USERNAME"):
            smtp.login(os.environ["SMTP_USERNAME"], os.environ["SMTP_PASSWORD"])
        for to, subject, body in messages:
            msg = EmailMessage()
            msg["From"] = os.environ["SMTP_FROM"]
            msg["To"] = to
            msg["Subject"] = subject
            msg.set_content(body)
            try:
                smtp.send_message(msg)
            except smtplib.SMTPException:
                logging.exception("Could not send email to %s", to)
                failed.append(to)
    return failed