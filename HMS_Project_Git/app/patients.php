<?php
require 'header.php';
$msg = '';
$err = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (isset($_POST['add'])) {
            // CREATE: prepared statement (safe against SQL injection)
            $ins    = ($_POST['insurance_id'] === '') ? null : (int)$_POST['insurance_id'];
            $policy = ($_POST['policy_no'] === '')    ? null : $_POST['policy_no'];
            $blood  = ($_POST['blood_group'] === '')  ? null : $_POST['blood_group'];
            $stmt = $conn->prepare("INSERT INTO patients
                (insurance_id, policy_no, first_name, last_name, gender, date_of_birth, phone, blood_group, address)
                VALUES (?,?,?,?,?,?,?,?,?)");
            $stmt->bind_param('issssssss', $ins, $policy, $_POST['first_name'], $_POST['last_name'],
                $_POST['gender'], $_POST['date_of_birth'], $_POST['phone'], $blood, $_POST['address']);
            $stmt->execute();
            $msg = 'Patient added with ID ' . $conn->insert_id . '.';

        } elseif (isset($_POST['update_phone'])) {
            // UPDATE
            $id = (int)$_POST['patient_id'];
            $stmt = $conn->prepare("UPDATE patients SET phone = ? WHERE patient_id = ?");
            $stmt->bind_param('si', $_POST['phone'], $id);
            $stmt->execute();
            $msg = $stmt->affected_rows ? 'Phone number updated.' : 'Nothing changed.';

        } elseif (isset($_POST['delete'])) {
            // DELETE (fails if the patient has appointments, bills, etc: foreign key RESTRICT)
            $id = (int)$_POST['patient_id'];
            $stmt = $conn->prepare("DELETE FROM patients WHERE patient_id = ?");
            $stmt->bind_param('i', $id);
            $stmt->execute();
            $msg = 'Patient deleted.';
        }
    } catch (mysqli_sql_exception $e) {
        $err = $e->getMessage();
    }
}

// READ (with optional search)
$q = trim($_GET['q'] ?? '');
$like = '%' . $q . '%';
$stmt = $conn->prepare("SELECT p.patient_id, CONCAT(p.first_name, ' ', p.last_name) AS name, p.gender,
        TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age, p.phone, p.blood_group,
        COALESCE(i.provider_name, '-') AS insurance
    FROM patients p
    LEFT JOIN insurance_providers i ON p.insurance_id = i.insurance_id
    WHERE CONCAT(p.first_name, ' ', p.last_name) LIKE ? OR p.phone LIKE ?
    ORDER BY p.patient_id");
$stmt->bind_param('ss', $like, $like);
$stmt->execute();
$patients = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
?>
<h2>Patients</h2>
<?php flash($msg, $err); ?>

<form method="get" class="box">
  <label>Search by name or phone: <input name="q" value="<?= h($q) ?>"></label>
  <button>Search</button> <a href="patients.php">Clear</a>
</form>

<div class="scroll"><table>
<tr><th>ID</th><th>Name</th><th>Gender</th><th>Age</th><th>Phone</th><th>Blood</th><th>Insurance</th><th></th></tr>
<?php foreach ($patients as $p): ?>
<tr>
  <td><?= h($p['patient_id']) ?></td><td><?= h($p['name']) ?></td><td><?= h($p['gender']) ?></td>
  <td><?= h($p['age']) ?></td><td><?= h($p['phone']) ?></td><td><?= h($p['blood_group']) ?></td>
  <td><?= h($p['insurance']) ?></td>
  <td>
    <form method="post" class="inline" onsubmit="return confirm('Delete this patient?')">
      <input type="hidden" name="patient_id" value="<?= h($p['patient_id']) ?>">
      <button name="delete" class="danger">Delete</button>
    </form>
  </td>
</tr>
<?php endforeach; ?>
</table></div>

<h2>Add a patient</h2>
<form method="post" class="box">
  <label>First name <input name="first_name" required></label>
  <label>Last name <input name="last_name" required></label>
  <label>Gender
    <select name="gender"><option>Male</option><option>Female</option><option>Other</option></select></label>
  <label>Date of birth <input type="date" name="date_of_birth" required></label>
  <label>Phone <input name="phone"></label>
  <label>Blood group
    <select name="blood_group"><option value="">-</option>
      <?php foreach (['A+','A-','B+','B-','AB+','AB-','O+','O-'] as $b) echo "<option>$b</option>"; ?>
    </select></label>
  <label>Insurance
    <select name="insurance_id"><option value="">None</option>
      <?= options($conn, "SELECT insurance_id, provider_name FROM insurance_providers") ?>
    </select></label>
  <label>Policy no <input name="policy_no"></label>
  <label>Address <input name="address" size="30"></label>
  <button name="add">Add patient</button>
</form>

<h2>Update a phone number</h2>
<form method="post" class="box">
  <label>Patient
    <select name="patient_id">
      <?= options($conn, "SELECT patient_id, CONCAT(patient_id, ' - ', first_name, ' ', last_name) FROM patients ORDER BY patient_id") ?>
    </select></label>
  <label>New phone <input name="phone" required></label>
  <button name="update_phone">Update</button>
</form>
<?php require 'footer.php'; ?>
