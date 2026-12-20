-- =====================================================
-- Hospital Management System : queries.sql
-- All SELECT queries + views. Safe to run the WHOLE file at once
-- (it does not change any data). Each result opens in its own tab.
-- Tip: to run just ONE query, click inside it and press Ctrl+Enter.
-- =====================================================

USE hms_db;

-- =====================================================
-- PART A: BASIC QUERIES (WHERE, ORDER BY, LIKE, IN, BETWEEN, IS NULL)
-- =====================================================

-- A1. Which patients are 60 years or older? (age is calculated, not stored)
SELECT patient_id,
       CONCAT(first_name, ' ', last_name) AS patient,
       date_of_birth,
       TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age
FROM patients
WHERE TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) >= 60
ORDER BY age DESC;

-- A2. Which doctors charge more than 1000, highest fee first?
SELECT doctor_id, CONCAT(first_name, ' ', last_name) AS doctor, consultation_fee
FROM doctors
WHERE consultation_fee > 1000
ORDER BY consultation_fee DESC;

-- A3. List all upcoming (scheduled) appointments in date order.
SELECT appointment_id, patient_id, doctor_id, appointment_datetime, reason
FROM appointments
WHERE status = 'Scheduled'
ORDER BY appointment_datetime;

-- A4. Search: patients whose first name starts with 'A' (LIKE).
SELECT patient_id, first_name, last_name, phone
FROM patients
WHERE first_name LIKE 'A%';

-- A5. Which patients have no insurance? (IS NULL)
SELECT patient_id, CONCAT(first_name, ' ', last_name) AS patient, phone
FROM patients
WHERE insurance_id IS NULL;

-- A6. Syrups and injections that cost between 50 and 200 (IN + BETWEEN).
SELECT medicine_id, name, dosage_form, unit_price
FROM medicines
WHERE dosage_form IN ('Syrup', 'Injection')
  AND unit_price BETWEEN 50 AND 200;

-- =====================================================
-- PART B: JOIN QUERIES
-- =====================================================

-- B1. INNER JOIN: every appointment with patient and doctor names.
SELECT a.appointment_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       a.appointment_datetime,
       a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors  d ON a.doctor_id  = d.doctor_id
ORDER BY a.appointment_datetime;

-- B2. Doctors with their department and specialization (3-table join).
SELECT CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       dep.name AS department,
       s.name   AS specialization,
       d.consultation_fee
FROM doctors d
JOIN departments     dep ON d.department_id     = dep.department_id
JOIN specializations s   ON d.specialization_id = s.specialization_id
ORDER BY dep.name;

-- B3. LEFT JOIN: patients who never had a completed visit.
SELECT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient
FROM patients p
LEFT JOIN visits v ON v.patient_id = p.patient_id
WHERE v.visit_id IS NULL;

-- B4. Full visit report: patient, doctor, diagnosis and severity (4-table join).
SELECT v.visit_id,
       v.visit_datetime,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       dg.diagnosis_name,
       dg.severity
FROM visits v
JOIN patients  p  ON v.patient_id = p.patient_id
JOIN doctors   d  ON v.doctor_id  = d.doctor_id
JOIN diagnoses dg ON dg.visit_id  = v.visit_id
ORDER BY v.visit_datetime;

-- B5. What medicines were prescribed to whom (5-table join).
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient,
       m.name AS medicine,
       pi.dosage, pi.frequency, pi.duration_days, pi.quantity
FROM prescription_items pi
JOIN prescriptions pr ON pi.prescription_id = pr.prescription_id
JOIN visits        v  ON pr.visit_id        = v.visit_id
JOIN patients      p  ON v.patient_id       = p.patient_id
JOIN medicines     m  ON pi.medicine_id     = m.medicine_id
ORDER BY patient, medicine;

-- B6. Lab report: patient, test, result, normal range and who reported it.
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient,
       t.test_name,
       r.result_value,
       t.normal_range,
       r.remarks,
       CONCAT(s.first_name, ' ', s.last_name) AS technician
FROM lab_results r
JOIN lab_orders lo ON r.lab_order_id  = lo.lab_order_id
JOIN lab_tests  t  ON lo.test_id      = t.test_id
JOIN visits     v  ON lo.visit_id     = v.visit_id
JOIN patients   p  ON v.patient_id    = p.patient_id
JOIN staff      s  ON r.technician_id = s.staff_id
ORDER BY r.reported_at;

-- B7. Patients currently admitted, with room, bed and doctor.
SELECT a.admission_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       r.room_number, r.room_type, b.bed_number,
       CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       a.admit_datetime, a.reason
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
JOIN beds     b ON a.bed_id     = b.bed_id
JOIN rooms    r ON b.room_id    = r.room_id
JOIN doctors  d ON a.doctor_id  = d.doctor_id
WHERE a.status = 'Admitted';

