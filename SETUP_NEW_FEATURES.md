# 🚀 Setup Guide for New Features

## Step 1: Import Database Updates

Run the SQL file to add all new tables and features:

```sql
mysql -u root -p library_db < database_updates.sql
```

Or in phpMyAdmin:
1. Select `library_db` database
2. Go to Import tab
3. Select `database_updates.sql`
4. Click Go

## Step 2: Create Image Directory

Create the directory for book images:

```bash
mkdir -p assets/images/books
chmod 777 assets/images/books
```

Or on Windows (PowerShell):
```powershell
New-Item -ItemType Directory -Path "assets\images\books" -Force
```

## Step 3: Verify Installation

1. Login as admin
2. Check if new menu items appear:
   - **Book Requests** (for librarians/admins)
   - **Borrowing Rules** (for admins)
   - **My Reservations** (for students)

3. Test dark mode toggle (moon icon in header)

## Step 4: Test Features

### Test Book Request:
1. Login as student
2. Browse books → Click on a book
3. Click "Request Book"
4. Submit request
5. Login as librarian → Go to "Book Requests"
6. Approve the request

### Test Comments & Ratings:
1. Login as student
2. Go to book details
3. Rate the book (1-5 stars)
4. Add a comment
5. Reply to a comment

### Test Reservations:
1. Login as student
2. Find an unavailable book
3. Click "Reserve Book"
4. Go to "My Reservations" to see your place in queue

### Test Dark Mode:
1. Click the moon/sun icon in header
2. Theme should switch immediately
3. Refresh page - theme should persist

### Test Borrowing Rules:
1. Login as admin
2. Go to "Borrowing Rules"
3. Add a new rule (e.g., max 2 books)
4. Try to borrow more than allowed

### Test Role Change:
1. Login as admin
2. Go to Users
3. Click "Change Role" on any user
4. Change their role

## 🎨 UI Features

- **Student UI**: Green accent, simplified navigation
- **Librarian UI**: Orange accent, request management focus
- **Admin UI**: Red accent, full system control
- **Dark Mode**: Toggle anytime, saves to database

## 📝 Notes

- All images default to SVG placeholder if not uploaded
- Reservations auto-notify when book becomes available
- Borrowing rules are enforced via stored procedure
- Comments support nested replies
- Ratings are averaged and displayed

## ✅ All Features Ready!

Your Library Management System now has all requested features! 🎉


