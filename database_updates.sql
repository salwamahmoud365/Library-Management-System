-- ============================================
-- Library Management System - Additional Features
-- Database Updates
-- ============================================

USE library_db;

-- ============================================
-- ADD IMAGE COLUMN TO BOOKS
-- ============================================
ALTER TABLE books ADD COLUMN image VARCHAR(255) DEFAULT NULL AFTER isbn;

-- ============================================
-- NEW TABLES
-- ============================================

-- User Settings (for dark mode, preferences)
CREATE TABLE user_settings (
    setting_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL UNIQUE,
    dark_mode BOOLEAN DEFAULT FALSE,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Book Requests (students request books from librarian)
CREATE TABLE book_requests (
    request_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    book_id INT NOT NULL,
    request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected', 'completed') DEFAULT 'pending',
    librarian_id INT NULL,
    response_date TIMESTAMP NULL,
    notes TEXT NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (librarian_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- Book Reservations (queue system)
CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('waiting', 'ready', 'expired', 'cancelled') DEFAULT 'waiting',
    notified_at TIMESTAMP NULL,
    expires_at TIMESTAMP NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    INDEX idx_reservation_status (status),
    INDEX idx_reservation_book (book_id)
);

-- Book Comments
CREATE TABLE book_comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    parent_comment_id INT NULL,
    comment_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (parent_comment_id) REFERENCES book_comments(comment_id) ON DELETE CASCADE
);

-- Book Ratings
CREATE TABLE book_ratings (
    rating_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_book_rating (book_id, user_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Borrowing Rules
CREATE TABLE borrowing_rules (
    rule_id INT PRIMARY KEY AUTO_INCREMENT,
    rule_name VARCHAR(100) NOT NULL,
    rule_type ENUM('max_books', 'category_limit', 'overdue_restriction') NOT NULL,
    rule_value INT NOT NULL,
    category_id INT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX idx_book_requests_student ON book_requests(student_id);
CREATE INDEX idx_book_requests_book ON book_requests(book_id);
CREATE INDEX idx_book_requests_status ON book_requests(status);
CREATE INDEX idx_book_comments_book ON book_comments(book_id);
CREATE INDEX idx_book_comments_parent ON book_comments(parent_comment_id);
CREATE INDEX idx_book_ratings_book ON book_ratings(book_id);
CREATE INDEX idx_reservations_student ON reservations(student_id);

-- ============================================
-- STORED PROCEDURES
-- ============================================

-- Check if student can borrow more books
DELIMITER $$

CREATE PROCEDURE check_borrowing_eligibility(
    IN p_student_id INT,
    IN p_book_id INT,
    OUT p_can_borrow BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_max_books INT DEFAULT 3;
    DECLARE v_current_borrowed INT;
    DECLARE v_category_id INT;
    DECLARE v_category_borrowed INT;
    DECLARE v_has_overdue BOOLEAN DEFAULT FALSE;
    DECLARE v_category_limit INT;
    
    -- Get max books rule
    SELECT rule_value INTO v_max_books
    FROM borrowing_rules
    WHERE rule_type = 'max_books' AND is_active = TRUE
    LIMIT 1;
    
    -- Count current borrowed books
    SELECT COUNT(*) INTO v_current_borrowed
    FROM borrow
    WHERE student_id = p_student_id AND return_date IS NULL;
    
    -- Check if exceeds max books
    IF v_current_borrowed >= v_max_books THEN
        SET p_can_borrow = FALSE;
        SET p_message = CONCAT('Maximum ', v_max_books, ' books allowed. You have ', v_current_borrowed, ' books borrowed.');
    ELSE
        -- Get book category
        SELECT category_id INTO v_category_id
        FROM books
        WHERE book_id = p_book_id;
        
        -- Check category limit
        SELECT rule_value INTO v_category_limit
        FROM borrowing_rules
        WHERE rule_type = 'category_limit' 
        AND category_id = v_category_id 
        AND is_active = TRUE
        LIMIT 1;
        
        IF v_category_limit IS NOT NULL THEN
            SELECT COUNT(*) INTO v_category_borrowed
            FROM borrow bo
            JOIN books b ON bo.book_id = b.book_id
            WHERE bo.student_id = p_student_id 
            AND bo.return_date IS NULL
            AND b.category_id = v_category_id;
            
            IF v_category_borrowed >= v_category_limit THEN
                SET p_can_borrow = FALSE;
                SET p_message = CONCAT('Category limit reached. You can only borrow ', v_category_limit, ' book(s) from this category.');
            END IF;
        END IF;
        
        -- Check for overdue books restriction
        IF NOT v_has_overdue THEN
            SELECT COUNT(*) INTO v_has_overdue
            FROM borrow
            WHERE student_id = p_student_id 
            AND return_date IS NULL 
            AND due_date < CURDATE();
            
            IF v_has_overdue THEN
                SELECT rule_value INTO v_category_limit
                FROM borrowing_rules
                WHERE rule_type = 'overdue_restriction' AND is_active = TRUE
                LIMIT 1;
                
                IF v_category_limit = 1 THEN
                    SET p_can_borrow = FALSE;
                    SET p_message = 'You have overdue books. Please return them before borrowing new books.';
                END IF;
            END IF;
        END IF;
        
        -- If no restrictions, allow borrowing
        IF p_can_borrow IS NULL THEN
            SET p_can_borrow = TRUE;
            SET p_message = 'Eligible to borrow';
        END IF;
    END IF;
END$$

DELIMITER ;

-- Auto-notify next in reservation queue
DELIMITER $$

CREATE PROCEDURE notify_next_reservation(
    IN p_book_id INT
)
BEGIN
    DECLARE v_reservation_id INT;
    DECLARE v_student_id INT;
    
    -- Get first waiting reservation
    SELECT reservation_id, student_id INTO v_reservation_id, v_student_id
    FROM reservations
    WHERE book_id = p_book_id 
    AND status = 'waiting'
    ORDER BY reservation_date ASC
    LIMIT 1;
    
    IF v_reservation_id IS NOT NULL THEN
        -- Update reservation status
        UPDATE reservations
        SET status = 'ready',
            notified_at = NOW(),
            expires_at = DATE_ADD(NOW(), INTERVAL 3 DAY)
        WHERE reservation_id = v_reservation_id;
    END IF;
END$$

DELIMITER ;

-- ============================================
-- TRIGGERS
-- ============================================

-- Auto-notify when book is returned and available
DELIMITER $$

CREATE TRIGGER notify_reservation_on_return
AFTER UPDATE ON borrow
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
        -- Check if book is now available
        IF (SELECT available_copies FROM books WHERE book_id = NEW.book_id) > 0 THEN
            CALL notify_next_reservation(NEW.book_id);
        END IF;
    END IF;
END$$

DELIMITER ;

-- Auto-notify when book becomes available
DELIMITER $$

CREATE TRIGGER notify_reservation_on_availability
AFTER UPDATE ON books
FOR EACH ROW
BEGIN
    IF NEW.available_copies > 0 AND OLD.available_copies = 0 THEN
        CALL notify_next_reservation(NEW.book_id);
    END IF;
END$$

DELIMITER ;

-- ============================================
-- VIEWS
-- ============================================

-- Book with average rating
CREATE VIEW view_books_with_ratings AS
SELECT 
    b.*,
    c.name AS category_name,
    COALESCE(AVG(br.rating), 0) AS average_rating,
    COUNT(br.rating_id) AS rating_count
FROM books b
LEFT JOIN categories c ON b.category_id = c.category_id
LEFT JOIN book_ratings br ON b.book_id = br.book_id
GROUP BY b.book_id;

-- Active reservations view
CREATE VIEW view_active_reservations AS
SELECT 
    r.*,
    s.full_name AS student_name,
    s.email AS student_email,
    b.title AS book_title,
    b.author AS book_author
FROM reservations r
JOIN students s ON r.student_id = s.student_id
JOIN books b ON r.book_id = b.book_id
WHERE r.status IN ('waiting', 'ready')
ORDER BY r.reservation_date ASC;

-- ============================================
-- DEFAULT BORROWING RULES
-- ============================================

INSERT INTO borrowing_rules (rule_name, rule_type, rule_value, is_active) VALUES
('Maximum Books Per Student', 'max_books', 3, TRUE),
('Overdue Restriction', 'overdue_restriction', 1, TRUE);

-- ============================================
-- DEFAULT USER SETTINGS (for existing users)
-- ============================================

INSERT INTO user_settings (user_id, dark_mode, notifications_enabled)
SELECT user_id, FALSE, TRUE FROM users
ON DUPLICATE KEY UPDATE user_id = user_id;

