# Installation Guide - Library Management System

## Quick Start

### Step 1: Database Setup

1. Open phpMyAdmin or MySQL command line
2. Import the `database.sql` file:
   - **phpMyAdmin**: Go to Import tab, select `database.sql`, click Go
   - **Command Line**: `mysql -u root -p < database.sql`

This will:
- Create database `library_db`
- Create all tables (users, books, categories, students, borrow)
- Create indexes for performance
- Create stored procedures (`issue_book`, `return_book`)
- Create stored function (`calculate_fine`)
- Create triggers (prevent negative stock)
- Create views (available books, borrow history, overdue books)
- Insert sample data

### Step 2: Configure Database Connection

Edit `config/database.php` and update these lines:

```php
define('DB_HOST', 'localhost');  // Your MySQL host
define('DB_USER', 'root');       // Your MySQL username
define('DB_PASS', '');           // Your MySQL password
define('DB_NAME', 'library_db'); // Database name
```

### Step 3: Web Server Setup

#### Option A: Using XAMPP/WAMP/MAMP

1. Copy the `database` folder to:
   - **XAMPP**: `C:\xampp\htdocs\database`
   - **WAMP**: `C:\wamp\www\database`
   - **MAMP**: `/Applications/MAMP/htdocs/database`

2. Start Apache and MySQL services

3. Open browser: `http://localhost/database`

#### Option B: Using PHP Built-in Server

1. Open terminal/command prompt
2. Navigate to project directory:
   ```bash
   cd database
   ```
3. Start PHP server:
   ```bash
   php -S localhost:8000
   ```
4. Open browser: `http://localhost:8000`

### Step 4: Fix Admin Password ⚠️ IMPORTANT

The default password hash in database.sql may not work. You MUST fix it:

**Option 1** (Web-based - Easiest):
1. Open browser: `http://localhost/database/fix_password.php`
2. Click "Update Password" button
3. Password will be set to `admin123`
4. You can now login!

**Option 2** (Command line):
```bash
php fix_admin_password.php
```

**Option 3** (Manual SQL):
```sql
-- Generate hash first: php -r "echo password_hash('admin123', PASSWORD_BCRYPT);"
-- Then update:
UPDATE users SET password = '<generated_hash>' WHERE username = 'admin';
```

### Step 5: Login

Default admin credentials:
- **Username**: `admin`
- **Password**: `admin123`

⚠️ If login fails, follow Step 4 to update the password hash.

## Creating Additional Users

### Create Librarian

1. Login as admin
2. Go to Users → Add User
3. Fill in:
   - Username: `librarian1`
   - Password: (choose a password)
   - Role: `librarian`
4. Click "Create User"

### Create Student

1. Login as admin
2. Go to Students → Add Student
3. Fill in all required fields
4. A user account will be automatically created

## Troubleshooting

### Error: "Connection failed"

**Solution**: 
- Check MySQL service is running
- Verify database credentials in `config/database.php`
- Ensure database `library_db` exists

### Error: "Access denied for user"

**Solution**:
- Check MySQL username and password
- Verify user has privileges on `library_db`

### Error: "Table doesn't exist"

**Solution**:
- Re-import `database.sql` file
- Check if all tables were created

### Pages show blank/white screen

**Solution**:
- Check PHP error logs
- Enable error display in `config/config.php`:
  ```php
  error_reporting(E_ALL);
  ini_set('display_errors', 1);
  ```

### Session errors

**Solution**:
- Check PHP session directory is writable
- Verify `session_start()` is called before any output

## File Permissions

Ensure web server has read access to all files:
```bash
chmod -R 755 database/
```

## Security Notes

⚠️ **Important for Production**:

1. Change default admin password immediately
2. Disable error display in `config/config.php`
3. Use strong passwords for all users
4. Configure proper database user privileges
5. Enable HTTPS/SSL
6. Regular database backups
7. Keep PHP and MySQL updated

## Testing the System

1. **Test Book Management**:
   - Add a new book
   - Edit book details
   - Delete a book (if no borrows exist)

2. **Test Borrowing**:
   - Create a student account
   - Issue a book to student
   - Check borrow logs
   - Return the book
   - Verify fine calculation (if overdue)

3. **Test Views**:
   - Check "Available Books" view
   - Check "Student Borrow History" view
   - Check "Overdue Books" view

4. **Test Stored Procedures**:
   - Issue book (uses `issue_book` procedure)
   - Return book (uses `return_book` procedure)

5. **Test Triggers**:
   - Try to set available_copies to negative (should fail)
   - Try to set available_copies > total_copies (should fail)

## Database Backup

To backup your database:
```bash
mysqldump -u root -p library_db > backup.sql
```

To restore:
```bash
mysql -u root -p library_db < backup.sql
```

## Support

For issues or questions:
1. Check error logs
2. Verify all requirements are met
3. Review database connection settings
4. Check file permissions

---

**Note**: This system is designed for educational purposes. For production use, implement additional security measures.

