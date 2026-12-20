-- =====================================================
-- Hospital Management System : schema.sql
-- 25 tables, MySQL 8 / MariaDB 10.4+ (XAMPP) compatible
-- Run this whole file once. It recreates hms_db from scratch.
-- =====================================================

DROP DATABASE IF EXISTS hms_db;
CREATE DATABASE hms_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hms_db;

-- ---------- 1. Hospital structure ----------

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    location      VARCHAR(100)
);

CREATE TABLE specializations (
    specialization_id INT AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE rooms (
    room_id       INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    room_number   VARCHAR(10) NOT NULL UNIQUE,
    room_type     ENUM('General','Private','ICU','Operation Theatre') NOT NULL DEFAULT 'General',
    daily_charge  DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (daily_charge >= 0),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE beds (
    bed_id     INT AUTO_INCREMENT PRIMARY KEY,
    room_id    INT NOT NULL,
    bed_number VARCHAR(10) NOT NULL,
    status     ENUM('Available','Occupied','Maintenance') NOT NULL DEFAULT 'Available',
    UNIQUE (room_id, bed_number),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
);

-- ---------- 2. Users and staff ----------

CREATE TABLE users (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('admin','doctor','nurse','staff') NOT NULL,
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE doctors (
    doctor_id        INT AUTO_INCREMENT PRIMARY KEY,
    user_id          INT NOT NULL UNIQUE,
    department_id    INT NOT NULL,
    specialization_id INT NOT NULL,
    first_name       VARCHAR(50) NOT NULL,
    last_name        VARCHAR(50) NOT NULL,
    phone            VARCHAR(20),
    license_no       VARCHAR(30) NOT NULL UNIQUE,
    consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (consultation_fee >= 0),
    FOREIGN KEY (user_id)           REFERENCES users(user_id),
    FOREIGN KEY (department_id)     REFERENCES departments(department_id),
    FOREIGN KEY (specialization_id) REFERENCES specializations(specialization_id)
);

CREATE TABLE nurses (
    nurse_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL UNIQUE,
    department_id INT NOT NULL,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    phone         VARCHAR(20),
    FOREIGN KEY (user_id)       REFERENCES users(user_id),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE staff (
    staff_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL UNIQUE,
    department_id INT NOT NULL,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    job_title     VARCHAR(50) NOT NULL,   -- e.g. Receptionist, Lab Technician, Cashier
    phone         VARCHAR(20),
    FOREIGN KEY (user_id)       REFERENCES users(user_id),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- ---------- 3. Patients and insurance ----------

CREATE TABLE insurance_providers (
    insurance_id     INT AUTO_INCREMENT PRIMARY KEY,
    provider_name    VARCHAR(100) NOT NULL UNIQUE,
    phone            VARCHAR(20),
    coverage_percent DECIMAL(5,2) NOT NULL DEFAULT 0
                     CHECK (coverage_percent BETWEEN 0 AND 100)
);

CREATE TABLE patients (
    patient_id    INT AUTO_INCREMENT PRIMARY KEY,
    insurance_id  INT NULL,
    policy_no     VARCHAR(30),
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    gender        ENUM('Male','Female','Other') NOT NULL,
    date_of_birth DATE NOT NULL,
    phone         VARCHAR(20),
    blood_group   ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    address       VARCHAR(255),
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (insurance_id) REFERENCES insurance_providers(insurance_id) ON DELETE SET NULL
);

-- ---------- 4. Appointments and visits ----------

CREATE TABLE appointments (
    appointment_id       INT AUTO_INCREMENT PRIMARY KEY,
    patient_id           INT NOT NULL,
    doctor_id            INT NOT NULL,
    appointment_datetime DATETIME NOT NULL,
    status               ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
    reason               VARCHAR(255),
    UNIQUE (doctor_id, appointment_datetime),   -- no double booking of a doctor
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id)
);

CREATE TABLE visits (
    visit_id       INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,         -- one appointment leads to one visit
    patient_id     INT NOT NULL,
    doctor_id      INT NOT NULL,
    visit_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    symptoms       TEXT,
    notes          TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    FOREIGN KEY (patient_id)     REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id)      REFERENCES doctors(doctor_id)
);

CREATE TABLE diagnoses (
    diagnosis_id   INT AUTO_INCREMENT PRIMARY KEY,
    visit_id       INT NOT NULL,
    diagnosis_name VARCHAR(150) NOT NULL,
    severity       ENUM('Mild','Moderate','Severe','Critical') NOT NULL DEFAULT 'Mild',
    FOREIGN KEY (visit_id) REFERENCES visits(visit_id) ON DELETE CASCADE
);

-- ---------- 5. Medicines and prescriptions ----------

CREATE TABLE medicines (
    medicine_id  INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    generic_name VARCHAR(100),
    dosage_form  ENUM('Tablet','Capsule','Syrup','Injection','Ointment','Drops') NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id        INT NOT NULL,
    issued_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes           VARCHAR(255),
    FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
);

CREATE TABLE prescription_items (
    item_id         INT AUTO_INCREMENT PRIMARY KEY,
    prescription_id INT NOT NULL,
    medicine_id     INT NOT NULL,
    dosage          VARCHAR(50) NOT NULL,       -- e.g. 500mg
    frequency       VARCHAR(50) NOT NULL,       -- e.g. 1+0+1
    duration_days   INT NOT NULL CHECK (duration_days > 0),
    quantity        INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id)     REFERENCES medicines(medicine_id)
);

-- ---------- 6. Laboratory ----------

CREATE TABLE lab_tests (
    test_id      INT AUTO_INCREMENT PRIMARY KEY,
    test_name    VARCHAR(100) NOT NULL UNIQUE,
    price        DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    normal_range VARCHAR(100)
);

CREATE TABLE lab_orders (
    lab_order_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id     INT NOT NULL,
    test_id      INT NOT NULL,
    ordered_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       ENUM('Ordered','Sample Collected','Completed','Cancelled') NOT NULL DEFAULT 'Ordered',
    FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
    FOREIGN KEY (test_id)  REFERENCES lab_tests(test_id)
);

CREATE TABLE lab_results (
    result_id     INT AUTO_INCREMENT PRIMARY KEY,
    lab_order_id  INT NOT NULL UNIQUE,          -- one result per order
    technician_id INT NOT NULL,                 -- a staff member (lab technician)
    result_value  VARCHAR(100) NOT NULL,
    remarks       VARCHAR(255),
    reported_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (lab_order_id)  REFERENCES lab_orders(lab_order_id),
    FOREIGN KEY (technician_id) REFERENCES staff(staff_id)
);

-- ---------- 7. Admissions ----------

CREATE TABLE admissions (
    admission_id       INT AUTO_INCREMENT PRIMARY KEY,
    patient_id         INT NOT NULL,
    bed_id             INT NOT NULL,
    doctor_id          INT NOT NULL,
    admit_datetime     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    discharge_datetime DATETIME NULL,
    reason             VARCHAR(255),
    status             ENUM('Admitted','Discharged') NOT NULL DEFAULT 'Admitted',
    CHECK (discharge_datetime IS NULL OR discharge_datetime >= admit_datetime),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (bed_id)     REFERENCES beds(bed_id),
    FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id)
);

-- ---------- 8. Pharmacy stock ----------

CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    phone       VARCHAR(20),
    email       VARCHAR(100)
);

