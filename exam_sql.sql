
CREATE DATABASE  HospitalDB;
USE HospitalDB;

-- 1. Patients Table
CREATE TABLE Patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) ,
    dob DATE,
    gender ENUM('Male', 'Female', 'Other'),
    phone_number VARCHAR(15),
    email VARCHAR(100),
    address TEXT,
    registration_date DATE
);

-- 2. Doctors Table
CREATE TABLE Doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) ,
    specialization VARCHAR(100),
    phone_number VARCHAR(15),
    email VARCHAR(100),
    available_days VARCHAR(100),
    consultation_fee DECIMAL(10,2),
    experience_years INT 
);

-- 3. Appointments Table
CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME,
    status ENUM('Scheduled', 'Completed', 'Cancelled'),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);

-- 4. Medical_Records Table
CREATE TABLE Medical_Records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    diagnosis VARCHAR(50),
    prescription VARCHAR(50),
    treatment_date DATE,
    admission_date DATE,   -- Added to fulfill Task 9
    discharge_date DATE,   -- Added to fulfill Task 9
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id)
);

-- 5. Billing Table
CREATE TABLE Billing (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    appointment_id INT,
    amount DECIMAL(10,2),
    payment_status ENUM('Paid', 'Pending', 'Cancelled'),
    payment_date DATE,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id)
);

-- 6. Departments Table
CREATE TABLE Departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100)
);

-- 7. Doctor_Department Mapping Table
CREATE TABLE Doctor_Department (
    doctor_id INT,
    department_id INT,
    PRIMARY KEY (doctor_id, department_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);


INSERT INTO Patients (name, dob, gender, phone_number, email, address, registration_date) VALUES 
('John Doe', '1990-05-15', 'Male', '1234567890', 'john@email.com', '123 Main St', '2023-01-10'),
('Jane Smith', '1985-08-20', 'Female', 4273528268, 'jane@email.com', '456 Oak Ave', '2023-11-05'),
('Mike Ross', '1992-12-01', 'Male', '0987654321', 'mike@email.com', '789 Pine Rd', '2022-06-15'),
('Harvey Specter', '1980-03-25', 'Male', '5556667777', 'harvey@email.com', '100 Wall St', '2023-12-20');

INSERT INTO Doctors (name, specialization, phone_number, email, available_days, consultation_fee, experience_years) VALUES 
('Dr. Alice Brown', 'Cardiology', '1112223333', 'alice@hospital.com', 'Mon, Wed', 1200.00, 20),
('Dr. Bob White', 'Neurology', '4445556666', 'bob@hospital.com', 'Tue, Thu', 1500.00, 10),
('Dr. Charlie Green', 'Dermatology', '7778889999', 'charlie@hospital.com', 'Fri', 800.00, 3),
('Dr. Diana Prince', 'Cardiology', '0001112222', 'diana@hospital.com', 'Mon, Fri', 1100.00, 16);

INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status) VALUES 
(1, 1, '2024-01-15 10:00:00', 'Completed'),
(2, 2, '2024-02-20 14:30:00', 'Completed'),
(3, 1, '2024-03-10 09:00:00', 'Cancelled'),
(4, 3, '2023-05-10 11:00:00', 'Completed'), 
(1, 4, '2024-04-05 16:00:00', 'Scheduled');

INSERT INTO Medical_Records (patient_id, doctor_id, diagnosis, prescription, treatment_date, admission_date, discharge_date) VALUES 
(1, 1, 'High BP', 'Med A', '2024-01-15', '2024-01-14', '2024-01-16'),
(2, 2, 'Migraine', 'Med B', '2024-02-20', '2024-02-19', '2024-02-21'),
(4, 3, 'Rash', 'Med C', '2023-05-10', '2023-05-10', '2023-05-12');

INSERT INTO Billing (patient_id, appointment_id, amount, payment_status, payment_date) VALUES 
(1, 1, 5000.00, 'Paid', '2024-01-16'),
(2, 2, 2500.00, 'Paid', '2024-02-21'),
(3, 3, 1000.00, 'Cancelled',2024-02-19 ),
(4, 4, 800.00, 'Pending', 2024-01-16);

