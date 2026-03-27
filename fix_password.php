<?php
/**
 * Web-based Password Fix Page
 * Access this in your browser to fix the admin password
 * URL: http://localhost/database/fix_password.php
 */

require_once 'config/database.php';

$message = '';
$error = '';
$success = false;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'] ?? 'admin';
    $password = $_POST['password'] ?? 'admin123';
    
    if (empty($username) || empty($password)) {
        $error = 'Please provide both username and password.';
    } else {
        try {
            $conn = getDBConnection();
            
            // Check if user exists
            $stmt = $conn->prepare("SELECT user_id FROM users WHERE username = ?");
            $stmt->execute([$username]);
            $user = $stmt->fetch();
            
            if (!$user) {
                $error = "User '$username' not found in database.";
            } else {
                // Generate new password hash
                $hashed_password = password_hash($password, PASSWORD_BCRYPT);
                
                // Update the password
                $stmt = $conn->prepare("UPDATE users SET password = ? WHERE username = ?");
                $result = $stmt->execute([$hashed_password, $username]);
                
                if ($result) {
                    // Verify it works
                    $stmt = $conn->prepare("SELECT password FROM users WHERE username = ?");
                    $stmt->execute([$username]);
                    $user = $stmt->fetch();
                    
                    if ($user && password_verify($password, $user['password'])) {
                        $message = "Password updated successfully! You can now login with username: <strong>$username</strong> and password: <strong>$password</strong>";
                        $success = true;
                    } else {
                        $error = 'Password was updated but verification failed. Please try again.';
                    }
                } else {
                    $error = 'Failed to update password.';
                }
            }
        } catch(PDOException $e) {
            $error = 'Database error: ' . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fix Admin Password - Library Management System</title>
    <link rel="stylesheet" href="<?php echo asset('css/style.css'); ?>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .fix-password-container {
            max-width: 500px;
            margin: 50px auto;
            padding: 20px;
        }
        .info-box {
            background: #e3f2fd;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            border-left: 4px solid #2196F3;
        }
    </style>
</head>
<body class="login-page">
    <div class="fix-password-container">
        <div class="login-box">
            <div class="login-header">
                <i class="fas fa-key"></i>
                <h1>Fix Admin Password</h1>
                <p>Reset password for admin user</p>
            </div>
            
            <div class="info-box">
                <p><strong>Note:</strong> This page fixes the password issue after importing database.sql. The default password hash in the SQL file may not work correctly.</p>
            </div>
            
            <?php if ($message): ?>
            <div class="alert <?php echo $success ? 'alert-success' : 'alert-error'; ?>">
                <i class="fas fa-<?php echo $success ? 'check-circle' : 'exclamation-circle'; ?>"></i> 
                <?php echo $message; ?>
                <?php if ($success): ?>
                <br><br>
                <a href="<?php echo url('index.php'); ?>" class="btn btn-primary" style="margin-top: 10px;">
                    <i class="fas fa-sign-in-alt"></i> Go to Login
                </a>
                <?php endif; ?>
            </div>
            <?php endif; ?>
            
            <?php if ($error): ?>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-circle"></i> <?php echo htmlspecialchars($error); ?>
            </div>
            <?php endif; ?>
            
            <form method="POST" class="login-form">
                <div class="form-group">
                    <label for="username">
                        <i class="fas fa-user"></i> Username
                    </label>
                    <input type="text" id="username" name="username" value="admin" required>
                </div>
                
                <div class="form-group">
                    <label for="password">
                        <i class="fas fa-lock"></i> New Password
                    </label>
                    <input type="password" id="password" name="password" value="admin123" required minlength="6">
                    <small>Default: admin123</small>
                </div>
                
                <button type="submit" class="btn btn-primary btn-block">
                    <i class="fas fa-save"></i> Update Password
                </button>
            </form>
            
            <div class="login-footer">
                <p><a href="<?php echo url('index.php'); ?>">← Back to Login</a></p>
                <p style="font-size: 12px; color: #666; margin-top: 10px;">
                    After fixing the password, you can delete this file for security.
                </p>
            </div>
        </div>
    </div>
</body>
</html>

