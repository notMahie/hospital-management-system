-- =====================================================
-- Hospital Management System : demo.sql
-- Live demo for your teacher: procedures, triggers, transaction.
--
-- IMPORTANT: DO NOT run this whole file at once.
-- Run it ONE STEP at a time: click inside a statement and press Ctrl+Enter.
-- Some steps are designed to FAIL (shown as "EXPECTED ERROR"):
-- that is the proof that your rules work.
-- This file CHANGES data. To reset everything, re-run
-- schema.sql, data.sql, programmability.sql (and queries.sql for the views).
-- =====================================================

USE hms_db;

-- =====================================================
-- DEMO 1: Stored procedure - book an appointment
-- =====================================================

-- Step 1.1  Book Dr. Rahim (doctor 1) for patient 2 on a free slot. Works.
CALL sp_book_appointment(2, 1, '2026-12-28 10:00:00', 'Chest checkup');

-- Step 1.2  Try the SAME doctor and time again.
--           EXPECTED ERROR: "This doctor is already booked at that time"
CALL sp_book_appointment(5, 1, '2026-12-28 10:00:00', 'Another patient');

-- Step 1.3  Show the new appointment.
SELECT * FROM v_doctor_schedule ORDER BY appointment_datetime;

-- =====================================================
-- DEMO 2: Stored procedure - patient history
-- =====================================================

-- Step 2.1  Full history of patient 9 (Habib Khan).
CALL sp_patient_history(9);

-- =====================================================
-- DEMO 3: TRANSACTION + triggers - admit and discharge a patient
-- =====================================================

-- Step 3.1  BEFORE: bed 2 is Available.
SELECT bed_id, bed_number, status FROM beds WHERE bed_id = 2;

-- Step 3.2  Admit patient 13 into bed 2 under doctor 6.
--           The procedure runs as one transaction: check bed + admission + bill.
CALL sp_admit_patient(13, 2, 6, 'Dengue observation');

-- Step 3.3  AFTER: the trigger made bed 2 Occupied, and a bill was created.
SELECT bed_id, bed_number, status FROM beds WHERE bed_id = 2;
SELECT * FROM v_current_inpatients;
SELECT * FROM bills ORDER BY bill_id DESC LIMIT 1;

-- Step 3.4  Try to admit another patient into the SAME bed.
--           EXPECTED ERROR: "Bed is not available"
--           The transaction rolls back, so no half-created admission or bill remains.
CALL sp_admit_patient(14, 2, 6, 'Back pain');

-- Step 3.5  PROOF of rollback: patient 14 has no admission and no bill.
SELECT COUNT(*) AS admissions_of_patient_14 FROM admissions WHERE patient_id = 14;
SELECT COUNT(*) AS bills_of_patient_14      FROM bills      WHERE patient_id = 14;

-- Step 3.6  Discharge the new admission (use the new_admission_id from step 3.2;
--           it should be 7 if you have not run this demo before).
CALL sp_discharge_patient(7);

-- Step 3.7  The trigger freed the bed again.
SELECT bed_id, bed_number, status FROM beds WHERE bed_id = 2;

-- Step 3.8  Discharge the same admission twice.
--           EXPECTED ERROR: "Patient is already discharged"
CALL sp_discharge_patient(7);

-- =====================================================
-- DEMO 4: Triggers on billing
-- =====================================================

-- Step 4.1  Bill 14 total BEFORE adding an item.
SELECT bill_id, total_amount, status FROM bills WHERE bill_id = 14;

-- Step 4.2  Add a bill item. The trigger recalculates the bill total automatically.
INSERT INTO bill_items (bill_id, item_type, description, quantity, unit_price)
VALUES (14, 'Other', 'Oxygen support', 2, 500.00);

-- Step 4.3  Total AFTER: it grew by 1000.
SELECT bill_id, total_amount, status FROM bills WHERE bill_id = 14;

-- Step 4.4  Try to pay MORE than the bill. EXPECTED ERROR: "Payment is more than the remaining bill balance"
INSERT INTO payments (bill_id, received_by, amount, payment_method)
VALUES (7, 2, 99999.00, 'Cash');

-- Step 4.5  Bill 7 (total 2150, unpaid). Pay a part of it. Status becomes Partial.
INSERT INTO payments (bill_id, received_by, amount, payment_method)
VALUES (7, 2, 1000.00, 'Cash');
SELECT bill_id, total_amount, status FROM bills WHERE bill_id = 7;

-- Step 4.6  Pay the rest. Status becomes Paid.
INSERT INTO payments (bill_id, received_by, amount, payment_method)
VALUES (7, 2, 1150.00, 'Mobile Banking');
SELECT bill_id, total_amount, status FROM bills WHERE bill_id = 7;

-- =====================================================
-- DEMO 5: Constraints (every one of these is an EXPECTED ERROR)
-- =====================================================

-- Step 5.1  Foreign key: appointment for a patient that does not exist.
INSERT INTO appointments (patient_id, doctor_id, appointment_datetime, reason)
VALUES (999, 1, '2026-12-30 09:00:00', 'Test');

-- Step 5.2  CHECK constraint: negative medicine price.
INSERT INTO medicines (name, generic_name, dosage_form, unit_price)
VALUES ('Test Med', 'Test', 'Tablet', -5);

-- Step 5.3  UNIQUE constraint: a second doctor with an existing license number.
INSERT INTO doctors (user_id, department_id, specialization_id, first_name, last_name, license_no, consultation_fee)
VALUES (1, 1, 1, 'Test', 'Doctor', 'BMDC-A-10001', 500);

-- Step 5.4  ON DELETE RESTRICT: try to delete a doctor who has appointments.
DELETE FROM doctors WHERE doctor_id = 1;
