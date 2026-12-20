-- =====================================================
-- Hospital Management System : data.sql
-- Sample data for all 25 tables.
-- Run AFTER schema.sql, and run it only ONCE.
-- (To run it again, re-run schema.sql first: it rebuilds empty tables.)
-- =====================================================

USE hms_db;

-- ---------- departments (7) ----------
INSERT INTO departments (name, location) VALUES
('Cardiology',       'Building A, Floor 3'),
('Neurology',        'Building A, Floor 4'),
('Pediatrics',       'Building B, Floor 5'),
('Orthopedics',      'Building B, Floor 2'),
('General Medicine', 'Building A, Floor 1'),
('Administration',   'Main Block, Ground Floor'),
('Pathology',        'Building C, Ground Floor');

-- ---------- specializations (5) ----------
INSERT INTO specializations (name) VALUES
('Cardiologist'),
('Neurologist'),
('Pediatrician'),
('Orthopedic Surgeon'),
('General Physician');

-- ---------- rooms (8) ----------
INSERT INTO rooms (department_id, room_number, room_type, daily_charge) VALUES
(5, 'G-101',  'General',           1000.00),
(5, 'G-102',  'General',           1000.00),
(4, 'O-201',  'Private',           3000.00),
(1, 'C-301',  'Private',           3500.00),
(1, 'ICU-1',  'ICU',               8000.00),
(2, 'N-401',  'Private',           3000.00),
(3, 'P-501',  'General',           1200.00),
(4, 'OT-1',   'Operation Theatre', 10000.00);

-- ---------- beds (12) ----------
-- Beds 5, 6, 7 are occupied by the patients who are currently admitted.
INSERT INTO beds (room_id, bed_number, status) VALUES
(1, 'B1', 'Available'),     -- 1
(1, 'B2', 'Available'),     -- 2
(2, 'B1', 'Available'),     -- 3
(2, 'B2', 'Available'),     -- 4
(3, 'B1', 'Occupied'),      -- 5
(4, 'B1', 'Occupied'),      -- 6
(5, 'B1', 'Occupied'),      -- 7
(5, 'B2', 'Available'),     -- 8
(6, 'B1', 'Available'),     -- 9
(7, 'B1', 'Available'),     -- 10
(7, 'B2', 'Maintenance'),   -- 11
(1, 'B3', 'Available');     -- 12

-- ---------- users (18) ----------
-- Placeholder hashes. Real logins would use PHP password_hash().
INSERT INTO users (username, password_hash, role, is_active) VALUES
('admin',          '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder1', 'admin',  TRUE),   -- 1
('dr.rahim',       '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder2', 'doctor', TRUE),   -- 2
('dr.nusrat',      '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder3', 'doctor', TRUE),   -- 3
('dr.kamal',       '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder4', 'doctor', TRUE),   -- 4
('dr.farzana',     '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder5', 'doctor', TRUE),   -- 5
('dr.mahbub',      '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder6', 'doctor', TRUE),   -- 6
('dr.sabina',      '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder7', 'doctor', TRUE),   -- 7
('dr.tanvir',      '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder8', 'doctor', TRUE),   -- 8
('dr.imran',       '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder9', 'doctor', FALSE),  -- 9 (inactive account)
('nurse.salma',    '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder10', 'nurse', TRUE),   -- 10
('nurse.rima',     '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder11', 'nurse', TRUE),   -- 11
('nurse.joli',     '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder12', 'nurse', TRUE),   -- 12
('nurse.mitu',     '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder13', 'nurse', TRUE),   -- 13
('reception.lina', '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder14', 'staff', TRUE),   -- 14
('cashier.babul',  '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder15', 'staff', TRUE),   -- 15
('cashier.shumi',  '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder16', 'staff', TRUE),   -- 16
('lab.rubel',      '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder17', 'staff', TRUE),   -- 17
('lab.sumaiya',    '$2y$10$placeholderplaceholderplaceholderplaceholderplaceholder18', 'staff', TRUE);   -- 18

