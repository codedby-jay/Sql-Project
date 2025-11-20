# How to Check MySQL is Running

## Method 1: Check XAMPP Control Panel
1. Open **XAMPP Control Panel**
2. Look for **MySQL** in the list
3. If it shows **"Running"** (green) → MySQL is active ✅
4. If it shows **"Stopped"** → Click **"Start"** button

## Method 2: Check via Command Line
Open PowerShell and run:
```powershell
# Check if MySQL port 3306 is listening
Test-NetConnection -ComputerName localhost -Port 3306
```
If it shows **"TcpTestSucceeded : True"** → MySQL is running ✅

## Method 3: Try to Connect
Run this command (replace password if needed):
```powershell
mysql -u root -p -e "SHOW DATABASES;"
```
If it shows a list of databases → MySQL is running ✅

---

## How to Create the Database

### Option A: Using phpMyAdmin (Easiest)
1. Open XAMPP Control Panel
2. Click **"Admin"** button next to MySQL (opens phpMyAdmin)
3. Click **"SQL"** tab at the top
4. Copy and paste the entire content of `database.sql`
5. Click **"Go"** button
6. You should see "Database created successfully" ✅

### Option B: Using Command Line
1. Open PowerShell
2. Navigate to project folder:
   ```powershell
   cd "C:\Users\Jay\Desktop\Sql Project\student-management"
   ```
3. Run the SQL file:
   ```powershell
   mysql -u root -p < database.sql
   ```
   (Enter your MySQL password when prompted)

### Option C: Using MySQL Workbench
1. Open MySQL Workbench
2. Connect to localhost (root user)
3. Open `database.sql` file
4. Execute the entire script (Ctrl+Shift+Enter)

---

## Verify Database Exists
Run this command:
```powershell
mysql -u root -p -e "USE student_db; SHOW TABLES;"
```
You should see:
```
+----------------------+
| Tables_in_student_db |
+----------------------+
| students             |
+----------------------+
```

If you see the `students` table → Database is ready ✅

---

## Quick Test
After running `run_project.bat`, check the **Flask API window**:
- If you see: `* Running on http://127.0.0.1:5000` → Backend connected to MySQL ✅
- If you see errors about "Can't connect to MySQL" → MySQL is not running ❌
