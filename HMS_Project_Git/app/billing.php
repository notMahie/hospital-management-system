<?php
require 'header.php';
$msg = '';
$err = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (isset($_POST['pay'])) {
            // Triggers check the amount and update the bill status automatically
            $bill = (int)$_POST['bill_id'];
            $by   = (int)$_POST['received_by'];
            $amt  = (float)$_POST['amount'];
            $stmt = $conn->prepare("INSERT INTO payments (bill_id, received_by, amount, payment_method) VALUES (?,?,?,?)");
            $stmt->bind_param('iids', $bill, $by, $amt, $_POST['payment_method']);
            $stmt->execute();
            $msg = 'Payment recorded. The trigger updated the bill status.';

        } elseif (isset($_POST['item'])) {
            // A trigger recalculates the bill total automatically
            $bill = (int)$_POST['bill_id'];
            $qty  = (int)$_POST['quantity'];
            $price = (float)$_POST['unit_price'];
            $stmt = $conn->prepare("INSERT INTO bill_items (bill_id, item_type, description, quantity, unit_price) VALUES (?,?,?,?,?)");
            $stmt->bind_param('issid', $bill, $_POST['item_type'], $_POST['description'], $qty, $price);
            $stmt->execute();
            $msg = 'Item added. The trigger recalculated the bill total.';
        }
    } catch (mysqli_sql_exception $e) {
        $err = $e->getMessage();
    }
}

$bills = rows($conn, "SELECT b.bill_id, CONCAT(p.first_name, ' ', p.last_name) AS patient,
        b.visit_id, b.admission_id, b.total_amount,
        COALESCE((SELECT SUM(amount) FROM payments WHERE bill_id = b.bill_id), 0) AS paid,
        b.total_amount - COALESCE((SELECT SUM(amount) FROM payments WHERE bill_id = b.bill_id), 0) AS balance,
        b.status
    FROM bills b JOIN patients p ON b.patient_id = p.patient_id
    ORDER BY b.bill_id");
$view = (int)($_GET['bill'] ?? 0);
$billOptions = options($conn, "SELECT b.bill_id, CONCAT('Bill ', b.bill_id, ' - ', p.first_name, ' ', p.last_name, ' (', b.status, ')')
                               FROM bills b JOIN patients p ON b.patient_id = p.patient_id ORDER BY b.bill_id");
?>
<h2>Bills</h2>
<?php flash($msg, $err); ?>
<?= table_html($bills) ?>

<h2>Bill details</h2>
<form method="get" class="box">
  <label>Show items and payments of
    <select name="bill"><?= $billOptions ?></select></label>
  <button>Show</button>
</form>
<?php
if ($view) {
    echo '<h3>Items of bill ' . h($view) . '</h3>';
    echo table_html(rows($conn, "SELECT bill_item_id, item_type, description, quantity, unit_price, line_total
                                 FROM bill_items WHERE bill_id = $view"));
    echo '<h3>Payments of bill ' . h($view) . '</h3>';
    echo table_html(rows($conn, "SELECT p.payment_id, p.amount, p.payment_method, p.paid_at,
                                        CONCAT(s.first_name, ' ', s.last_name) AS received_by
                                 FROM payments p JOIN staff s ON p.received_by = s.staff_id
                                 WHERE p.bill_id = $view"));
}
?>

<h2>Record a payment</h2>
<form method="post" class="box">
  <label>Bill <select name="bill_id"><?= $billOptions ?></select></label>
  <label>Amount <input type="number" step="0.01" min="0.01" name="amount" required></label>
  <label>Method
    <select name="payment_method"><option>Cash</option><option>Card</option><option>Mobile Banking</option><option>Insurance</option></select></label>
  <label>Received by
    <select name="received_by">
      <?= options($conn, "SELECT staff_id, CONCAT(first_name, ' ', last_name) FROM staff WHERE job_title = 'Cashier'") ?>
    </select></label>
  <button name="pay">Pay</button>
</form>
<p class="muted">Try paying more than the balance: a trigger refuses it.</p>

<h2>Add an item to a bill</h2>
<form method="post" class="box">
  <label>Bill <select name="bill_id"><?= $billOptions ?></select></label>
  <label>Type
    <select name="item_type"><option>Consultation</option><option>Room</option><option>Medicine</option><option>Lab Test</option><option>Other</option></select></label>
  <label>Description <input name="description" required></label>
  <label>Quantity <input type="number" name="quantity" min="1" value="1" required></label>
  <label>Unit price <input type="number" step="0.01" min="0" name="unit_price" required></label>
  <button name="item">Add item</button>
</form>
<?php require 'footer.php'; ?>