CREATE TABLE medicine_stock (
    stock_id       INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id    INT NOT NULL,
    supplier_id    INT NOT NULL,
    batch_no       VARCHAR(30) NOT NULL,
    quantity       INT NOT NULL CHECK (quantity >= 0),
    expiry_date    DATE NOT NULL,
    purchase_price DECIMAL(10,2) NOT NULL CHECK (purchase_price >= 0),
    UNIQUE (medicine_id, batch_no),
    FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- ---------- 9. Billing ----------

CREATE TABLE bills (
    bill_id      INT AUTO_INCREMENT PRIMARY KEY,
    patient_id   INT NOT NULL,
    visit_id     INT NULL,
    admission_id INT NULL,
    bill_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    status       ENUM('Unpaid','Partial','Paid') NOT NULL DEFAULT 'Unpaid',
    CHECK (visit_id IS NOT NULL OR admission_id IS NOT NULL),  -- a bill is for a visit or an admission
    FOREIGN KEY (patient_id)   REFERENCES patients(patient_id),
    FOREIGN KEY (visit_id)     REFERENCES visits(visit_id),
    FOREIGN KEY (admission_id) REFERENCES admissions(admission_id)
);

CREATE TABLE bill_items (
    bill_item_id INT AUTO_INCREMENT PRIMARY KEY,
    bill_id      INT NOT NULL,
    item_type    ENUM('Consultation','Room','Medicine','Lab Test','Other') NOT NULL,
    description  VARCHAR(150) NOT NULL,
    quantity     INT NOT NULL CHECK (quantity > 0),
    unit_price   DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    line_total   DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id) ON DELETE CASCADE
);

CREATE TABLE payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    bill_id        INT NOT NULL,
    received_by    INT NOT NULL,                -- a staff member (cashier)
    amount         DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    payment_method ENUM('Cash','Card','Mobile Banking','Insurance') NOT NULL,
    paid_at        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (bill_id)     REFERENCES bills(bill_id),
    FOREIGN KEY (received_by) REFERENCES staff(staff_id)
);

-- ---------- 10. Extra indexes for search speed ----------

CREATE INDEX idx_patients_phone      ON patients(phone);
CREATE INDEX idx_patients_name       ON patients(last_name, first_name);
CREATE INDEX idx_appointments_date   ON appointments(appointment_datetime);
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_visits_patient      ON visits(patient_id);
CREATE INDEX idx_admissions_status   ON admissions(status);
CREATE INDEX idx_stock_expiry        ON medicine_stock(expiry_date);
CREATE INDEX idx_bills_status        ON bills(status);

-- Quick check: should list 25 tables
-- SHOW TABLES;