-- ---------- doctors (8) ----------
INSERT INTO doctors (user_id, department_id, specialization_id, first_name, last_name, phone, license_no, consultation_fee) VALUES
(2, 1, 1, 'Rahim',   'Uddin',    '01711000001', 'BMDC-A-10001', 1500.00),   -- 1
(3, 1, 1, 'Nusrat',  'Jahan',    '01711000002', 'BMDC-A-10002', 1200.00),   -- 2
(4, 2, 2, 'Kamal',   'Hossain',  '01711000003', 'BMDC-A-10003', 1500.00),   -- 3
(5, 3, 3, 'Farzana', 'Akter',    '01711000004', 'BMDC-A-10004', 1000.00),   -- 4
(6, 4, 4, 'Mahbub',  'Alam',     '01711000005', 'BMDC-A-10005', 1300.00),   -- 5
(7, 5, 5, 'Sabina',  'Yasmin',   '01711000006', 'BMDC-A-10006',  800.00),   -- 6
(8, 5, 5, 'Tanvir',  'Ahmed',    '01711000007', 'BMDC-A-10007',  800.00),   -- 7
(9, 3, 3, 'Imran',   'Chowdhury','01711000008', 'BMDC-A-10008', 1000.00);   -- 8

-- ---------- nurses (4) ----------
INSERT INTO nurses (user_id, department_id, first_name, last_name, phone) VALUES
(10, 1, 'Salma', 'Khatun',  '01811000001'),
(11, 3, 'Rima',  'Sultana', '01811000002'),
(12, 4, 'Joli',  'Begum',   '01811000003'),
(13, 5, 'Mitu',  'Akter',   '01811000004');

-- ---------- staff (5) ----------
INSERT INTO staff (user_id, department_id, first_name, last_name, job_title, phone) VALUES
(14, 6, 'Lina',    'Parvin',  'Receptionist',   '01911000001'),   -- 1
(15, 6, 'Babul',   'Mia',     'Cashier',        '01911000002'),   -- 2
(16, 6, 'Shumi',   'Rahman',  'Cashier',        '01911000003'),   -- 3
(17, 7, 'Rubel',   'Hasan',   'Lab Technician', '01911000004'),   -- 4
(18, 7, 'Sumaiya', 'Islam',   'Lab Technician', '01911000005');   -- 5

-- ---------- insurance_providers (4) ----------
INSERT INTO insurance_providers (provider_name, phone, coverage_percent) VALUES
('Green Delta Insurance', '09611000001', 70.00),
('Pragati Life Insurance','09611000002', 60.00),
('Popular Life Insurance','09611000003', 50.00),
('Sadharan Bima',         '09611000004', 80.00);

-- ---------- patients (15) ----------
INSERT INTO patients (insurance_id, policy_no, first_name, last_name, gender, date_of_birth, phone, blood_group, address) VALUES
(1,    'GD-100231', 'Abdul',   'Karim',    'Male',   '1975-03-12', '01512000001', 'O+',  'Mirpur, Dhaka'),            -- 1
(NULL, NULL,        'Shirin',  'Akter',    'Female', '1988-07-21', '01512000002', 'B+',  'Mymensingh Sadar'),         -- 2
(2,    'PL-200145', 'Rafi',    'Islam',    'Male',   '2018-05-09', '01512000003', 'A+',  'Sarishabari, Jamalpur'),    -- 3
(NULL, NULL,        'Jamal',   'Uddin',    'Male',   '1969-11-30', '01512000004', 'B-',  'Tangail Sadar'),            -- 4
(NULL, NULL,        'Mim',     'Chowdhury','Female', '1995-02-14', '01512000005', 'O+',  'Uttara, Dhaka'),            -- 5
(3,    'PO-300982', 'Anwar',   'Hossain',  'Male',   '1960-09-05', '01512000006', 'AB+', 'Netrokona Sadar'),          -- 6
(NULL, NULL,        'Rokeya',  'Begum',    'Female', '1972-01-25', '01512000007', 'A+',  'Bhaluka, Mymensingh'),      -- 7
(1,    'GD-100877', 'Tasnim',  'Rahman',   'Female', '1991-06-18', '01512000008', 'O-',  'Gulshan, Dhaka'),           -- 8
(4,    'SB-400556', 'Habib',   'Khan',     'Male',   '1980-12-02', '01512000009', 'B+',  'Kishoreganj Sadar'),        -- 9
(NULL, NULL,        'Sohel',   'Rana',     'Male',   '1985-04-27', '01512000010', 'A-',  'Gazipur Chowrasta'),        -- 10
(2,    'PL-200146', 'Anika',   'Tabassum', 'Female', '2023-08-15', '01512000011', 'O+',  'Sarishabari, Jamalpur'),    -- 11
(NULL, NULL,        'Mahmuda', 'Khatun',   'Female', '1978-10-10', '01512000012', 'AB-', 'Muktagacha, Mymensingh'),   -- 12
(NULL, NULL,        'Fahim',   'Ahmed',    'Male',   '2001-03-03', '01512000013', 'B+',  'Dhanmondi, Dhaka'),         -- 13
(NULL, NULL,        'Jesmin',  'Ara',      'Female', '1983-08-29', '01512000014', NULL,  'Trishal, Mymensingh'),      -- 14
(4,    'SB-400912', 'Nasir',   'Uddin',    'Male',   '1955-05-20', '01512000015', 'A+',  'Jamalpur Sadar');           -- 15

