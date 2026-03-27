# 📚 Library Management System

A complete web-based Library Management System built with PHP, MySQL, HTML, CSS, and JavaScript. This project demonstrates Database 2 concepts including indexes, transactions, stored procedures, functions, triggers, views, and security features.

## 🎯 Features

### User Roles
- **Admin**: Full system access - manage books, categories, students, users, and view reports
- **Librarian**: Issue/return books, manage students, view borrow logs
- **Student**: Browse books, view borrowing history, manage profile

### Database Features
- ✅ **Indexes**: Optimized queries with primary, foreign key, and search indexes
- ✅ **Stored Procedures**: `issue_book()` and `return_book()` for transaction management
- ✅ **Stored Functions**: `calculate_fine()` for automatic fine calculation
- ✅ **Triggers**: Prevent negative stock and auto-update available copies
- ✅ **Views**: `view_available_books`, `student_borrow_history`, `view_overdue_books`
- ✅ **Transactions**: Ensures data consistency for critical operations
- ✅ **Security**: Password hashing, prepared statements, role-based access control

### System Features
- Book management (CRUD operations)
- Category management
- Student registration and management
- Book borrowing and returning
- Automatic fine calculation
- Overdue book tracking
- Comprehensive reports and statistics
- Responsive design for all devices

## 📋 Requirements

- PHP 7.4 or higher
- MySQL 5.7 or higher (or MariaDB)
- Apache/Nginx web server
- Modern web browser

## 🚀 Installation

1. **Clone or download the project**
   ```bash
   cd database
   ```

2. **Create the database**
   - Open phpMyAdmin or MySQL command line
   - Import `database.sql` file to create the database and all tables
   ```bash
   mysql -u root -p < database.sql
   ```

3. **Configure database connection**
   - Edit `config/database.php`
   - Update database credentials:
   ```php
   define('DB_HOST', 'localhost');
   define('DB_USER', 'root');
   define('DB_PASS', '');
   define('DB_NAME', 'library_db');
   ```

4. **Set up web server**
   - Place project in web server directory (e.g., `htdocs`, `www`)
   - Ensure PHP is enabled
   - Configure URL rewriting if needed

5. **Fix Admin Password** (Important!)
   - The default password hash in database.sql may not work
   - **Option 1** (Web-based - Recommended): 
     - Open browser: `http://localhost/database/fix_password.php`
     - Click "Update Password"
   - **Option 2** (Command line):
     ```bash
     php fix_admin_password.php
     ```

6. **Access the system**
   - Open browser and navigate to: `http://localhost/database`
   - Default login credentials:
     - **Username**: `admin`
     - **Password**: `admin123`

## 📁 Project Structure

```
database/
├── assets/
│   ├── css/
│   │   └── style.css          # Main stylesheet
│   └── js/
│       └── main.js            # JavaScript functions
├── books/
│   ├── index.php              # Books list (admin/librarian)
│   ├── add.php                # Add new book
│   ├── edit.php               # Edit book
│   ├── delete.php             # Delete book
│   └── browse.php             # Browse books (student)
├── borrow/
│   ├── index.php              # Borrow logs
│   ├── issue.php              # Issue book
│   ├── return.php             # Return book
│   └── history.php            # Student borrowing history
├── categories/
│   ├── index.php              # Categories list
│   ├── add.php                # Add category
│   ├── edit.php               # Edit category
│   └── delete.php             # Delete category
├── students/
│   ├── index.php              # Students list
│   ├── add.php                # Add student
│   └── view.php               # View student details
├── users/
│   ├── index.php              # Users list (admin)
│   ├── add.php                # Add user
│   └── delete.php             # Delete user
├── reports/
│   └── index.php              # Reports and statistics
├── config/
│   ├── config.php             # Main configuration
│   └── database.php           # Database connection
├── includes/
│   ├── header.php             # Header and sidebar
│   └── footer.php             # Footer
├── index.php                   # Login page
├── dashboard.php               # Dashboard
├── profile.php                 # User profile
├── logout.php                  # Logout handler
├── unauthorized.php            # Unauthorized access page
├── database.sql                # Database schema
└── README.md                   # This file
```

## 🔐 Security Features

1. **Password Hashing**: Uses PHP `password_hash()` with bcrypt
2. **Prepared Statements**: All database queries use PDO prepared statements
3. **SQL Injection Protection**: Parameterized queries prevent SQL injection
4. **XSS Protection**: Output escaping with `htmlspecialchars()`
5. **Session Management**: Secure session handling
6. **Role-Based Access Control**: Pages restricted by user role

## 📊 Database Schema

### Main Tables
- `users` - User accounts (admin, librarian, student)
- `categories` - Book categories
- `books` - Book information
- `students` - Student profiles
- `borrow` - Borrowing records

### Key Features
- Foreign key constraints
- Automatic timestamps
- Data integrity checks
- Optimized indexes for performance

## 🎨 UI/UX Features

- Modern, clean interface
- Responsive design (mobile, tablet, desktop)
- Intuitive navigation
- Color-coded status badges
- Real-time form validation
- User-friendly error messages

## 📝 Usage

### For Administrators
1. Login with admin credentials
2. Manage books, categories, and users
3. View comprehensive reports
4. Monitor system statistics

### For Librarians
1. Login with librarian credentials
2. Issue books to students
3. Process book returns
4. View borrowing history

### For Students
1. Login with student credentials
2. Browse available books
3. View personal borrowing history
4. Manage profile settings

## 🔧 Configuration

Edit `config/config.php` to customize:
- Site name and URL
- Borrow period (default: 14 days)
- Fine per day (default: $1.50)
- Maximum books per student

## 🐛 Troubleshooting

1. **Database connection error**
   - Check database credentials in `config/database.php`
   - Ensure MySQL service is running
   - Verify database `library_db` exists

2. **Permission denied errors**
   - Check file permissions
   - Ensure web server has read access

3. **Session errors**
   - Check PHP session configuration
   - Verify session directory is writable

## 📄 License

This project is created for educational purposes (Database 2 course).

## 👨‍💻 Development

Built with:
- PHP 7.4+
- MySQL 5.7+
- HTML5
- CSS3
- JavaScript (Vanilla)
- Font Awesome Icons

## 📞 Support

For issues or questions, please refer to the project documentation or contact your instructor.

---

**Note**: This is a learning project. For production use, implement additional security measures, error logging, and testing.

