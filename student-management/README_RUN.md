# How to Run the Project (One Click)

## Method 1: Double-Click Batch File (Easiest)
1. Navigate to `student-management` folder in File Explorer
2. **Double-click `run_project.bat`**
3. If Windows asks about running the script, click "Run anyway" or "Yes"

## Method 2: Double-Click PowerShell Script
1. Navigate to `student-management` folder in File Explorer
2. **Right-click `START_HERE.ps1`** → **Run with PowerShell**
3. If you get an execution policy error, run this first in PowerShell as Administrator:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

## Method 3: From Command Line
Open PowerShell or Command Prompt in the `student-management` folder:
```powershell
.\run_project.bat
```
or
```powershell
powershell -ExecutionPolicy Bypass -File run_project.ps1
```

## Method 4: From VS Code Terminal
1. Open VS Code in the `student-management` folder
2. Open terminal (Ctrl + `)
3. Type: `.\run_project.bat` and press Enter

---

## What Happens When You Run It:

1. ✅ **Checks MySQL** - Tests if port 3306 is open
2. ✅ **Starts MySQL** - Tries to start XAMPP MySQL automatically
3. ✅ **Sets up Python** - Creates virtual environment, installs dependencies
4. ✅ **Creates Database** - Checks if `student_db` exists, creates it if needed
5. ✅ **Starts Backend** - Launches Flask API on port 5000
6. ✅ **Starts Frontend** - Launches HTTP server on port 5173
7. ✅ **Opens Browser** - Automatically opens http://localhost:5173

## Troubleshooting

### If batch file shows `'@' is not recognized`:
- The file encoding might be wrong
- Try Method 2 (PowerShell script) instead
- Or run: `powershell -ExecutionPolicy Bypass -File run_project.ps1`

### If MySQL doesn't start automatically:
- Open XAMPP Control Panel manually
- Click "Start" next to MySQL
- Then run the launcher again

### If you see "execution policy" error:
Run this in PowerShell as Administrator:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### If database creation fails:
- Open phpMyAdmin (from XAMPP Control Panel → Admin)
- Click "SQL" tab
- Copy content from `database.sql`
- Paste and click "Go"

---

## After Running Successfully:

You'll see:
- ✅ Launcher window showing progress
- ✅ Two PowerShell windows (Backend + Frontend)
- ✅ Browser opens to http://localhost:5173

**Keep the two PowerShell windows open** while using the app!

To stop everything, just close those two PowerShell windows.