-- B8. SELF JOIN: pairs of doctors who work in the same department.
SELECT dep.name AS department,
       CONCAT(d1.first_name, ' ', d1.last_name) AS doctor_1,
       CONCAT(d2.first_name, ' ', d2.last_name) AS doctor_2
FROM doctors d1
JOIN doctors d2 ON d1.department_id = d2.department_id
               AND d1.doctor_id < d2.doctor_id
JOIN departments dep ON d1.department_id = dep.department_id;

-- =====================================================
-- PART C: AGGREGATES, GROUP BY, HAVING
-- =====================================================

-- C1. How many appointments does each doctor have? (doctors with 0 also shown)
SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor,
       COUNT(a.appointment_id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name
ORDER BY total_appointments DESC;

-- C2. HAVING: doctors with at least 2 completed appointments.
SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor,
       COUNT(*) AS completed
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.status = 'Completed'
GROUP BY d.doctor_id, d.first_name, d.last_name
HAVING COUNT(*) >= 2;

-- C3. Money per patient: total billed, total paid and balance due.
SELECT p.patient_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       SUM(b.total_amount) AS total_billed,
       COALESCE(SUM(pay.paid), 0) AS total_paid,
       SUM(b.total_amount) - COALESCE(SUM(pay.paid), 0) AS balance_due
FROM patients p
JOIN bills b ON b.patient_id = p.patient_id
LEFT JOIN (SELECT bill_id, SUM(amount) AS paid
           FROM payments
           GROUP BY bill_id) pay ON pay.bill_id = b.bill_id
GROUP BY p.patient_id, p.first_name, p.last_name
ORDER BY balance_due DESC;

-- C4. Payments grouped by method: how many and how much.
SELECT payment_method,
       COUNT(*)    AS payments_count,
       SUM(amount) AS total_received
FROM payments
GROUP BY payment_method
ORDER BY total_received DESC;

-- C5. Hospital income per month (from payments).
SELECT DATE_FORMAT(paid_at, '%Y-%m') AS month,
       SUM(amount) AS income
FROM payments
GROUP BY DATE_FORMAT(paid_at, '%Y-%m')
ORDER BY month;

-- C6. How many beds are in each status?
SELECT status, COUNT(*) AS beds
FROM beds
GROUP BY status;

-- C7. Average hospital stay (in days) of discharged patients.
SELECT ROUND(AVG(DATEDIFF(discharge_datetime, admit_datetime)), 1) AS avg_days_stayed,
       MAX(DATEDIFF(discharge_datetime, admit_datetime)) AS longest_stay
FROM admissions
WHERE status = 'Discharged';

-- C8. Top 5 most prescribed medicines (by total quantity).
SELECT m.name, m.generic_name, SUM(pi.quantity) AS total_quantity
FROM prescription_items pi
JOIN medicines m ON pi.medicine_id = m.medicine_id
GROUP BY m.medicine_id, m.name, m.generic_name
ORDER BY total_quantity DESC
LIMIT 5;

-- C9. How many diagnoses of each severity?
SELECT severity, COUNT(*) AS diagnoses
FROM diagnoses
GROUP BY severity
ORDER BY FIELD(severity, 'Mild', 'Moderate', 'Severe', 'Critical');

-- =====================================================
-- PART D: SUBQUERIES
-- =====================================================

-- D1. Bills that are bigger than the average bill.
SELECT bill_id, patient_id, total_amount
FROM bills
WHERE total_amount > (SELECT AVG(total_amount) FROM bills)
ORDER BY total_amount DESC;

-- D2. NOT EXISTS: doctors who have never admitted a patient.
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor
FROM doctors d
WHERE NOT EXISTS (SELECT 1 FROM admissions a WHERE a.doctor_id = d.doctor_id);

-- D3. IN: patients who have ever had a 'Severe' diagnosis.
SELECT patient_id, CONCAT(first_name, ' ', last_name) AS patient
FROM patients
WHERE patient_id IN (SELECT v.patient_id
                     FROM visits v
                     JOIN diagnoses dg ON dg.visit_id = v.visit_id
                     WHERE dg.severity = 'Severe');

-- D4. The most expensive bill and who it belongs to.
SELECT b.bill_id, CONCAT(p.first_name, ' ', p.last_name) AS patient, b.total_amount
FROM bills b
JOIN patients p ON b.patient_id = p.patient_id
WHERE b.total_amount = (SELECT MAX(total_amount) FROM bills);

-- D5. NOT IN: medicines that have never been prescribed.
SELECT medicine_id, name, generic_name
FROM medicines
WHERE medicine_id NOT IN (SELECT medicine_id FROM prescription_items);

-- D6. CORRELATED subquery: doctors who charge more than their own department's average.
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor,
       d.consultation_fee, d.department_id
FROM doctors d
WHERE d.consultation_fee > (SELECT AVG(d2.consultation_fee)
                            FROM doctors d2
                            WHERE d2.department_id = d.department_id);

-- D7. Patients who owe money (bill status is not Paid), using a subquery in FROM.
SELECT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS patient, due.unpaid_bills
FROM patients p
JOIN (SELECT patient_id, COUNT(*) AS unpaid_bills
      FROM bills
      WHERE status <> 'Paid'
      GROUP BY patient_id) due ON due.patient_id = p.patient_id;

-- =====================================================
-- PART E: VIEWS (saved queries that behave like tables)
-- =====================================================

-- E1. View: money summary per patient
CREATE OR REPLACE VIEW v_patient_bill_summary AS
SELECT p.patient_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       COALESCE(SUM(b.total_amount), 0) AS total_billed,
       COALESCE(SUM(pay.paid), 0)       AS total_paid,
       COALESCE(SUM(b.total_amount), 0) - COALESCE(SUM(pay.paid), 0) AS balance_due
FROM patients p
LEFT JOIN bills b ON b.patient_id = p.patient_id
LEFT JOIN (SELECT bill_id, SUM(amount) AS paid
           FROM payments
           GROUP BY bill_id) pay ON pay.bill_id = b.bill_id
GROUP BY p.patient_id, p.first_name, p.last_name;

-- E2. View: upcoming appointments for each doctor
CREATE OR REPLACE VIEW v_doctor_schedule AS
SELECT a.appointment_id,
       a.appointment_datetime,
       CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       dep.name AS department,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       a.reason
FROM appointments a
JOIN doctors     d   ON a.doctor_id     = d.doctor_id
JOIN departments dep ON d.department_id = dep.department_id
JOIN patients    p   ON a.patient_id    = p.patient_id
WHERE a.status = 'Scheduled';

-- E3. View: patients currently in hospital, with days stayed so far
CREATE OR REPLACE VIEW v_current_inpatients AS
SELECT a.admission_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       r.room_number,
       b.bed_number,
       CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
       a.admit_datetime,
       GREATEST(1, DATEDIFF(CURDATE(), a.admit_datetime)) AS days_stayed
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
JOIN beds     b ON a.bed_id     = b.bed_id
JOIN rooms    r ON b.room_id    = r.room_id
JOIN doctors  d ON a.doctor_id  = d.doctor_id
WHERE a.status = 'Admitted';

-- E4. View: pharmacy stock alerts (expired, expiring in 90 days, low stock)
CREATE OR REPLACE VIEW v_stock_alerts AS
SELECT m.name AS medicine, s.batch_no, s.quantity, s.expiry_date, 'Expired' AS alert
FROM medicine_stock s
JOIN medicines m ON s.medicine_id = m.medicine_id
WHERE s.expiry_date < CURDATE()
UNION ALL
SELECT m.name, s.batch_no, s.quantity, s.expiry_date, 'Expiring within 90 days'
FROM medicine_stock s
JOIN medicines m ON s.medicine_id = m.medicine_id
WHERE s.expiry_date >= CURDATE()
  AND s.expiry_date <= DATE_ADD(CURDATE(), INTERVAL 90 DAY)
UNION ALL
SELECT m.name, s.batch_no, s.quantity, s.expiry_date, 'Low stock'
FROM medicine_stock s
JOIN medicines m ON s.medicine_id = m.medicine_id
WHERE s.quantity < 20;

-- E5. View: workload of each department
CREATE OR REPLACE VIEW v_department_workload AS
SELECT dep.department_id,
       dep.name AS department,
       COUNT(DISTINCT d.doctor_id)  AS doctors,
       COUNT(a.appointment_id)      AS total_appointments
FROM departments dep
LEFT JOIN doctors d      ON d.department_id = dep.department_id
LEFT JOIN appointments a ON a.doctor_id     = d.doctor_id
GROUP BY dep.department_id, dep.name;

-- Using the views like ordinary tables:
SELECT * FROM v_patient_bill_summary ORDER BY balance_due DESC;
SELECT * FROM v_doctor_schedule ORDER BY appointment_datetime;
SELECT * FROM v_current_inpatients;
SELECT * FROM v_stock_alerts ORDER BY alert, expiry_date;
SELECT * FROM v_department_workload ORDER BY total_appointments DESC;

-- A query on top of a view: patients who owe more than 5000
SELECT patient_name, balance_due
FROM v_patient_bill_summary
WHERE balance_due > 5000;

-- =====================================================
-- PART F: INDEX DEMO (EXPLAIN shows how MySQL runs a query)
-- =====================================================

-- F1. This search uses the index idx_patients_phone (look at the "key" column).
EXPLAIN SELECT * FROM patients WHERE phone = '01512000005';

-- F2. Show all indexes on the appointments table.
SHOW INDEX FROM appointments;
