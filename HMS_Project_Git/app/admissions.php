<?php
require 'header.php';
$msg = '';
$err = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (isset($_POST['admit'])) {
            // Transaction inside the procedure: bed check + admission + bill, all or nothing
            $sql = sprintf("CALL sp_admit_patient(%d, %d, %d, '%s')",
                (int)$_POST['patient_id'], (int)$_POST['bed_id'], (int)$_POST['doctor_id'],
                esc($conn, $_POST['reason']));
            $result = run_call($conn, $sql);
            $msg = ($result[0]['message'] ?? 'Admitted') . ' (admission ID ' . ($result[0]['new_admission_id'] ?? '?') . ').';

        } elseif (isset($_POST['discharge'])) {
            $result = run_call($conn, sprintf("CALL sp_discharge_patient(%d)", (int)$_POST['admission_id']));
            $msg = 'Patient discharged. The trigger freed the bed.';
        }
    } catch (mysqli_sql_exception $e) {
        $err = $e->getMessage();
    }
}

$inpatients = rows($conn, "SELECT * FROM v_current_inpatients");
?>
<h2>Patients currently admitted (view: v_current_inpatients)</h2>
<?php flash($msg, $err); ?>
<div class="scroll"><table>
<tr><th>Admission</th><th>Patient</th><th>Room</th><th>Bed</th><th>Doctor</th><th>Admitted on</th><th>Days</th><th></th></tr>
<?php foreach ($inpatients as $r): ?>
<tr>
  <td><?= h($r['admission_id']) ?></td><td><?= h($r['patient']) ?></td><td><?= h($r['room_number']) ?></td>
  <td><?= h($r['bed_number']) ?></td><td><?= h($r['doctor']) ?></td><td><?= h($r['admit_datetime']) ?></td>
  <td><?= h($r['days_stayed']) ?></td>
  <td>
    <form method="post" class="inline" onsubmit="return confirm('Discharge this patient?')">
      <input type="hidden" name="admission_id" value="<?= h($r['admission_id']) ?>">
      <button name="discharge" class="danger">Discharge</button>
    </form>
  </td>
</tr>
<?php endforeach; ?>
</table></div>

<h2>Admit a patient (stored procedure sp_admit_patient)</h2>
<form method="post" class="box">
  <label>Patient
    <select name="patient_id">
      <?= options($conn, "SELECT patient_id, CONCAT(first_name, ' ', last_name) FROM patients ORDER BY first_name") ?>
    </select></label>
  <label>Bed
    <select name="bed_id">
      <?= options($conn, "SELECT b.bed_id, CONCAT('Room ', r.room_number, ' - Bed ', b.bed_number, ' (', b.status, ')')
                          FROM beds b JOIN rooms r ON b.room_id = r.room_id ORDER BY r.room_number, b.bed_number") ?>
    </select></label>
  <label>Doctor
    <select name="doctor_id">
      <?= options($conn, "SELECT doctor_id, CONCAT('Dr. ', first_name, ' ', last_name) FROM doctors ORDER BY first_name") ?>
    </select></label>
  <label>Reason <input name="reason" size="30"></label>
  <button name="admit">Admit</button>
</form>
<p class="muted">Pick a bed that is not Available: the transaction fails and rolls back.</p>

<h2>All admissions</h2>
<?= table_html(rows($conn, "SELECT a.admission_id, CONCAT(p.first_name, ' ', p.last_name) AS patient,
        r.room_number, b.bed_number, a.admit_datetime, a.discharge_datetime, a.status, a.reason
    FROM admissions a
    JOIN patients p ON a.patient_id = p.patient_id
    JOIN beds b ON a.bed_id = b.bed_id
    JOIN rooms r ON b.room_id = r.room_id
    ORDER BY a.admission_id DESC")) ?>
<?php require 'footer.php'; ?>
