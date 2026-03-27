<?php
/**
 * User Profile Page
 */

require_once 'config/config.php';
requireLogin();

$page_title = 'My Profile';
require_once 'includes/header.php';

$conn = getDBConnection();
$message = '';
$error = '';

// Get user info
$stmt = $conn->prepare("SELECT * FROM users WHERE user_id = ?");
$stmt->execute([$_SESSION['user_id']]);
$user = $stmt->fetch();

// Get student info if student
$student = null;
if (hasRole('student')) {
    $stmt = $conn->prepare("SELECT * FROM students WHERE user_id = ?");
    $stmt->execute([$_SESSION['user_id']]);
    $student = $stmt->fetch();
}

// Handle password change
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['change_password'])) {
    $current_password = $_POST['current_password'] ?? '';
    $new_password = $_POST['new_password'] ?? '';
    $confirm_password = $_POST['confirm_password'] ?? '';
    
    if (password_verify($current_password, $user['password'])) {
        if ($new_password === $confirm_password && strlen($new_password) >= 6) {
            $hashed = password_hash($new_password, PASSWORD_BCRYPT);
            $stmt = $conn->prepare("UPDATE users SET password = ? WHERE user_id = ?");
            $stmt->execute([$hashed, $_SESSION['user_id']]);
            $message = 'Password changed successfully!';
        } else {
            $error = 'New passwords do not match or are too short.';
        }
    } else {
        $error = 'Current password is incorrect.';
    }
}
?>

<div class="profile-page">
    <div class="profile-card">
        <div class="profile-header">
            <div class="profile-avatar">
                <i class="fas fa-user-circle"></i>
            </div>
            <h2><?php echo escape($user['username']); ?></h2>
            <span class="role-badge"><?php echo escape(ucfirst($user['role'])); ?></span>
        </div>
        
        <?php if ($message): ?>
        <div class="alert alert-success">
            <i class="fas fa-check-circle"></i> <?php echo escape($message); ?>
        </div>
        <?php endif; ?>
        
        <?php if ($error): ?>
        <div class="alert alert-error">
            <i class="fas fa-exclamation-circle"></i> <?php echo escape($error); ?>
        </div>
        <?php endif; ?>
        
        <div class="profile-info">
            <h3>Account Information</h3>
            <table class="info-table">
                <tr>
                    <td><strong>Username:</strong></td>
                    <td><?php echo escape($user['username']); ?></td>
                </tr>
                <tr>
                    <td><strong>Role:</strong></td>
                    <td><?php echo escape(ucfirst($user['role'])); ?></td>
                </tr>
                <tr>
                    <td><strong>Member Since:</strong></td>
                    <td><?php echo date('F j, Y', strtotime($user['created_at'])); ?></td>
                </tr>
                <?php if ($student): ?>
                <tr>
                    <td><strong>Full Name:</strong></td>
                    <td><?php echo escape($student['full_name']); ?></td>
                </tr>
                <tr>
                    <td><strong>Email:</strong></td>
                    <td><?php echo escape($student['email']); ?></td>
                </tr>
                <tr>
                    <td><strong>Phone:</strong></td>
                    <td><?php echo escape($student['phone'] ?? 'N/A'); ?></td>
                </tr>
                <?php endif; ?>
            </table>
        </div>
        
        <div class="profile-actions">
            <h3>Change Password</h3>
            <form method="POST" class="form">
                <div class="form-group">
                    <label for="current_password">Current Password</label>
                    <input type="password" id="current_password" name="current_password" required>
                </div>
                <div class="form-group">
                    <label for="new_password">New Password</label>
                    <input type="password" id="new_password" name="new_password" required minlength="6">
                </div>
                <div class="form-group">
                    <label for="confirm_password">Confirm New Password</label>
                    <input type="password" id="confirm_password" name="confirm_password" required minlength="6">
                </div>
                <button type="submit" name="change_password" class="btn btn-primary">
                    <i class="fas fa-key"></i> Change Password
                </button>
            </form>
        </div>
    </div>
</div>

<?php require_once 'includes/footer.php'; ?>