INSERT INTO Departments (department_name) VALUES 
('Cardiovascular'), ('Neurosciences'), ('Dermatology');

INSERT INTO Doctor_Department (doctor_id, department_id) VALUES 
(1, 1), (2, 2), (3, 3), (4, 1);



-- Task 1: CRUD Operations

-- Insert
INSERT INTO Patients (name, dob, gender, phone_number, email, address, registration_date) 
VALUES ('New Patient', '2000-01-01', 'Male', '9998887777', 'new@email.com', 'New Address', CURDATE());

-- Update
UPDATE Patients SET address = 'Updated Address, City' WHERE patient_id = 1;

-- Delete (Cancelled appointments older than 6 months)
DELETE FROM Appointments 
WHERE status = 'Cancelled' AND appointment_date < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);




-- Task 2: SQL Clauses (WHERE, HAVING, LIMIT)

-- Patients registered in the last year
SELECT * FROM Patients 
WHERE registration_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR);

-- Top 5 highest-paying patients
SELECT p.name, SUM(b.amount) as total_paid
FROM Patients p JOIN Billing b ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Paid'
GROUP BY p.patient_id ORDER BY total_paid DESC LIMIT 5;

-- Doctors who charge more than 1000
SELECT name, consultation_fee FROM Doctors
 WHERE consultation_fee > 1000;




-- Task 3: SQL Operators (AND, OR, NOT)
-- Appointments with status Scheduled AND doctor_id = 3
SELECT * FROM Appointments
 WHERE status = 'Scheduled' AND doctor_id = 3;

-- Doctors who specialize in Cardiology OR Neurology
SELECT * FROM Doctors 
WHERE specialization IN ('Cardiology', 'Neurology');

-- Patients who have NOT visited in the past year
SELECT * FROM Patients 
WHERE patient_id NOT IN (
    SELECT patient_id FROM Appointments WHERE appointment_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
);



-- Task 4: Sorting & Grouping (ORDER BY, GROUP BY)
-- List all doctors sorted by specialization
SELECT * FROM Doctors ORDER BY specialization;

-- Number of patients assigned to each doctor
SELECT d.name, COUNT(a.patient_id) as total_patients
FROM Doctors d 
LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id ORDER BY total_patients DESC;

-- Total revenue generated per department
SELECT dep.department_name, SUM(b.amount) as total_revenue
FROM Departments dep
JOIN Doctor_Department dd ON dep.department_id = dd.department_id
JOIN Doctors d ON dd.doctor_id = d.doctor_id
JOIN Appointments a ON d.doctor_id = a.doctor_id
JOIN Billing b ON a.appointment_id = b.appointment_id
WHERE b.payment_status = 'Paid'
GROUP BY dep.department_name;




-- Task 5: Aggregate Functions (SUM, AVG, MAX, MIN, COUNT)
-- Total revenue collected
SELECT SUM(amount) as Total_Revenue 
FROM Billing WHERE payment_status = 'Paid';

-- Identify the most visited doctor
SELECT d.name, COUNT(a.appointment_id) as visits
FROM Doctors d 
JOIN Appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id ORDER BY visits DESC LIMIT 1;

-- Calculate the average consultation fee
SELECT AVG(consultation_fee) as Average_Fee FROM Doctors;



-- Task 6: Relationships (Already established in table creation with FOREIGN KEYs)


-- Task 7: Joins

-- INNER JOIN: Retrieve a list of doctors along with their department names
SELECT d.name AS Doctor_Name, dep.department_name
FROM Doctors d
INNER JOIN Doctor_Department dd ON d.doctor_id = dd.doctor_id
INNER JOIN Departments dep ON dd.department_id = dep.department_id;

-- LEFT JOIN: Get all patients who have completed appointments
SELECT p.name AS Patient_Name, a.appointment_date, a.status
FROM Patients p
LEFT JOIN Appointments a ON p.patient_id = a.patient_id AND a.status = 'Completed';

