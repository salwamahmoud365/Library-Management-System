-- Update Admin Password
-- Run this after importing database.sql if the default password doesn't work
-- This will set the password to 'admin123'

-- Option 1: Generate hash using PHP (recommended)
-- Run: php -r "echo password_hash('admin123', PASSWORD_BCRYPT);"
-- Then update the hash below

-- Option 2: Use this pre-generated hash (may vary by PHP version)
UPDATE users 
SET password = '$2y$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy' 
WHERE username = 'admin';

-- Verify: The password 'admin123' should now work
-- If it doesn't, run setup_password.php to generate a new hash

