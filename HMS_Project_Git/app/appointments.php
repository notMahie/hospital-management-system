<?php
require 'header.php';
$msg = '';
$err = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (isset($_POST['book'])) {
            // Uses the stored procedure sp_book_appointment
            $dt = str_replace('T', ' ', $_POST['datetime']) . ':00';
            $sql = sprintf("CALL sp_book_appointment(%d, %d, '%s', '%s')",
                (int)$_POST['patient_id'], (int)$_POST['doctor_id'],
                esc($conn, $dt), esc($conn, $_POST['reason']));
            $result = run_call($conn, $sql);
            $msg = ($result[0]['message'] ?? 'Booked') . ' (appointment ID ' . ($result[0]['new_appointment_id'] ?? '?') . ').';

        } elseif (isset($_POST['cancel'])) {
            $id = (int)$_POST['appointment_id'];
            $stmt = $conn->prepare("UPDATE appointments SET status = 'Cancelled'
                                    WHERE appointment_id = ? AND status = 'Scheduled'");
            $stmt->bind_param('i', $id);
            $stmt->execute();
            $msg = $stmt->affected_rows ? 'Appointment cancelled.' : 'Only scheduled appointments can be cancelled.';
        }
    } catch (mysqli_sql_exception $e) {
        $err = $e->getMessage();
    }
}

$appointments = rows($conn, "SELECT a.appointment_id, a.appointment_datetime,
        CONCAT(p.first_name, ' ', p.last_name) AS patient,
        CONCAT('Dr. ', d.first_name, ' ', d.last_name) AS doctor,
        dep.name AS department, a.status, a.reason
    FROM appointments a
    JOIN patients p ON a.patient_id = p.patient_id
    JOIN doctors d ON a.doctor_id = d.doctor_id
    JOIN departments dep ON d.department_id = dep.department_id
    ORDER BY a.appointment_datetime DESC");
?>
<h2>Book an appointment (stored procedure sp_book_appointment)</h2>
<?php flash($msg, $err); ?>
<form method="post" class="box">
  <label>Patient
    <select name="patient_id">
      <?= options($conn, "SELECT patient_id, CONCAT(first_name, ' ', last_name) FROM patients ORDER BY first_name") ?>
    </select></label>
  <label>Doctor
    <select name="doctor_id">
      <?= options($conn, "SELECT doctor_id, CONCAT('Dr. ', first_name, ' ', last_name) FROM doctors ORDER BY first_name") ?>
    </select></label>
  <label>Date and time <input type="datetime-local" name="datetime" required></label>
  <label>Reason <input name="reason" size="30"></label>
  <button name="book">Book</button>
</form>
<p class="muted">Try booking the same doctor at the same time twice: the database refuses the second one.</p>

<h2>All appointments</h2>
<div class="scroll"><table>
<tr><th>ID</th><th>Date and time</th><th>Patient</th><th>Doctor</th><th>Department</th><th>Status</th><th>Reason</th><th></th></tr>
<?php foreach ($appointments as $a): ?>
<tr>
  <td><?= h($a['appointment_id']) ?></td><td><?= h($a['appointment_datetime']) ?></td>
  <td><?= h($a['patient']) ?></td><td><?= h($a['doctor']) ?></td><td><?= h($a['department']) ?></td>
  <td><?= h($a['status']) ?></td><td><?= h($a['reason']) ?></td>
  <td>
    <?php if ($a['status'] === 'Scheduled'): ?>
    <form method="post" class="inline">
      <input type="hidden" name="appointment_id" value="<?= h($a['appointment_id']) ?>">
      <button name="cancel" class="danger">Cancel</button>
    </form>
    <?php endif; ?>
  </td>
</tr>
<?php endforeach; ?>
</table></div>
<?php require 'footer.php'; ?>
