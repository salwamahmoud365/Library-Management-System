<?php
/**
 * Password Setup Script
 * Run this once to generate the correct password hash for admin
 */

$password = 'admin123';
$hash = password_hash($password, PASSWORD_BCRYPT);

echo "Password: $password\n";
echo "Hash: $hash\n\n";
echo "Update database.sql with this hash:\n";
echo "UPDATE users SET password = '$hash' WHERE username = 'admin';\n";

// Test the hash
if (password_verify($password, $hash)) {
    echo "\n✓ Hash verification successful!\n";
} else {
    echo "\n✗ Hash verification failed!\n";
}

