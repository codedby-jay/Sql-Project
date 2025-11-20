# Student Management System

## Project Overview
A full-stack CRUD application for managing student records. The backend is a Flask REST API backed by a MySQL database, while the frontend is a responsive HTML/CSS/JavaScript dashboard that uses the Fetch API to talk to the server. The project is sized for a DBMS lab submission and ships with documentation, ER diagram, and setup instructions.

## Key Features
- Add, view, update, and delete students via RESTful endpoints.
- Responsive dashboard with live validation, API status indicator, and modal confirmations.
- Clean separation between database connector (`db.py`) and route handlers (`app.py`).
- JSON-only API responses for easy integration or Postman testing.
- Ready-to-use SQL schema plus instructions for XAMPP/MySQL server setup.

## Tech Stack
- **Frontend:** HTML5, modern CSS, vanilla JavaScript (Fetch API).
- **Backend:** Python 3, Flask, Flask-CORS.
- **Database:** MySQL 8+ (works with XAMPP, WAMP, or standalone server).
- **Dependencies:** See `backend/requirements.txt`.

## ER Diagram
![ER Diagram](er-diagram.png)

Entity definition:
- **Students**(`id`, `name`, `course`, `mobile`, `email`)

## Database Schema
See `database.sql` for the full definition (includes optional sample data). Core schema:
```sql
CREATE DATABASE IF NOT EXISTS student_db;
USE student_db;

CREATE TABLE IF NOT EXISTS students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    course VARCHAR(100) NOT NULL,
    mobile VARCHAR(15) NOT NULL,
    email VARCHAR(100) NOT NULL,
    UNIQUE KEY unique_email (email)
);
```

## API Endpoints
| Method | Endpoint            | Description            |
|--------|---------------------|------------------------|
| GET    | `/students`         | Fetch all students     |
| POST   | `/students`         | Add new student        |
| PUT    | `/students/<id>`    | Update existing record |
| DELETE | `/students/<id>`    | Remove student         |

All endpoints return JSON objects with `success`, `message`, and (when relevant) `data` fields.

## Setup Instructions
1. **Install tools**
   - Python 3.10+
   - XAMPP / standalone MySQL Server running on `localhost:3306`
2. **Create database**
   - Start MySQL from XAMPP/WAMP (or ensure the Windows service is running).
   - Run the SQL from the schema section using phpMyAdmin, MySQL Workbench, or `mysql` CLI.
3. **Configure backend**
   ```bash
   cd student-management/backend
   python -m venv venv
   venv\Scripts\activate  # Windows PowerShell
   pip install -r requirements.txt
   copy .env.example .env   # or edit the existing .env file
   # update DB_PASSWORD in .env if required
   python app.py
   ```
   The API will be available at `http://localhost:5000`.
4. **Serve frontend**
   - Option A: Open `student-management/frontend/index.html` directly in the browser.
   - Option B (recommended for CORS consistency): run a lightweight server.
     ```bash
     cd student-management/frontend
     python -m http.server 5173
     ```
     Visit `http://localhost:5173`.

## One-Click Launcher
Run `powershell -ExecutionPolicy Bypass -File run_project.ps1` (or double-click `run_project.bat`) from the project root. The script:
- Ensures the backend virtual environment exists and dependencies are installed.
- Reminds you to start MySQL/XAMPP first (database must already be running).
- Opens two PowerShell windows: one for `python app.py` (Flask API) and another for `python -m http.server 5173` (frontend).
- Points your browser to `http://localhost:5173` (fetches API at port 5000).

> **Tip:** database credentials come from `backend/.env`. Update the file once and never touch Python code again.

## Testing Checklist
- Submit form to create a student → entry appears instantly in the table.
- Click edit icon → form switches to edit mode, updating saves changes.
- Click delete icon → modal confirmation, record removed after confirming.
- Refresh button fetches data again from backend.

## Future Improvements
- Authentication layer for admin-only access.
- Pagination or search for large student lists.
- File uploads (photos, documents) linked to each student.
- Export reports to CSV/PDF and show dashboard analytics.
- Docker Compose for one-command setup of API + MySQL.