-- ---------- appointments (20) ----------
INSERT INTO appointments (patient_id, doctor_id, appointment_datetime, status, reason) VALUES
(1,  1, '2026-11-02 10:00:00', 'Completed', 'Chest pain'),                 -- 1
(2,  3, '2026-11-03 11:00:00', 'Completed', 'Recurring headache'),         -- 2
(3,  4, '2026-11-05 09:30:00', 'Completed', 'Fever in child'),             -- 3
(4,  5, '2026-11-07 14:00:00', 'Completed', 'Knee pain'),                  -- 4
(5,  6, '2026-11-10 10:30:00', 'Completed', 'Cough and cold'),             -- 5
(6,  2, '2026-11-12 12:00:00', 'Completed', 'High blood pressure'),        -- 6
(7,  7, '2026-11-15 09:00:00', 'Completed', 'Diabetes follow-up'),         -- 7
(8,  3, '2026-11-18 15:00:00', 'Completed', 'Migraine'),                   -- 8
(9,  1, '2026-11-20 10:00:00', 'Completed', 'Palpitations'),               -- 9
(10, 5, '2026-11-24 11:30:00', 'Completed', 'Fracture follow-up'),         -- 10
(11, 8, '2026-11-28 09:30:00', 'Completed', 'Vaccination consultation'),   -- 11
(12, 6, '2026-12-01 13:00:00', 'Completed', 'Abdominal pain'),             -- 12
(13, 4, '2026-12-03 10:00:00', 'Cancelled', 'Routine checkup'),            -- 13
(14, 7, '2026-12-05 16:00:00', 'No-Show',   'Back pain'),                  -- 14
(15, 2, '2026-12-08 11:00:00', 'Cancelled', 'ECG review'),                 -- 15
(1,  1, '2026-12-21 10:00:00', 'Scheduled', 'Follow-up'),                  -- 16
(3,  4, '2026-12-21 11:00:00', 'Scheduled', 'Follow-up after fever'),      -- 17
(5,  6, '2026-12-22 09:30:00', 'Scheduled', 'Cough follow-up'),            -- 18
(9,  1, '2026-12-23 10:30:00', 'Scheduled', 'ECG'),                        -- 19
(15, 2, '2026-12-24 12:00:00', 'Scheduled', 'Rescheduled ECG review');     -- 20

