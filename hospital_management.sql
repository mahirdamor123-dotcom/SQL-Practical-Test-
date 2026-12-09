-- Hospital Management System
-- MySQL 8.0+ | Run this file in a development database. It recreates its own schema.

CREATE DATABASE IF NOT EXISTS hospital_management
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE hospital_management;

-- Rebuild in dependency order so this script can be rerun safely.
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS vw_department_revenue;
DROP VIEW IF EXISTS vw_patient_risk;
DROP TABLE IF EXISTS billing;
DROP TABLE IF EXISTS doctor_department;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS medical_records;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS patients;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE patients (
  patient_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  dob DATE NOT NULL,
  gender ENUM('Female','Male','Other','Prefer not to say') NOT NULL DEFAULT 'Prefer not to say',
  phone_number VARCHAR(25) NOT NULL,
  email VARCHAR(254) UNIQUE,
  address VARCHAR(255),
  registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX ix_patients_name (name),
  INDEX ix_patients_registration_date (registration_date)
) ENGINE=InnoDB;

CREATE TABLE doctors (
  doctor_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  specialization VARCHAR(100) NOT NULL,
  phone_number VARCHAR(25) NOT NULL,
  email VARCHAR(254) UNIQUE,
  available_days VARCHAR(100),
  consultation_fee DECIMAL(10,2) NOT NULL,
  years_experience TINYINT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT chk_doctor_fee CHECK (consultation_fee >= 0),
  INDEX ix_doctors_specialization (specialization)
) ENGINE=InnoDB;

CREATE TABLE appointments (
  appointment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  doctor_id INT UNSIGNED NOT NULL,
  appointment_date DATETIME NOT NULL,
  status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
  notes VARCHAR(500),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointments_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appointments_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_appointments_date_status (appointment_date, status),
  INDEX ix_appointments_doctor_patient (doctor_id, patient_id)
) ENGINE=InnoDB;

CREATE TABLE medical_records (
  record_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  doctor_id INT UNSIGNED NOT NULL,
  diagnosis VARCHAR(500) NOT NULL,
  prescription TEXT,
  treatment_date DATE NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_records_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_records_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_records_patient_date (patient_id, treatment_date),
  INDEX ix_records_doctor (doctor_id)
) ENGINE=InnoDB;

