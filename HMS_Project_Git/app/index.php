<?php require 'header.php'; ?>
<h2>Dashboard</h2>
<?php
$cards = [
    'Patients'               => "SELECT COUNT(*) FROM patients",
    'Doctors'                => "SELECT COUNT(*) FROM doctors",
    'Upcoming appointments'  => "SELECT COUNT(*) FROM appointments WHERE status = 'Scheduled'",
    'Patients admitted now'  => "SELECT COUNT(*) FROM admissions WHERE status = 'Admitted'",
    'Available beds'         => "SELECT COUNT(*) FROM beds WHERE status = 'Available'",
    'Unpaid / partial bills' => "SELECT COUNT(*) FROM bills WHERE status <> 'Paid'",
];
echo '<div class="cards">';
foreach ($cards as $label => $sql) {
    $n = $conn->query($sql)->fetch_row()[0];
    echo '<div class="card"><div class="num">' . h($n) . '</div>' . h($label) . '</div>';
}
echo '</div>';

try {
    echo '<h2>Department workload (view: v_department_workload)</h2>';
    echo table_html(rows($conn, "SELECT * FROM v_department_workload ORDER BY total_appointments DESC"));

    echo '<h2>Pharmacy stock alerts (view: v_stock_alerts)</h2>';
    echo table_html(rows($conn, "SELECT * FROM v_stock_alerts ORDER BY alert, expiry_date"));
} catch (mysqli_sql_exception $e) {
    flash('', $e->getMessage() . '  (Did you run queries.sql to create the views?)');
}
require 'footer.php';
