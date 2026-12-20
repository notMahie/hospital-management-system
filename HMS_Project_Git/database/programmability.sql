-- =====================================================
-- Hospital Management System : programmability.sql
-- Stored procedures + triggers (+ a transaction inside sp_admit_patient)
-- Run this WHOLE file once. It only CREATES things, it changes no rows.
-- Safe to run again: every object is dropped first.
-- =====================================================

USE hms_db;

DELIMITER $$

-- =====================================================
-- PART 1: TRIGGERS (run automatically when data changes)
-- =====================================================

-- T1. BEFORE an admission is inserted: the bed must be Available.
DROP TRIGGER IF EXISTS trg_admission_before_insert$$
CREATE TRIGGER trg_admission_before_insert
BEFORE INSERT ON admissions
FOR EACH ROW
BEGIN
    DECLARE v_bed_status VARCHAR(20);
    SELECT status INTO v_bed_status FROM beds WHERE bed_id = NEW.bed_id;
    IF v_bed_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot admit: the bed is not available';
    END IF;
END$$

-- T2. AFTER an admission is inserted: mark the bed as Occupied.
DROP TRIGGER IF EXISTS trg_admission_after_insert$$
CREATE TRIGGER trg_admission_after_insert
AFTER INSERT ON admissions
FOR EACH ROW
BEGIN
    UPDATE beds SET status = 'Occupied' WHERE bed_id = NEW.bed_id;
END$$

-- T3. AFTER an admission changes to Discharged: free the bed.
DROP TRIGGER IF EXISTS trg_admission_after_update$$
CREATE TRIGGER trg_admission_after_update
AFTER UPDATE ON admissions
FOR EACH ROW
BEGIN
    IF OLD.status = 'Admitted' AND NEW.status = 'Discharged' THEN
        UPDATE beds SET status = 'Available' WHERE bed_id = NEW.bed_id;
    END IF;
END$$

-- T4. AFTER a bill item is added: recalculate the bill total.
DROP TRIGGER IF EXISTS trg_bill_items_after_insert$$
CREATE TRIGGER trg_bill_items_after_insert
AFTER INSERT ON bill_items
FOR EACH ROW
BEGIN
    UPDATE bills
    SET total_amount = (SELECT COALESCE(SUM(line_total), 0)
                        FROM bill_items
                        WHERE bill_id = NEW.bill_id)
    WHERE bill_id = NEW.bill_id;
END$$

-- T5. BEFORE a payment is inserted: it must not exceed the remaining balance.
DROP TRIGGER IF EXISTS trg_payment_before_insert$$
CREATE TRIGGER trg_payment_before_insert
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_paid  DECIMAL(12,2);
    SELECT total_amount INTO v_total FROM bills WHERE bill_id = NEW.bill_id;
    SELECT COALESCE(SUM(amount), 0) INTO v_paid FROM payments WHERE bill_id = NEW.bill_id;
    IF v_paid + NEW.amount > v_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment is more than the remaining bill balance';
    END IF;
END$$

-- T6. AFTER a payment is inserted: update the bill status (Unpaid / Partial / Paid).
DROP TRIGGER IF EXISTS trg_payment_after_insert$$
CREATE TRIGGER trg_payment_after_insert
AFTER INSERT ON payments
FOR EACH ROW
BEGIN
    UPDATE bills
    SET status = CASE
        WHEN (SELECT SUM(amount) FROM payments WHERE bill_id = NEW.bill_id) >= total_amount
            THEN 'Paid'
        ELSE 'Partial'
    END
    WHERE bill_id = NEW.bill_id;
END$$

-- =====================================================
-- PART 2: STORED PROCEDURES
-- =====================================================

-- P1. Book an appointment (refuses if the doctor already has that time slot).
DROP PROCEDURE IF EXISTS sp_book_appointment$$
CREATE PROCEDURE sp_book_appointment(
    IN p_patient_id INT,
    IN p_doctor_id  INT,
    IN p_datetime   DATETIME,
    IN p_reason     VARCHAR(255)
)
BEGIN
    IF EXISTS (SELECT 1 FROM appointments
               WHERE doctor_id = p_doctor_id
                 AND appointment_datetime = p_datetime) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This doctor is already booked at that time';
    END IF;

    INSERT INTO appointments (patient_id, doctor_id, appointment_datetime, status, reason)
    VALUES (p_patient_id, p_doctor_id, p_datetime, 'Scheduled', p_reason);

    SELECT LAST_INSERT_ID() AS new_appointment_id, 'Appointment booked' AS message;
END$$

-- P2. Show the full history of one patient (visits and diagnoses).
DROP PROCEDURE IF EXISTS sp_patient_history$$
CREATE PROCEDURE sp_patient_history(IN p_patient_id INT)
BEGIN
    SELECT v.visit_id,
           v.visit_datetime,
           CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
           v.symptoms,
           dg.diagnosis_name,
           dg.severity
    FROM visits v
    JOIN doctors d ON v.doctor_id = d.doctor_id
    LEFT JOIN diagnoses dg ON dg.visit_id = v.visit_id
    WHERE v.patient_id = p_patient_id
    ORDER BY v.visit_datetime;
END$$

-- P3. Admit a patient. THIS IS THE TRANSACTION EXAMPLE:
--     check the bed, create the admission, create the bill, all or nothing.
--     (The trigger T2 marks the bed as Occupied automatically.)
DROP PROCEDURE IF EXISTS sp_admit_patient$$
CREATE PROCEDURE sp_admit_patient(
    IN p_patient_id INT,
    IN p_bed_id     INT,
    IN p_doctor_id  INT,
    IN p_reason     VARCHAR(255)
)
BEGIN
    DECLARE v_bed_status   VARCHAR(20);
    DECLARE v_admission_id INT;

    -- If anything fails, undo everything and pass the error on.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_bed_status FROM beds WHERE bed_id = p_bed_id FOR UPDATE;

    IF v_bed_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bed does not exist';
    ELSEIF v_bed_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bed is not available';
    END IF;

    INSERT INTO admissions (patient_id, bed_id, doctor_id, reason, status)
    VALUES (p_patient_id, p_bed_id, p_doctor_id, p_reason, 'Admitted');

    SET v_admission_id = LAST_INSERT_ID();

    INSERT INTO bills (patient_id, admission_id, total_amount, status)
    VALUES (p_patient_id, v_admission_id, 0, 'Unpaid');

    COMMIT;

    SELECT v_admission_id AS new_admission_id, 'Patient admitted, bed occupied, bill created' AS message;
END$$

-- P4. Discharge a patient (the trigger T3 frees the bed automatically).
DROP PROCEDURE IF EXISTS sp_discharge_patient$$
CREATE PROCEDURE sp_discharge_patient(IN p_admission_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status FROM admissions WHERE admission_id = p_admission_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Admission not found';
    ELSEIF v_status = 'Discharged' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Patient is already discharged';
    END IF;

    UPDATE admissions
    SET status = 'Discharged',
        discharge_datetime = NOW()
    WHERE admission_id = p_admission_id;

    SELECT a.admission_id,
           CONCAT(p.first_name, ' ', p.last_name) AS patient,
           a.bed_id,
           a.admit_datetime,
           a.discharge_datetime,
           GREATEST(1, DATEDIFF(a.discharge_datetime, a.admit_datetime)) AS days_stayed
    FROM admissions a
    JOIN patients p ON a.patient_id = p.patient_id
    WHERE a.admission_id = p_admission_id;
END$$

DELIMITER ;

-- Check: list what was created
SHOW TRIGGERS;
SHOW PROCEDURE STATUS WHERE Db = 'hms_db';
