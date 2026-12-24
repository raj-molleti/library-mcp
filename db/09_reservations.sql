USE library;

CREATE TABLE IF NOT EXISTS book_reservations (
  reservation_id  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  book_id         VARCHAR(10)  NOT NULL,
  student_id      VARCHAR(10)  NOT NULL,
  status          ENUM('WAITING','READY','FULFILLED','CANCELLED','EXPIRED') NOT NULL DEFAULT 'WAITING',
  reserved_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  copy_id         INT UNSIGNED NULL COMMENT 'Copy kept aside while the reservation is READY',
  ready_on        DATE         NULL,
  hold_until      DATE         NULL COMMENT 'Last day the student can collect the copy',
  closed_at       DATETIME     NULL,
  -- One open reservation per student per book (UNIQUE ignores NULLs)
  open_key        VARCHAR(21) GENERATED ALWAYS AS
                    (IF(status IN ('WAITING','READY'), CONCAT(book_id, ':', student_id), NULL)) STORED,
  -- A copy can be kept aside for only one reservation at a time
  held_copy_id    INT UNSIGNED GENERATED ALWAYS AS (IF(status = 'READY', copy_id, NULL)) STORED,
  PRIMARY KEY (reservation_id),
  UNIQUE KEY uq_reservations_open (open_key),
  UNIQUE KEY uq_reservations_held_copy (held_copy_id),
  KEY ix_reservations_queue (book_id, status, reservation_id),
  KEY ix_reservations_student (student_id, status),
  CONSTRAINT fk_reservations_book    FOREIGN KEY (book_id)    REFERENCES books (book_id),
  CONSTRAINT fk_reservations_student FOREIGN KEY (student_id) REFERENCES students (user_id),
  CONSTRAINT fk_reservations_copy    FOREIGN KEY (copy_id)    REFERENCES book_copies (copy_id),
  CONSTRAINT ck_reservations_ready   CHECK (status <> 'READY' OR (copy_id IS NOT NULL AND hold_until IS NOT NULL))
) ENGINE=InnoDB COMMENT='Reservation queue per book';