CREATE TABLE departments (
  department_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  department_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE doctor_department (
  doctor_id INT UNSIGNED NOT NULL,
  department_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (doctor_id, department_id),
  CONSTRAINT fk_dd_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_dd_department FOREIGN KEY (department_id)
    REFERENCES departments(department_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE billing (
  invoice_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  appointment_id INT UNSIGNED UNIQUE,
  amount DECIMAL(10,2) NOT NULL,
  payment_status ENUM('Paid','Pending','Cancelled') NOT NULL DEFAULT 'Pending',
  payment_date DATE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_billing_amount CHECK (amount >= 0),
  CONSTRAINT chk_paid_date CHECK (payment_status <> 'Paid' OR payment_date IS NOT NULL),
  CONSTRAINT fk_billing_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_billing_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id) ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX ix_billing_status_date (payment_status, payment_date)
) ENGINE=InnoDB;

-- Small, fictional dataset for exercising the required queries. Do not use real patient data.
INSERT INTO patients (name,dob,gender,phone_number,email,address,registration_date) VALUES
('Aarav Sharma','1988-02-14','Male','9000000001','aarav@example.test','Pune','2024-01-15'),
('Diya Patel','1995-07-09','Female','9000000002','diya@example.test','Mumbai','2024-03-10'),
('Kabir Singh','1974-11-22','Male','9000000003','kabir@example.test','Delhi','2023-09-01'),
('Meera Iyer','2001-04-03','Female','9000000004','meera@example.test','Chennai','2025-02-05'),
('Zoya Khan','1968-12-30','Female','9000000005','zoya@example.test','Hyderabad','2025-05-18'),
('Ishaan Rao','1990-06-16','Male','9000000006','ishaan@example.test','Bengaluru','2022-08-20');

INSERT INTO doctors (name,specialization,phone_number,email,available_days,consultation_fee,years_experience) VALUES
('Dr. Ananya Bose','Cardiology','9100000001','ananya@example.test','Mon,Wed,Fri',1500.00,18),
('Dr. Rohan Mehta','Neurology','9100000002','rohan@example.test','Tue,Thu,Sat',1800.00,11),
('Dr. Sara Thomas','Cardiology','9100000003','sara@example.test','Mon,Tue,Thu',1200.00,4),
('Dr. Vikram Nair','Orthopedics','9100000004','vikram@example.test','Wed,Fri,Sat',1000.00,7);

INSERT INTO departments (department_name) VALUES ('Cardiology'),('Neurology'),('Orthopedics');
INSERT INTO doctor_department (doctor_id,department_id)
SELECT d.doctor_id, dep.department_id FROM doctors d JOIN departments dep ON dep.department_name=d.specialization;

INSERT INTO appointments (patient_id,doctor_id,appointment_date,status,notes) VALUES
(1,1,'2025-01-10 09:00:00','Completed','Annual review'),
(2,2,'2025-03-12 11:30:00','Completed','Headache consultation'),
(3,1,'2025-06-20 14:00:00','Completed','Cardiac follow-up'),
(4,3,'2025-08-05 10:15:00','Scheduled','Initial consultation'),
(5,4,'2025-09-17 13:00:00','Cancelled','Reschedule requested'),
(1,2,'2024-11-02 15:00:00','Completed','Neurology review'),
(6,3,'2024-05-21 09:30:00','Completed','Routine check'),
(2,1,'2025-10-10 16:00:00','Scheduled','Follow-up');

INSERT INTO medical_records (patient_id,doctor_id,diagnosis,prescription,treatment_date) VALUES
(1,1,'Hypertension','Lifestyle advice; review in 6 months','2025-01-10'),
(1,2,'Migraine','Hydration and prescribed treatment','2024-11-02'),
(1,1,'Elevated blood pressure','Continue monitoring','2025-06-20'),
(1,1,'Routine cardiac review','Continue current plan','2025-10-10'),
(2,2,'Migraine','Follow-up in 4 weeks','2025-03-12'),
(2,1,'Palpitations','ECG and follow-up','2025-10-10'),
(2,3,'Mild arrhythmia','Monitor symptoms','2025-11-02'),
(3,1,'High cholesterol','Diet and exercise plan','2025-06-20'),
(3,4,'Knee pain','Physiotherapy','2025-07-04'),
(4,3,'Preventive check-up','No medication required','2025-08-05'),
(5,4,'Back pain','Physiotherapy review','2025-09-17'),
(6,3,'Seasonal allergy','Antihistamine as needed','2024-05-21');

INSERT INTO billing (patient_id,appointment_id,amount,payment_status,payment_date) VALUES
(1,1,1500.00,'Paid','2025-01-10'),
(2,2,1800.00,'Paid','2025-03-12'),
(3,3,1500.00,'Paid','2025-06-20'),
(4,4,1200.00,'Pending',NULL),
(5,5,500.00,'Cancelled',NULL),
(1,6,1800.00,'Paid','2024-11-02'),
(6,7,1200.00,'Paid','2024-05-21'),
(2,8,1500.00,'Pending',NULL);

-- Convenient read-only reporting views.
CREATE VIEW vw_patient_risk AS
SELECT p.patient_id, p.name,
       COUNT(mr.record_id) AS medical_record_count,
       CASE WHEN COUNT(mr.record_id) > 5 THEN 'High'
            WHEN COUNT(mr.record_id) BETWEEN 3 AND 5 THEN 'Medium'
            ELSE 'Low' END AS patient_risk_level
FROM patients p LEFT JOIN medical_records mr ON mr.patient_id = p.patient_id
GROUP BY p.patient_id, p.name;

CREATE VIEW vw_department_revenue AS
SELECT dep.department_id, dep.department_name,
       COALESCE(SUM(CASE WHEN b.payment_status='Paid' THEN b.amount ELSE 0 END),0) AS paid_revenue
FROM departments dep
LEFT JOIN doctor_department dd ON dd.department_id=dep.department_id
LEFT JOIN appointments a ON a.doctor_id=dd.doctor_id
LEFT JOIN billing b ON b.appointment_id=a.appointment_id
GROUP BY dep.department_id, dep.department_name;

-- ---------------------------------------------------------------------------
-- Required tasks and example queries (all are non-destructive).
-- Uncomment a section to run it. Use a transaction for data changes.
-- ---------------------------------------------------------------------------

-- 1. CRUD examples
-- CREATE: INSERT INTO patients (name,dob,gender,phone_number,email,address)
--         VALUES ('Test Patient','1990-01-01','Other','9000000099','test@example.test','Pune');
-- READ:   SELECT * FROM patients WHERE patient_id=1;
-- UPDATE: UPDATE patients SET address='Pune, Maharashtra' WHERE patient_id=1;
-- DELETE: DELETE FROM appointments WHERE status='Cancelled'
--         AND appointment_date < CURRENT_DATE - INTERVAL 6 MONTH;
--         (Then delete dependent invoices only if policy permits; FK rules protect history.)

-- 2. WHERE, HAVING, LIMIT
-- Patients registered within the last year:
SELECT patient_id,name,registration_date FROM patients
WHERE registration_date >= CURRENT_DATE - INTERVAL 1 YEAR ORDER BY registration_date DESC;
-- Five patients with highest total paid invoices:
SELECT p.patient_id,p.name,SUM(b.amount) AS paid_total
FROM patients p JOIN billing b ON b.patient_id=p.patient_id
WHERE b.payment_status='Paid' GROUP BY p.patient_id,p.name
ORDER BY paid_total DESC LIMIT 5;
-- Doctors charging more than ₹1,000:
SELECT doctor_id,name,consultation_fee FROM doctors WHERE consultation_fee > 1000;

-- 3. AND, OR, NOT
SELECT * FROM appointments WHERE status='Scheduled' AND doctor_id=3;
SELECT * FROM doctors WHERE specialization='Cardiology' OR specialization='Neurology';
SELECT p.patient_id,p.name FROM patients p WHERE NOT EXISTS (
  SELECT 1 FROM appointments a WHERE a.patient_id=p.patient_id
    AND a.appointment_date >= CURRENT_DATE - INTERVAL 1 YEAR
    AND a.status <> 'Cancelled'
);

-- 4. ORDER BY, GROUP BY
SELECT doctor_id,name,specialization FROM doctors ORDER BY specialization,name;
SELECT d.doctor_id,d.name,COUNT(DISTINCT a.patient_id) AS patients_seen
FROM doctors d LEFT JOIN appointments a ON a.doctor_id=d.doctor_id AND a.status='Completed'
GROUP BY d.doctor_id,d.name ORDER BY patients_seen DESC;
SELECT department_name,paid_revenue FROM vw_department_revenue ORDER BY paid_revenue DESC;

-- 5. Aggregate functions
SELECT SUM(amount) AS total_paid_revenue FROM billing WHERE payment_status='Paid';
SELECT d.doctor_id,d.name,COUNT(DISTINCT a.patient_id) AS patients_seen
FROM doctors d LEFT JOIN appointments a ON a.doctor_id=d.doctor_id AND a.status='Completed'
GROUP BY d.doctor_id,d.name ORDER BY patients_seen DESC LIMIT 1;
SELECT AVG(consultation_fee) AS average_consultation_fee FROM doctors;
SELECT MAX(consultation_fee) AS highest_fee,MIN(consultation_fee) AS lowest_fee,COUNT(*) AS doctor_count FROM doctors;

-- 6. Keys and relationships are defined above: PKs on each entity, FKs for
-- patient/doctor/appointment links, unique email/invoice constraints, and the
-- doctor_department composite PK for the many-to-many relationship.

-- 7. JOINs: patient, doctor, appointment, invoice and treatment history
SELECT a.appointment_id,a.appointment_date,a.status,p.name AS patient,
       d.name AS doctor,d.specialization,b.amount,b.payment_status
FROM appointments a JOIN patients p ON p.patient_id=a.patient_id
JOIN doctors d ON d.doctor_id=a.doctor_id
LEFT JOIN billing b ON b.appointment_id=a.appointment_id
ORDER BY a.appointment_date DESC;
SELECT d.name AS doctor,dep.department_name
FROM doctors d JOIN doctor_department dd ON dd.doctor_id=d.doctor_id
JOIN departments dep ON dep.department_id=dd.department_id ORDER BY d.name;

-- 8. Subqueries
SELECT name,consultation_fee FROM doctors
WHERE consultation_fee > (SELECT AVG(consultation_fee) FROM doctors);
SELECT p.patient_id,p.name FROM patients p
WHERE EXISTS (SELECT 1 FROM medical_records mr WHERE mr.patient_id=p.patient_id);

-- 9. Date/time functions
SELECT appointment_id,appointment_date,DATE(appointment_date) AS appointment_day,
       YEAR(appointment_date) AS appointment_year,
       TIMESTAMPDIFF(YEAR,p.dob,CURRENT_DATE) AS patient_age
FROM appointments a JOIN patients p ON p.patient_id=a.patient_id;
SELECT DATE_FORMAT(payment_date,'%Y-%m') AS payment_month,SUM(amount) AS paid_revenue
FROM billing WHERE payment_status='Paid' GROUP BY DATE_FORMAT(payment_date,'%Y-%m')
ORDER BY payment_month;

-- 10. String functions
SELECT patient_id,UPPER(name) AS name_upper,LOWER(email) AS normalized_email,
       CONCAT(name,' (',patient_id,')') AS display_name,
       CHAR_LENGTH(name) AS name_length
FROM patients;

-- 11. Window functions (MySQL 8+)
SELECT d.doctor_id,d.name,COUNT(DISTINCT a.patient_id) AS patients_treated,
       RANK() OVER (ORDER BY COUNT(DISTINCT a.patient_id) DESC) AS patient_rank
FROM doctors d LEFT JOIN appointments a
  ON a.doctor_id=d.doctor_id AND a.status='Completed'
GROUP BY d.doctor_id,d.name;
SELECT DATE_FORMAT(payment_date,'%Y-%m') AS payment_month,
       SUM(amount) AS monthly_revenue,
       SUM(SUM(amount)) OVER (ORDER BY DATE_FORMAT(payment_date,'%Y-%m')) AS running_revenue
FROM billing WHERE payment_status='Paid'
GROUP BY DATE_FORMAT(payment_date,'%Y-%m') ORDER BY payment_month;
SELECT appointment_id,patient_id,appointment_date,
       COUNT(*) OVER (ORDER BY appointment_date,appointment_id) AS running_appointment_count
FROM appointments;

-- 12. CASE expressions: risk level and doctor experience category
SELECT * FROM vw_patient_risk ORDER BY medical_record_count DESC,name;
SELECT doctor_id,name,years_experience,
       CASE WHEN years_experience > 15 THEN 'Senior'
            WHEN years_experience BETWEEN 5 AND 15 THEN 'Mid-Level'
            ELSE 'Junior' END AS experience_category
FROM doctors ORDER BY years_experience DESC;

-- Reusable transactional update example:
-- START TRANSACTION;
-- UPDATE billing SET payment_status='Paid',payment_date=CURRENT_DATE
-- WHERE invoice_id=4 AND payment_status='Pending';
-- COMMIT;