-- ---------- visits (12, one per completed appointment) ----------
INSERT INTO visits (appointment_id, patient_id, doctor_id, visit_datetime, symptoms, notes) VALUES
(1,  1, 1, '2026-11-02 10:05:00', 'Chest tightness on exertion',        'ECG done. Advised lipid profile and CBC.'),
(2,  2, 3, '2026-11-03 11:05:00', 'Throbbing headache, nausea',         'No neurological deficit.'),
(3,  3, 4, '2026-11-05 09:35:00', 'High fever for 3 days, body ache',   'Advised rest, fluids, CBC.'),
(4,  4, 5, '2026-11-07 14:05:00', 'Right knee pain on walking',         'X-ray shows joint space narrowing.'),
(5,  5, 6, '2026-11-10 10:35:00', 'Cough, runny nose, sore throat',     'Mild throat congestion.'),
(6,  6, 2, '2026-11-12 12:05:00', 'Headache, BP 160/100',               'Started antihypertensive. Creatinine ordered.'),
(7,  7, 7, '2026-11-15 09:05:00', 'Increased thirst, frequent urination','Blood sugar tests ordered.'),
(8,  8, 3, '2026-11-18 15:05:00', 'Headache with visual aura',          'MRI not required at this stage.'),
(9,  9, 1, '2026-11-20 10:05:00', 'Irregular heartbeat, dizziness',     'Holter monitoring advised. Lipid profile ordered.'),
(10, 10,5, '2026-11-24 11:35:00', 'Follow-up of forearm fracture',      'Healing well. Continue pain relief.'),
(11, 11,8, '2026-11-28 09:35:00', 'Routine immunization query',         'Growth normal. Vaccine schedule explained.'),
(12, 12,6, '2026-12-01 13:05:00', 'Upper abdominal pain, acidity',      'CBC and urine test ordered.');

-- ---------- diagnoses (13) ----------
INSERT INTO diagnoses (visit_id, diagnosis_name, severity) VALUES
(1,  'Unstable angina',                    'Moderate'),
(1,  'Dyslipidemia',                       'Mild'),
(2,  'Migraine',                           'Mild'),
(3,  'Viral fever',                        'Mild'),
(4,  'Osteoarthritis of knee',             'Moderate'),
(5,  'Upper respiratory tract infection',  'Mild'),
(6,  'Hypertension',                       'Moderate'),
(7,  'Type 2 diabetes mellitus',           'Moderate'),
(8,  'Migraine with aura',                 'Moderate'),
(9,  'Cardiac arrhythmia',                 'Severe'),
(10, 'Healing forearm fracture',           'Moderate'),
(11, 'Routine immunization',               'Mild'),
(12, 'Acute gastritis',                    'Mild');

-- ---------- medicines (12) ----------
INSERT INTO medicines (name, generic_name, dosage_form, unit_price) VALUES
('Napa 500',      'Paracetamol',  'Tablet',     2.00),    -- 1
('Moxacil 500',   'Amoxicillin',  'Capsule',   12.00),    -- 2
('Seclo 20',      'Omeprazole',   'Capsule',    6.00),    -- 3
('Glucomin 500',  'Metformin',    'Tablet',     5.00),    -- 4
('Amdocal 5',     'Amlodipine',   'Tablet',     4.50),    -- 5
('Atova 10',      'Atorvastatin', 'Tablet',    10.00),    -- 6
('Ecosprin 75',   'Aspirin',      'Tablet',     1.50),    -- 7
('Brufen 400',    'Ibuprofen',    'Tablet',     3.00),    -- 8
('Alatrol',       'Cetirizine',   'Tablet',     2.50),    -- 9
('Napa Syrup',    'Paracetamol',  'Syrup',     60.00),    -- 10
('Ceftron 1g',    'Ceftriaxone',  'Injection',150.00),    -- 11
('Flexi Gel',     'Diclofenac',   'Ointment',  90.00);    -- 12

-- ---------- prescriptions (11) ----------
INSERT INTO prescriptions (visit_id, issued_at, notes) VALUES
(1,  '2026-11-02 10:30:00', 'Take regularly. Review after lab results.'),
(2,  '2026-11-03 11:30:00', 'Avoid bright light during attacks.'),
(3,  '2026-11-05 10:00:00', 'Plenty of fluids.'),
(4,  '2026-11-07 14:30:00', 'Weight reduction advised.'),
(5,  '2026-11-10 11:00:00', NULL),
(6,  '2026-11-12 12:30:00', 'Low salt diet.'),
(7,  '2026-11-15 09:30:00', 'Diet control. Recheck in 1 month.'),
(8,  '2026-11-18 15:30:00', NULL),
(9,  '2026-11-20 10:30:00', 'Avoid caffeine.'),
(10, '2026-11-24 12:00:00', NULL),
(12, '2026-12-01 13:30:00', 'Avoid spicy food.');

