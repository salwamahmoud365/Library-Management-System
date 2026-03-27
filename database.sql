-- ============================================
-- Library Management System Database Schema
-- Database 2 Project
-- ============================================

DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db;
USE library_db;

-- ============================================
-- TABLES
-- ============================================

-- Users table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'librarian', 'student') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories table
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Books table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    category_id INT NOT NULL,
    isbn VARCHAR(50) UNIQUE,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- Students table
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL UNIQUE,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(200) NOT NULL,
    phone VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Borrow table
CREATE TABLE borrow (
    borrow_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    fine_amount DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE RESTRICT,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT
);

-- ============================================
-- INDEXES (Database 2 Requirement)
-- ============================================

-- Foreign Key Indexes
CREATE INDEX idx_borrow_student ON borrow(student_id);
CREATE INDEX idx_borrow_book ON borrow(book_id);
CREATE INDEX idx_books_category ON books(category_id);

-- Search Optimization Indexes
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_author ON books(author);
CREATE UNIQUE INDEX idx_users_username ON users(username);
CREATE INDEX idx_students_user ON students(user_id);
CREATE INDEX idx_borrow_due_date ON borrow(due_date);
CREATE INDEX idx_borrow_return_date ON borrow(return_date);

-- ============================================
-- STORED FUNCTIONS
-- ============================================

DELIMITER $$

CREATE FUNCTION calculate_fine(due_date DATE, returned_date DATE)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE days_late INT;
    DECLARE fine DECIMAL(10,2);
    
    IF returned_date IS NULL THEN
        SET returned_date = CURDATE();
    END IF;
    
    SET days_late = DATEDIFF(returned_date, due_date);
    
    IF days_late > 0 THEN
        SET fine = days_late * 1.5;
    ELSE
        SET fine = 0.00;
    END IF;
    
    RETURN fine;
END$$

DELIMITER ;

-- ============================================
-- STORED PROCEDURES
-- ============================================

-- Issue Book Procedure
DELIMITER $$

CREATE PROCEDURE issue_book(
    IN p_student_id INT,
    IN p_book_id INT
)
BEGIN
    DECLARE v_available INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Check available copies
    SELECT available_copies INTO v_available
    FROM books
    WHERE book_id = p_book_id;
    
    IF v_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No copies available for this book.';
    END IF;
    
    -- Update available copies
    UPDATE books 
    SET available_copies = available_copies - 1
    WHERE book_id = p_book_id;
    
    -- Insert borrow record
    INSERT INTO borrow(student_id, book_id, borrow_date, due_date)
    VALUES (p_student_id, p_book_id, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY));
    
    COMMIT;
END$$

DELIMITER ;

-- Return Book Procedure
DELIMITER $$

