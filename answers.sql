-- ============================================================================
-- clinic_booking_system.sql
-- Complete SQL file for "Clinic Booking System"
-- Creates database, tables, constraints, sample data, and example queries
-- ============================================================================

-- Clean start for re-runs
DROP DATABASE IF EXISTS clinic_booking_system;
CREATE DATABASE clinic_booking_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_booking_system;

-- ===========================
-- Table: specializations
-- (list of medical specializations)
-- ===========================
CREATE TABLE specializations (
    specialization_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

-- ===========================
-- Table: doctors
-- (basic doctor info)
-- ===========================
DROP TABLE IF EXISTS doctors;

CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    hire_date DATE DEFAULT NULL,
    notes TEXT,
    primary_specialization_id INT NULL,
    CONSTRAINT fk_doctors_primary_spec FOREIGN KEY (primary_specialization_id)
        REFERENCES specializations(specialization_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===========================
-- Table: doctor_specializations
-- (many-to-many: doctors <-> specializations)
-- A doctor can have multiple specializations and a specialization can belong to many doctors.
-- ===========================
DROP TABLE IF EXISTS doctor_specializations;

CREATE TABLE doctor_specializations (
    doctor_id INT NOT NULL,
    specialization_id INT NOT NULL,
    assigned_date DATE DEFAULT NULL,
    PRIMARY KEY (doctor_id, specialization_id),
    CONSTRAINT fk_ds_doctor FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ds_spec FOREIGN KEY (specialization_id)
        REFERENCES specializations(specialization_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;


-- ===========================
-- Table: patients
-- (basic patient info)
-- ===========================
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    date_of_birth DATE,
    gender ENUM('Male','Female','Other') DEFAULT 'Other',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ===========================
-- Table: patient_profiles
-- (One-to-One with patients: additional sensitive or extended info)
-- Enforce one-to-one by making patient_id UNIQUE and a FK to patients.
-- ===========================
CREATE TABLE patient_profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL UNIQUE,
    nhs_number VARCHAR(50) UNIQUE, -- example insurance/identifier
    blood_group VARCHAR(5),
    chronic_conditions TEXT,
    emergency_contact_name VARCHAR(150),
    emergency_contact_phone VARCHAR(20),
    CONSTRAINT fk_profile_patient FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===========================
-- Table: rooms
-- (clinic rooms where appointments take place)
-- ===========================
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    floor VARCHAR(10),
    notes VARCHAR(255)
) ENGINE=InnoDB;

-- ===========================
-- Table: appointments
-- (linking patients and doctors; one-to-many relationships)
-- ===========================
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    room_id INT,
    appointment_start DATETIME NOT NULL,
    appointment_end DATETIME NOT NULL,
    status ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
    reason VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appointment_patient FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_appointment_doctor FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_appointment_room FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    -- ensure an appointment's end is after start (enforced by CHECK where supported)
    CONSTRAINT chk_appointment_times CHECK (appointment_end > appointment_start)
) ENGINE=InnoDB;

-- ===========================
-- Table: payments
-- (one-to-one with appointments: each appointment may have one payment record)
-- To enforce one-to-one, appointment_id is UNIQUE.
-- ===========================
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    method ENUM('Cash','Card','Mobile Money','Insurance') NOT NULL,
    transaction_reference VARCHAR(100),
    CONSTRAINT fk_payment_appointment FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===========================
-- Table: prescriptions
-- (one appointment can generate multiple prescriptions)
-- ===========================
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    issued_by_doctor_id INT NOT NULL,
    medication VARCHAR(255) NOT NULL,
    dosage VARCHAR(100),
    instructions TEXT,
    issued_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_presc_appointment FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_presc_doctor FOREIGN KEY (issued_by_doctor_id)
        REFERENCES doctors(doctor_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===========================
-- Optional: audit table for appointment changes (simple example)
-- ===========================
CREATE TABLE appointment_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(150),
    change_note TEXT,
    CONSTRAINT fk_audit_appointment FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===========================
-- Sample Data Inserts
-- ===========================

-- Specializations
INSERT INTO specializations (name, description) VALUES
('Cardiology','Heart and circulatory system'),
('Pediatrics','Children health care'),
('Dermatology','Skin related treatments'),
('General Medicine','General outpatient care'),
('Orthopedics','Bones and muscles');

-- Rooms
INSERT INTO rooms (name, floor, notes) VALUES
('Consultation 1','Ground','General consult room'),
('Consultation 2','Ground','General consult room'),
('Pediatrics Room','First','Child-friendly room'),
('Minor Procedures','First','Equipped for minor procedures');

-- Doctors
INSERT INTO doctors (first_name, last_name, email, phone, primary_specialization_id, notes) VALUES
('John','Smith','john.smith@clinic.com','0712345678',1,'Senior Cardiologist'),
('Alice','Brown','alice.brown@clinic.com','0723456789',2,'Pediatrics lead'),
('Mark','Wilson','mark.wilson@clinic.com','0734567890',3,'Dermatology specialist'),
('Jane','Doe','jane.doe@clinic.com','0745678901',4,'General Practitioner'),
('Peter','Ngugi','peter.ngugi@clinic.com','0791122334',5,'Orthopedics');

-- Doctor <-> Specializations (many-to-many)
INSERT INTO doctor_specializations (doctor_id, specialization_id) VALUES
(1,1),
(1,4),  -- doctor John Smith also does general medicine occasionally
(2,2),
(3,3),
(4,4),
(5,5),
(5,4);  -- doctor Peter Ngugi also covers general medicine

-- Patients
INSERT INTO patients (first_name, last_name, email, phone, date_of_birth, gender) VALUES
('Michael','Johnson','michael.johnson@gmail.com','0756789012','1990-05-15','Male'),
('Sarah','Williams','sarah.williams@gmail.com','0767890123','1985-08-20','Female'),
('David','Kim','david.kim@gmail.com','0778901234','2000-01-10','Male'),
('Amina','Otieno','amina.otieno@example.com','0789001122','1995-03-05','Female');

-- Patient Profiles (one-to-one)
INSERT INTO patient_profiles (patient_id, nhs_number, blood_group, chronic_conditions, emergency_contact_name, emergency_contact_phone) VALUES
(1,'NHS-0001','O+','Hypertension','Jane Johnson','0700111222'),
(2,'NHS-0002','A-','Diabetes','John Williams','0700222333'),
(4,'NHS-0004','B+','Asthma','Fatuma Otieno','0700333444');

-- Appointments
INSERT INTO appointments (patient_id, doctor_id, room_id, appointment_start, appointment_end, status, reason) VALUES
(1, 1, 1, '2025-09-20 10:00:00', '2025-09-20 10:30:00', 'Scheduled', 'Follow-up for BP'),
(2, 2, 3, '2025-09-21 14:30:00', '2025-09-21 14:50:00', 'Completed', 'Child vaccination'),
(3, 3, 2, '2025-09-22 09:15:00', '2025-09-22 09:35:00', 'Cancelled', 'Skin rash consult'),
(1, 4, 1, '2025-09-23 11:45:00', '2025-09-23 12:05:00', 'Scheduled', 'General check-up'),
(4, 5, 4, '2025-09-24 13:00:00', '2025-09-24 13:30:00', 'Scheduled', 'Knee pain');

-- Payments (one-to-one with appointments; appointment 2 and 5 paid)
INSERT INTO payments (appointment_id, amount, method, transaction_reference) VALUES
(2, 3500.00, 'Card', 'TXN-20250921-001'),
(5, 5000.00, 'Mobile Money', 'MM-20250924-1234');

-- Prescriptions (multiple prescriptions per appointment allowed)
INSERT INTO prescriptions (appointment_id, issued_by_doctor_id, medication, dosage, instructions) VALUES
(2, 2, 'Paracetamol', '500 mg', 'Take 1 tablet every 6 hours as needed for fever'),
(4, 4, 'Multivitamin', '1 tablet', 'Once daily with food');

-- Appointment audit example
INSERT INTO appointment_audit (appointment_id, changed_by, change_note) VALUES
(1, 'receptionist_1', 'Created appointment'),
(1, 'receptionist_2', 'Rescheduled time to 10:00');

-- ===========================
-- Example Queries (for testing)
-- ===========================

-- 1) List all appointments with patient, doctor, room and payment status
SELECT a.appointment_id, a.appointment_start, a.appointment_end, a.status,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
       r.name AS room_name,
       CASE WHEN pay.payment_id IS NULL THEN 'Unpaid' ELSE 'Paid' END AS payment_status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
LEFT JOIN rooms r ON a.room_id = r.room_id
LEFT JOIN payments pay ON a.appointment_id = pay.appointment_id
ORDER BY a.appointment_start;

-- 2) Doctors and their specializations (show both primary and additional)
SELECT d.doctor_id,
       CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
       s_primary.name AS primary_specialization,
       GROUP_CONCAT(DISTINCT s_extra.name SEPARATOR ', ') AS other_specializations
FROM doctors d
LEFT JOIN specializations s_primary ON d.primary_specialization_id = s_primary.specialization_id
LEFT JOIN doctor_specializations ds ON d.doctor_id = ds.doctor_id
LEFT JOIN specializations s_extra ON ds.specialization_id = s_extra.specialization_id
GROUP BY d.doctor_id, doctor_name, primary_specialization;

-- 3) Patients with profile info (one-to-one)
SELECT p.patient_id, CONCAT(p.first_name,' ',p.last_name) AS patient_name, pf.nhs_number, pf.blood_group, pf.chronic_conditions
FROM patients p
LEFT JOIN patient_profiles pf ON p.patient_id = pf.patient_id;

-- 4) Find overlapping appointments for a doctor (simple check)
SELECT a1.appointment_id AS appt1, a2.appointment_id AS appt2, a1.doctor_id
FROM appointments a1
JOIN appointments a2 ON a1.doctor_id = a2.doctor_id
    AND a1.appointment_id < a2.appointment_id
    AND a1.appointment_start < a2.appointment_end
    AND a2.appointment_start < a1.appointment_end;

-- 5) Total revenue by payment method
SELECT method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM payments
GROUP BY method;

-- ============================================================================
-- End of file
-- ============================================================================