-- RIGHT JOIN: Find appointments that have no payments
SELECT a.appointment_id, a.appointment_date, b.invoice_id
FROM Billing b
RIGHT JOIN Appointments a ON b.appointment_id = a.appointment_id
WHERE b.invoice_id IS NULL;

-- FULL OUTER JOIN: Show patients who have never booked an appointment (Simulated using UNION in MySQL)
SELECT p.patient_id, p.name FROM Patients p
LEFT JOIN Appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL
UNION
SELECT p.patient_id, p.name FROM Patients p
RIGHT JOIN Appointments a ON p.patient_id = a.patient_id
WHERE p.patient_id IS NULL;



-- Task 8: Subqueries
-- Find doctors who have handled more than 50 patients
SELECT name FROM Doctors 
WHERE doctor_id IN (
    SELECT doctor_id FROM Appointments
    GROUP BY doctor_id
    HAVING COUNT(patient_id) > 50
);

-- Identify the patient who has spent the most on treatments
SELECT name FROM Patients 
WHERE patient_id = (
    SELECT patient_id FROM Billing 
    GROUP BY patient_id 
    ORDER BY SUM(amount) DESC LIMIT 1
);

-- Get appointments where the doctor specializes in Dermatology
SELECT * FROM Appointments 
WHERE doctor_id IN (
    SELECT doctor_id FROM Doctors
    WHERE specialization = 'Dermatology'
);




-- Task 9: Date & Time Functions
-- Extract month from appointment_date to count visits per month
SELECT MONTH(appointment_date) AS Month, COUNT(*) AS Total_Visits
FROM Appointments 
GROUP BY MONTH(appointment_date);

-- Calculate total hospital stay (using the added admission/discharge dates)
SELECT patient_id, DATEDIFF(discharge_date, admission_date) AS Total_Stay_Days 
FROM Medical_Records;

-- Format treatment_date as DD-MM-YYYY
SELECT record_id, DATE_FORMAT(treatment_date, '%d-%m-%Y') AS Formatted_Date FROM Medical_Records;





-- Task 10: String Manipulation Functions
-- Convert all patient names to uppercase
SELECT UPPER(name) AS Upper_Name FROM Patients;

-- Trim whitespace from doctor names
SELECT TRIM(name) AS Trimmed_Name FROM Doctors;

-- Replace missing phone numbers with "Not Available"
SELECT name, COALESCE(phone_number, 'Not Available') AS Contact_Number FROM Patients;

-- Task 11: Window Functions


-- Rank doctors based on number of patients treated


SELECT
    d.name,
    COUNT(a.patient_id) AS Patients_Treated,
    RANK() OVER (
        ORDER BY COUNT(a.patient_id) DESC
    ) AS Doctor_Rank
FROM Doctors d
LEFT JOIN Appointments a
    ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.name;


-- Show cumulative revenue per month
SELECT MONTH(payment_date) AS Month, amount,
       SUM(amount) OVER (PARTITION BY MONTH(payment_date) ORDER BY payment_date) AS Cumulative_Revenue
FROM Billing WHERE payment_status = 'Paid';

-- Display the running total of appointments made
SELECT appointment_id, appointment_date,
       COUNT(*) OVER (ORDER BY appointment_date) AS Running_Total_Appointments
FROM Appointments;




-- Task 12: CASE Expressions
-- Assign Patient_Risk_Level based on medical records count
SELECT p.name, COUNT(m.record_id) AS Total_Records,
    CASE 
        WHEN COUNT(m.record_id) > 5 THEN 'High'
        WHEN COUNT(m.record_id) BETWEEN 3 AND 5 THEN 'Medium'
        ELSE 'Low'
    END AS Patient_Risk_Level
FROM Patients p LEFT JOIN Medical_Records m ON p.patient_id = m.patient_id
GROUP BY p.patient_id;

-- Categorize doctors based on experience_years
SELECT name, experience_years,
    CASE 
        WHEN experience_years > 15 THEN 'Senior'
        WHEN experience_years BETWEEN 5 AND 15 THEN 'Mid-Level'
        ELSE 'Junior'
    END AS Doctor_Category
FROM Doctors;