-- ---------- prescription_items (18) ----------
INSERT INTO prescription_items (prescription_id, medicine_id, dosage, frequency, duration_days, quantity) VALUES
(1,  7, '75mg',   '0+1+0',      30, 30),
(1,  6, '10mg',   '0+0+1',      30, 30),
(2,  1, '500mg',  '1+1+1',       5, 15),
(2,  3, '20mg',   '1+0+0',      14, 14),
(3,  10,'5ml',    '1+1+1',       5,  1),
(3,  9, '5mg',    '0+0+1',       3,  3),
(4,  8, '400mg',  '1+0+1',       7, 14),
(4,  12,'topical','as needed',  10,  1),
(5,  9, '10mg',   '0+0+1',       5,  5),
(5,  2, '500mg',  '1+1+1',       5, 15),
(6,  5, '5mg',    '1+0+0',      30, 30),
(7,  4, '500mg',  '1+0+1',      30, 60),
(8,  1, '500mg',  '1+1+1',       5, 15),
(9,  7, '75mg',   '0+1+0',      30, 30),
(9,  5, '5mg',    '1+0+0',      30, 30),
(10, 8, '400mg',  '1+0+1',       5, 10),
(10, 3, '20mg',   '1+0+0',       5,  5),
(11, 3, '20mg',   '1+0+1',      14, 28);

-- ---------- lab_tests (6) ----------
INSERT INTO lab_tests (test_name, price, normal_range) VALUES
('CBC (Complete Blood Count)', 500.00, 'WBC 4.0-11.0 x10^9/L'),     -- 1
('Fasting Blood Sugar',        150.00, '70-100 mg/dL'),              -- 2
('HbA1c',                      900.00, '4.0-5.6 %'),                 -- 3
('Lipid Profile',              800.00, 'LDL below 130 mg/dL'),       -- 4
('Serum Creatinine',           400.00, '0.6-1.3 mg/dL'),             -- 5
('Urine R/E',                  200.00, 'No abnormal cells');         -- 6

-- ---------- lab_orders (10) ----------
INSERT INTO lab_orders (visit_id, test_id, ordered_at, status) VALUES
(1,  4, '2026-11-02 10:20:00', 'Completed'),          -- 1
(1,  1, '2026-11-02 10:20:00', 'Completed'),          -- 2
(5,  1, '2026-11-10 10:50:00', 'Completed'),          -- 3
(6,  5, '2026-11-12 12:20:00', 'Completed'),          -- 4
(7,  2, '2026-11-15 09:20:00', 'Completed'),          -- 5
(7,  3, '2026-11-15 09:20:00', 'Completed'),          -- 6
(9,  4, '2026-11-20 10:20:00', 'Completed'),          -- 7
(12, 1, '2026-12-01 13:20:00', 'Completed'),          -- 8
(12, 6, '2026-12-01 13:20:00', 'Sample Collected'),   -- 9
(3,  1, '2026-11-05 09:50:00', 'Ordered');            -- 10

-- ---------- lab_results (8, only for completed orders) ----------
INSERT INTO lab_results (lab_order_id, technician_id, result_value, remarks, reported_at) VALUES
(1, 4, 'LDL 162 mg/dL',       'High',                          '2026-11-02 15:00:00'),
(2, 4, 'WBC 7.2 x10^9/L',     'Normal',                        '2026-11-02 15:10:00'),
(3, 5, 'WBC 12.8 x10^9/L',    'Elevated, possible infection',  '2026-11-10 14:00:00'),
(4, 5, '1.0 mg/dL',           'Normal',                        '2026-11-12 16:00:00'),
(5, 4, '156 mg/dL',           'High',                          '2026-11-15 11:00:00'),
(6, 4, '8.1 %',               'Poor glycemic control',         '2026-11-15 17:00:00'),
(7, 5, 'LDL 148 mg/dL',       'Borderline high',               '2026-11-20 15:00:00'),
(8, 5, 'Hb 12.4 g/dL',        'Normal',                        '2026-12-01 17:00:00');

