CREATE DATABASE IF NOT EXISTS student_db;
USE student_db;

DROP TABLE IF EXISTS students;
CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    course VARCHAR(100) NOT NULL,
    mobile VARCHAR(15) NOT NULL,
    email VARCHAR(100) NOT NULL,
    UNIQUE KEY unique_email (email)
);

INSERT INTO students (name, course, mobile, email) VALUES
('Aarav Sharma', 'B.Tech CSE', '9876543210', 'aarav.sharma@example.com'),
('Riya Patel', 'BBA', '9123456780', 'riya.patel@example.com'),
('Karan Singh', 'MBA', '9988776655', 'karan.singh@example.com'),
('Meera Nair', 'B.Sc Physics', '9812345678', 'meera.nair@example.com'),
('Vikram Desai', 'B.Com', '9090909090', 'vikram.desai@example.com'),
('Sneha Rao', 'MCA', '9700012345', 'sneha.rao@example.com'),
('Rahul Verma', 'BCA', '9654321987', 'rahul.verma@example.com'),
('Ishita Kapoor', 'B.Arch', '9345612780', 'ishita.kapoor@example.com'),
('Devansh Mehta', 'B.Pharm', '9911223344', 'devansh.mehta@example.com'),
('Pooja Saini', 'B.Ed', '9822103344', 'pooja.saini@example.com');
