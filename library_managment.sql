-- library_management.sql
-- Complete database schema for a simple Library Management System (MySQL)
-- Chosen assignment: Question 1 (database design & implementation)

CREATE DATABASE IF NOT EXISTS library_db
  CHARACTER SET = 'utf8mb4'
  COLLATE = 'utf8mb4_unicode_ci';
USE library_db;

-- Authors (many-to-many with Books via book_authors)
CREATE TABLE IF NOT EXISTS authors (
  author_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(255) NOT NULL,
  bio TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Categories for books
CREATE TABLE IF NOT EXISTS categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

-- Books
CREATE TABLE IF NOT EXISTS books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  isbn VARCHAR(20) UNIQUE,                       -- optional but often unique
  publisher VARCHAR(255),
  pub_year SMALLINT,
  category_id INT,
  copies_total INT NOT NULL DEFAULT 1 CHECK (copies_total >= 0),
  copies_available INT NOT NULL DEFAULT 1 CHECK (copies_available >= 0),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_books_category FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Bridge table for Books <-> Authors (many-to-many)
CREATE TABLE IF NOT EXISTS book_authors (
  book_id INT NOT NULL,
  author_id INT NOT NULL,
  author_order SMALLINT DEFAULT 1, -- optional: order of authorship
  PRIMARY KEY (book_id, author_id),
  CONSTRAINT fk_ba_book FOREIGN KEY (book_id)
    REFERENCES books(book_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_ba_author FOREIGN KEY (author_id)
    REFERENCES authors(author_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Library members (customers/patrons)
CREATE TABLE IF NOT EXISTS members (
  member_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30),
  address VARCHAR(500),
  joined_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Loans (one-to-many: member -> loans ; book -> loans)
CREATE TABLE IF NOT EXISTS loans (
  loan_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  member_id INT NOT NULL,
  loan_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  due_date DATE NOT NULL,
  return_date DATE,
  status ENUM('on_loan','returned','lost') NOT NULL DEFAULT 'on_loan',
  notes VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_loans_book FOREIGN KEY (book_id)
    REFERENCES books(book_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT fk_loans_member FOREIGN KEY (member_id)
    REFERENCES members(member_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT chk_due_after_loan CHECK (due_date >= loan_date),
  CONSTRAINT chk_return_after_loan CHECK (return_date IS NULL OR return_date >= loan_date)
) ENGINE=InnoDB;

-- Optional: Reservations (members can reserve books)
CREATE TABLE IF NOT EXISTS reservations (
  reservation_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  member_id INT NOT NULL,
  reserved_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('active','fulfilled','cancelled') NOT NULL DEFAULT 'active',
  CONSTRAINT fk_res_book FOREIGN KEY (book_id)
    REFERENCES books(book_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_res_member FOREIGN KEY (member_id)
    REFERENCES members(member_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Indexes to improve lookup performance
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_book ON loans(book_id);

-- Example data insertion (optional - uncomment to seed a few rows)
-- INSERT INTO categories (name, description) VALUES ('Fiction','Fictional works'), ('Non-Fiction','Non-fictional works'), ('Science','Science & Tech');
-- INSERT INTO authors (full_name) VALUES ('George Orwell'), ('Jane Austen');
-- INSERT INTO books (title, isbn, publisher, pub_year, category_id, copies_total, copies_available)
--   VALUES ('1984','9780451524935','Secker & Warburg',1949,1,3,3);
-- INSERT INTO book_authors (book_id, author_id) VALUES (1,1);
-- INSERT INTO members (first_name, last_name, email) VALUES ('John','Doe','john.doe@example.com');

-- End of schema