-- ---------- admissions (6) ----------
INSERT INTO admissions (patient_id, bed_id, doctor_id, admit_datetime, discharge_datetime, reason, status) VALUES
(4, 5,  5, '2026-11-25 08:00:00', NULL,                  'Femur fracture surgery',               'Admitted'),     -- 1
(1, 6,  1, '2026-12-15 20:30:00', NULL,                  'Unstable angina',                      'Admitted'),     -- 2
(9, 7,  2, '2026-12-17 02:15:00', NULL,                  'Cardiac monitoring after arrhythmia',  'Admitted'),     -- 3
(7, 1,  7, '2026-10-10 09:00:00', '2026-10-14 11:00:00', 'Uncontrolled diabetes',                'Discharged'),   -- 4
(3, 10, 4, '2026-11-05 17:00:00', '2026-11-08 10:00:00', 'Dengue fever observation',             'Discharged'),   -- 5
(12,3,  6, '2026-12-01 16:00:00', '2026-12-03 12:00:00', 'Acute gastritis',                      'Discharged');   -- 6

-- ---------- suppliers (4) ----------
INSERT INTO suppliers (name, phone, email) VALUES
('MediSupply BD',           '01611000001', 'sales@medisupply.example'),
('HealthCare Distributors', '01611000002', 'orders@healthcaredist.example'),
('Dhaka Pharma Traders',    '01611000003', 'info@dhakapharma.example'),
('Unity Medical Supplies',  '01611000004', 'contact@unitymed.example');

-- ---------- medicine_stock (13) ----------
-- Includes: low stock (qty below 20), near expiry (Jan 2027), and an expired batch (Nov 2026)
-- so that stock-alert queries have something to show.
INSERT INTO medicine_stock (medicine_id, supplier_id, batch_no, quantity, expiry_date, purchase_price) VALUES
(1,  1, 'NP-2601', 500, '2028-03-31',   1.20),
(1,  2, 'NP-2509', 120, '2027-01-31',   1.10),
(2,  1, 'MX-2602', 300, '2027-09-30',   8.00),
(3,  2, 'SC-2603', 400, '2028-01-31',   3.50),
(4,  3, 'GM-2604', 600, '2028-05-31',   3.00),
(5,  3, 'AD-2605', 250, '2027-11-30',   2.50),
(6,  1, 'AT-2606',   8, '2027-08-31',   6.50),
(7,  4, 'EC-2607', 700, '2028-02-29',   0.80),
(8,  4, 'BR-2608', 350, '2027-12-31',   1.80),
(9,  2, 'AL-2609',  15, '2027-06-30',   1.40),
(10, 1, 'NS-2610',  60, '2026-11-30',  38.00),
(11, 3, 'CT-2611',  90, '2027-10-31', 110.00),
(12, 2, 'FG-2612',  45, '2027-04-30',  60.00);

-- ---------- bills (14) ----------
-- total_amount starts at 0 and is calculated from bill_items below.
-- status is calculated from payments below.
INSERT INTO bills (patient_id, visit_id, admission_id, bill_date, total_amount, status) VALUES
(1,  1,    NULL, '2026-11-02 11:00:00', 0, 'Unpaid'),   -- 1
(2,  2,    NULL, '2026-11-03 12:00:00', 0, 'Unpaid'),   -- 2
(3,  3,    NULL, '2026-11-05 10:30:00', 0, 'Unpaid'),   -- 3
(4,  4,    NULL, '2026-11-07 15:00:00', 0, 'Unpaid'),   -- 4
(5,  5,    NULL, '2026-11-10 12:00:00', 0, 'Unpaid'),   -- 5
(6,  6,    NULL, '2026-11-12 13:00:00', 0, 'Unpaid'),   -- 6
(7,  7,    NULL, '2026-11-15 10:30:00', 0, 'Unpaid'),   -- 7
(9,  9,    NULL, '2026-11-20 11:30:00', 0, 'Unpaid'),   -- 8
(7,  NULL, 4,    '2026-10-14 12:00:00', 0, 'Unpaid'),   -- 9
(3,  NULL, 5,    '2026-11-08 11:00:00', 0, 'Unpaid'),   -- 10
(12, NULL, 6,    '2026-12-03 13:00:00', 0, 'Unpaid'),   -- 11
(4,  NULL, 1,    '2026-12-19 09:00:00', 0, 'Unpaid'),   -- 12 (patient still admitted)
(1,  NULL, 2,    '2026-12-19 09:00:00', 0, 'Unpaid'),   -- 13 (patient still admitted)
(9,  NULL, 3,    '2026-12-19 09:00:00', 0, 'Unpaid');   -- 14 (patient still admitted)

