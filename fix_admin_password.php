<?php
/**
 * Fix Admin Password Script
 * Run this once to set the correct password for admin user
 * Usage: php fix_admin_password.php
 */

require_once 'config/database.php';

$username = 'admin';
$password = 'admin123';

try {
    $conn = getDBConnection();
    
    // Generate new password hash
    $hashed_password = password_hash($password, PASSWORD_BCRYPT);
    
    // Update the password in database
    $stmt = $conn->prepare("UPDATE users SET password = ? WHERE username = ?");
    $result = $stmt->execute([$hashed_password, $username]);
    
    if ($result) {
        echo "✓ Password updated successfully!\n";
        echo "Username: $username\n";
        echo "Password: $password\n";
        echo "Hash: $hashed_password\n\n";
        echo "You can now login with these credentials.\n";
        
        // Verify the password works
        $stmt = $conn->prepare("SELECT password FROM users WHERE username = ?");
        $stmt->execute([$username]);
        $user = $stmt->fetch();
        
        if ($user && password_verify($password, $user['password'])) {
            echo "✓ Password verification successful!\n";
        } else {
            echo "✗ Password verification failed!\n";
        }
    } else {
        echo "✗ Failed to update password.\n";
    }
    
} catch(PDOException $e) {
    echo "Error: " . $e->getMessage() . "\n";
    echo "\nMake sure:\n";
    echo "1. Database is created and imported (database.sql)\n";
    echo "2. Database credentials in config/database.php are correct\n";
    echo "3. Admin user exists in the database\n";
}

