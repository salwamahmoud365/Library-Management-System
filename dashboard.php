<?php
/**
 * Dashboard Page
 * Shows different content based on user role
 */

require_once 'config/config.php';
requireLogin();

$page_title = 'Dashboard';
require_once 'includes/header.php';

$conn = getDBConnection();

// Get statistics based on role
if (hasRole('admin')) {
    // Admin statistics
    $stats = [
        'total_books' => $conn->query("SELECT COUNT(*) FROM books")->fetchColumn(),
        'total_students' => $conn->query("SELECT COUNT(*) FROM students")->fetchColumn(),
        'total_borrowed' => $conn->query("SELECT COUNT(*) FROM borrow WHERE return_date IS NULL")->fetchColumn(),
        'overdue_books' => $conn->query("SELECT COUNT(*) FROM borrow WHERE return_date IS NULL AND due_date < CURDATE()")->fetchColumn(),
        'total_librarians' => $conn->query("SELECT COUNT(*) FROM users WHERE role = 'librarian'")->fetchColumn()
    ];
} elseif (hasRole('librarian')) {
    // Librarian statistics
    $stats = [
        'books_available' => $conn->query("SELECT COUNT(*) FROM books WHERE available_copies > 0")->fetchColumn(),
        'borrowed_today' => $conn->query("SELECT COUNT(*) FROM borrow WHERE borrow_date = CURDATE()")->fetchColumn(),
        'total_students' => $conn->query("SELECT COUNT(*) FROM students")->fetchColumn(),
        'pending_returns' => $conn->query("SELECT COUNT(*) FROM borrow WHERE return_date IS NULL AND due_date < CURDATE()")->fetchColumn()
    ];
} else {
    // Student statistics
    $stmt = $conn->prepare("SELECT student_id FROM students WHERE user_id = ?");
    $stmt->execute([$_SESSION['user_id']]);
    $student = $stmt->fetch();
    
    if ($student) {
        $sid = $student['student_id'];
        $stmt = $conn->prepare("SELECT COUNT(*) FROM borrow WHERE student_id = ? AND return_date IS NULL");
        $stmt->execute([$sid]);
        $books_borrowed = $stmt->fetchColumn();
        
        $stmt = $conn->prepare("SELECT COUNT(*) FROM borrow WHERE student_id = ? AND return_date IS NULL AND due_date < CURDATE()");
        $stmt->execute([$sid]);
        $books_overdue = $stmt->fetchColumn();
        
        $stats = [
            'books_borrowed' => $books_borrowed,
            'books_overdue' => $books_overdue,
            'books_available' => $conn->query("SELECT COUNT(*) FROM books WHERE available_copies > 0")->fetchColumn()
        ];
    } else {
        $stats = ['books_borrowed' => 0, 'books_overdue' => 0, 'books_available' => 0];
    }
}
?>

<div class="dashboard">
    <div class="stats-grid">
        <?php if (hasRole('admin')): ?>
            <div class="stat-card">
                <div class="stat-icon blue">
                    <i class="fas fa-book"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['total_books']; ?></h3>
                    <p>Total Books</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon green">
                    <i class="fas fa-user-graduate"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['total_students']; ?></h3>
                    <p>Total Students</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon orange">
                    <i class="fas fa-hand-holding"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['total_borrowed']; ?></h3>
                    <p>Books Borrowed</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon red">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['overdue_books']; ?></h3>
                    <p>Overdue Books</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon purple">
                    <i class="fas fa-users"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['total_librarians']; ?></h3>
                    <p>Librarians</p>
                </div>
            </div>
        <?php elseif (hasRole('librarian')): ?>
            <div class="stat-card">
                <div class="stat-icon blue">
                    <i class="fas fa-book"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['books_available']; ?></h3>
                    <p>Books Available</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon green">
                    <i class="fas fa-calendar-day"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['borrowed_today']; ?></h3>
                    <p>Borrowed Today</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon orange">
                    <i class="fas fa-user-graduate"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['total_students']; ?></h3>
                    <p>Total Students</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon red">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['pending_returns']; ?></h3>
                    <p>Pending Returns</p>
                </div>
            </div>
        <?php else: ?>
            <div class="stat-card">
                <div class="stat-icon blue">
                    <i class="fas fa-book-reader"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['books_borrowed']; ?></h3>
                    <p>My Borrowed Books</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon red">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['books_overdue']; ?></h3>
                    <p>Overdue Books</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon green">
                    <i class="fas fa-book"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['books_available']; ?></h3>
                    <p>Books Available</p>
                </div>
            </div>
        <?php endif; ?>
    </div>
    
    <?php if (hasRole('admin') || hasRole('librarian')): ?>
    <div class="quick-actions">
        <h2>Quick Actions</h2>
        <div class="action-buttons">
            <?php if (hasRole('admin')): ?>
            <a href="<?php echo url('books/add.php'); ?>" class="btn btn-primary">
                <i class="fas fa-plus"></i> Add New Book
            </a>
            <a href="<?php echo url('categories/add.php'); ?>" class="btn btn-secondary">
                <i class="fas fa-tag"></i> Add Category
            </a>
            <?php endif; ?>
            <?php if (hasRole('librarian')): ?>
            <a href="<?php echo url('borrow/issue.php'); ?>" class="btn btn-primary">
                <i class="fas fa-hand-holding"></i> Issue Book
            </a>
            <a href="<?php echo url('borrow/return.php'); ?>" class="btn btn-success">
                <i class="fas fa-undo"></i> Return Book
            </a>
            <?php endif; ?>
        </div>
    </div>
    <?php endif; ?>
</div>

<?php require_once 'includes/footer.php'; ?>