-- ---------- bill_items ----------
-- line_total is a generated column (quantity x unit_price). Do not insert it.
INSERT INTO bill_items (bill_id, item_type, description, quantity, unit_price) VALUES
-- Bill 1
(1, 'Consultation', 'Cardiology consultation',        1, 1500.00),
(1, 'Lab Test',     'Lipid Profile',                  1,  800.00),
(1, 'Lab Test',     'CBC (Complete Blood Count)',     1,  500.00),
(1, 'Medicine',     'Ecosprin 75',                   30,    1.50),
(1, 'Medicine',     'Atova 10',                      30,   10.00),
-- Bill 2
(2, 'Consultation', 'Neurology consultation',         1, 1500.00),
(2, 'Medicine',     'Napa 500',                      15,    2.00),
(2, 'Medicine',     'Seclo 20',                      14,    6.00),
-- Bill 3
(3, 'Consultation', 'Pediatric consultation',         1, 1000.00),
(3, 'Lab Test',     'CBC (Complete Blood Count)',     1,  500.00),
(3, 'Medicine',     'Napa Syrup',                     1,   60.00),
(3, 'Medicine',     'Alatrol',                        3,    2.50),
-- Bill 4
(4, 'Consultation', 'Orthopedic consultation',        1, 1300.00),
(4, 'Medicine',     'Brufen 400',                    14,    3.00),
(4, 'Medicine',     'Flexi Gel',                      1,   90.00),
-- Bill 5
(5, 'Consultation', 'General medicine consultation',  1,  800.00),
(5, 'Lab Test',     'CBC (Complete Blood Count)',     1,  500.00),
(5, 'Medicine',     'Alatrol',                        5,    2.50),
(5, 'Medicine',     'Moxacil 500',                   15,   12.00),
-- Bill 6
(6, 'Consultation', 'Cardiology consultation',        1, 1200.00),
(6, 'Lab Test',     'Serum Creatinine',               1,  400.00),
(6, 'Medicine',     'Amdocal 5',                     30,    4.50),
-- Bill 7
(7, 'Consultation', 'General medicine consultation',  1,  800.00),
(7, 'Lab Test',     'Fasting Blood Sugar',            1,  150.00),
(7, 'Lab Test',     'HbA1c',                          1,  900.00),
(7, 'Medicine',     'Glucomin 500',                  60,    5.00),
-- Bill 8
(8, 'Consultation', 'Cardiology consultation',        1, 1500.00),
(8, 'Lab Test',     'Lipid Profile',                  1,  800.00),
(8, 'Medicine',     'Ecosprin 75',                   30,    1.50),
(8, 'Medicine',     'Amdocal 5',                     30,    4.50),
-- Bill 9 (admission 4: 4 days, room G-101)
(9, 'Room',         'General room G-101, 4 days',     4, 1000.00),
(9, 'Consultation', 'Daily doctor rounds',            4,  800.00),
(9, 'Medicine',     'Ceftron 1g injection',           4,  150.00),
(9, 'Other',        'Nursing care',                   1, 1500.00),
-- Bill 10 (admission 5: 3 days, room P-501)
(10,'Room',         'General room P-501, 3 days',     3, 1200.00),
(10,'Consultation', 'Daily doctor rounds',            3, 1000.00),
(10,'Lab Test',     'Dengue NS1 Antigen',             1, 1200.00),
(10,'Medicine',     'Napa Syrup',                     6,   60.00),
-- Bill 11 (admission 6: 2 days, room G-102)
(11,'Room',         'General room G-102, 2 days',     2, 1000.00),
(11,'Consultation', 'Daily doctor rounds',            2,  800.00),
(11,'Medicine',     'Ceftron 1g injection',           2,  150.00),
(11,'Other',        'Nursing care',                   1,  800.00),
-- Bill 12 (admission 1: 24 days so far, room O-201)
(12,'Room',         'Private room O-201, 24 days',   24, 3000.00),
(12,'Other',        'Surgery charge',                 1, 60000.00),
(12,'Consultation', 'Doctor rounds',                  5, 1300.00),
(12,'Medicine',     'Ceftron 1g injection',          10,  150.00),
-- Bill 13 (admission 2: 4 days so far, room C-301)
(13,'Room',         'Private room C-301, 4 days',     4, 3500.00),
(13,'Consultation', 'Daily doctor rounds',            4, 1500.00),
-- Bill 14 (admission 3: 3 days so far, ICU-1)
(14,'Room',         'ICU-1, 3 days',                  3, 8000.00),
(14,'Consultation', 'Daily doctor rounds',            3, 1200.00);