CREATE PROCEDURE return_book(
    IN p_borrow_id INT
)
BEGIN
    DECLARE v_book_id INT;
    DECLARE v_due_date DATE;
    DECLARE v_fine DECIMAL(10,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get book_id and due_date
    SELECT book_id, due_date INTO v_book_id, v_due_date
    FROM borrow
    WHERE borrow_id = p_borrow_id AND return_date IS NULL;
    
    IF v_book_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Borrow record not found or already returned.';
    END IF;
    
    -- Calculate fine
    SET v_fine = calculate_fine(v_due_date, CURDATE());
    
    -- Update borrow record
    UPDATE borrow
    SET return_date = CURDATE(),
        fine_amount = v_fine
    WHERE borrow_id = p_borrow_id;
    
    -- Update available copies
    UPDATE books 
    SET available_copies = available_copies + 1
    WHERE book_id = v_book_id;
    
    COMMIT;
END$$

DELIMITER ;

-- ============================================
-- TRIGGERS
-- ============================================

-- Prevent negative stock trigger
DELIMITER $$

CREATE TRIGGER prevent_negative_stock
BEFORE UPDATE ON books
FOR EACH ROW
BEGIN
    IF NEW.available_copies < 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Available copies cannot be negative.';
    END IF;
    
    IF NEW.available_copies > NEW.total_copies THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Available copies cannot exceed total copies.';
    END IF;
END$$

DELIMITER ;

-- Auto-update available_copies when total_copies changes
DELIMITER $$

CREATE TRIGGER update_available_on_total_change
BEFORE UPDATE ON books
FOR EACH ROW
BEGIN
    IF NEW.total_copies < OLD.total_copies THEN
        SET NEW.available_copies = LEAST(NEW.available_copies, NEW.total_copies);
    END IF;
END$$

DELIMITER ;

-- ============================================
-- VIEWS
-- ============================================

-- Available Books View
CREATE VIEW view_available_books AS
SELECT 
    b.book_id,
    b.title,
    b.author,
    c.name AS category,
    b.isbn,
    b.available_copies,
    b.total_copies
FROM books b
JOIN categories c ON b.category_id = c.category_id
WHERE b.available_copies > 0
ORDER BY b.title;

-- Student Borrow History View
CREATE VIEW student_borrow_history AS
SELECT 
    bo.borrow_id,
    s.student_id,
    s.full_name,
    b.book_id,
    b.title AS book_title,
    b.author,
    bo.borrow_date,
    bo.due_date,
    bo.return_date,
    bo.fine_amount,
    CASE 
        WHEN bo.return_date IS NULL AND bo.due_date < CURDATE() THEN 'Overdue'
        WHEN bo.return_date IS NULL THEN 'Borrowed'
        ELSE 'Returned'
    END AS status
FROM borrow bo
JOIN books b ON bo.book_id = b.book_id
JOIN students s ON bo.student_id = s.student_id
ORDER BY bo.borrow_date DESC;

-- Overdue Books View
CREATE VIEW view_overdue_books AS
SELECT 
    bo.borrow_id,
    s.full_name,
    s.email,
    b.title,
    bo.borrow_date,
    bo.due_date,
    DATEDIFF(CURDATE(), bo.due_date) AS days_overdue,
    calculate_fine(bo.due_date, NULL) AS calculated_fine
FROM borrow bo
JOIN students s ON bo.student_id = s.student_id
JOIN books b ON bo.book_id = b.book_id
WHERE bo.return_date IS NULL 
AND bo.due_date < CURDATE()
ORDER BY bo.due_date ASC;

-- ============================================
-- SAMPLE DATA
-- ============================================

-- Insert admin user (password: admin123)
INSERT INTO users (username, password, role) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin');

-- Insert categories
INSERT INTO categories (name) VALUES
('Fiction'),
('Non-Fiction'),
('Science'),
('History'),
('Technology'),
('Literature'),
('Mathematics'),
('Philosophy');

-- Insert sample books
INSERT INTO books (title, author, category_id, isbn, total_copies, available_copies) VALUES
('Introduction to Database Systems', 'C.J. Date', 5, '978-0133970777', 5, 5),
('The Great Gatsby', 'F. Scott Fitzgerald', 6, '978-0743273565', 3, 3),
('A Brief History of Time', 'Stephen Hawking', 3, '978-0553380163', 4, 4),
('1984', 'George Orwell', 1, '978-0451524935', 6, 6),
('Clean Code', 'Robert C. Martin', 5, '978-0132350884', 3, 3),
('Sapiens', 'Yuval Noah Harari', 4, '978-0062316097', 5, 5),
('Calculus: Early Transcendentals', 'James Stewart', 7, '978-1285741550', 4, 4),
('The Republic', 'Plato', 8, '978-0486411217', 2, 2);

-- ============================================
-- DATABASE PRIVILEGES (Example)
-- ============================================

-- Note: Run these commands separately with appropriate user credentials
-- GRANT SELECT, INSERT, UPDATE ON library_db.* TO 'librarian'@'localhost';
-- GRANT ALL PRIVILEGES ON library_db.* TO 'admin'@'localhost';
-- FLUSH PRIVILEGES;