-- Set each bill total from its items
UPDATE bills b
SET b.total_amount = (SELECT COALESCE(SUM(i.line_total), 0)
                      FROM bill_items i
                      WHERE i.bill_id = b.bill_id)
WHERE b.bill_id > 0;

-- ---------- payments (15) ----------
INSERT INTO payments (bill_id, received_by, amount, payment_method, paid_at) VALUES
(1,  2, 2201.50, 'Insurance',      '2026-11-02 11:30:00'),   -- 70% covered
(1,  2,  943.50, 'Cash',           '2026-11-02 11:35:00'),
(2,  2, 1614.00, 'Cash',           '2026-11-03 12:10:00'),
(3,  3, 1567.50, 'Mobile Banking', '2026-11-05 10:45:00'),
(4,  3, 1000.00, 'Cash',           '2026-11-07 15:10:00'),   -- partial
(5,  2, 1492.50, 'Card',           '2026-11-10 12:15:00'),
(6,  3, 1735.00, 'Cash',           '2026-11-12 13:10:00'),
(8,  2, 1500.00, 'Card',           '2026-11-20 11:40:00'),   -- partial
(9,  3, 5000.00, 'Cash',           '2026-10-14 12:10:00'),
(9,  3, 4300.00, 'Card',           '2026-10-14 12:20:00'),
(10, 2, 4896.00, 'Insurance',      '2026-11-08 11:15:00'),   -- 60% covered
(10, 2, 3264.00, 'Cash',           '2026-11-08 11:20:00'),
(11, 3, 4700.00, 'Mobile Banking', '2026-12-03 13:10:00'),
(12, 2, 50000.00,'Cash',           '2026-12-10 10:00:00'),   -- partial, still admitted
(13, 3, 10000.00,'Card',           '2026-12-18 17:00:00');   -- partial, still admitted

-- Set each bill status from its payments
UPDATE bills b
SET b.status = CASE
    WHEN (SELECT COALESCE(SUM(p.amount), 0) FROM payments p WHERE p.bill_id = b.bill_id) = 0
        THEN 'Unpaid'
    WHEN (SELECT COALESCE(SUM(p.amount), 0) FROM payments p WHERE p.bill_id = b.bill_id) >= b.total_amount
        THEN 'Paid'
    ELSE 'Partial'
END
WHERE b.bill_id > 0;

-- =====================================================
-- CHECK: row count of every table
-- =====================================================
-- SELECT 'departments' AS tbl, COUNT(*) AS rows_count FROM departments
-- UNION ALL SELECT 'patients', COUNT(*) FROM patients
-- UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
-- UNION ALL SELECT 'bills', COUNT(*) FROM bills
-- UNION ALL SELECT 'payments', COUNT(*) FROM payments;
