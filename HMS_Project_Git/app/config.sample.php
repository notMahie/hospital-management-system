<?php
// ---------- Database connection ----------
// 1) Copy this file to config.php  2) CHANGE THE PASSWORD to your MySQL root password.
$DB_HOST = 'localhost';
$DB_USER = 'root';
$DB_PASS = 'YOUR_MYSQL_PASSWORD';
$DB_NAME = 'hms_db';

// Make MySQL errors throw exceptions, so we can show them on screen.
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $conn = new mysqli($DB_HOST, $DB_USER, $DB_PASS, $DB_NAME);
    $conn->set_charset('utf8mb4');
} catch (mysqli_sql_exception $e) {
    die('<h3>Cannot connect to MySQL</h3><p>' . htmlspecialchars($e->getMessage()) .
        '</p><p>Check the password in config.php and that MySQL is running.</p>');
}

// ---------- Small helper functions ----------

// Make text safe to print inside HTML.
function h($s) {
    return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8');
}

// Run a SELECT and return all rows as an array.
function rows($conn, $sql) {
    $result = $conn->query($sql);
    return $result->fetch_all(MYSQLI_ASSOC);
}

// Turn an array of rows into an HTML table.
function table_html($rows) {
    if (!$rows) return '<p class="muted">No rows.</p>';
    $o = '<div class="scroll"><table><tr>';
    foreach (array_keys($rows[0]) as $col) $o .= '<th>' . h($col) . '</th>';
    $o .= '</tr>';
    foreach ($rows as $r) {
        $o .= '<tr>';
        foreach ($r as $v) {
            $o .= '<td>' . ($v === null ? '<span class="muted">NULL</span>' : h($v)) . '</td>';
        }
        $o .= '</tr>';
    }
    return $o . '</table></div>';
}

// Build <option> tags. The SQL must return 2 columns: value, label.
function options($conn, $sql) {
    $o = '';
    foreach (rows($conn, $sql) as $r) {
        $v = array_values($r);
        $o .= '<option value="' . h($v[0]) . '">' . h($v[1]) . '</option>';
    }
    return $o;
}

// Call a stored procedure and return the rows it prints (if any).
function run_call($conn, $sql) {
    $out = [];
    $conn->multi_query($sql);
    do {
        if ($res = $conn->store_result()) {
            $out = $res->fetch_all(MYSQLI_ASSOC);
            $res->free();
        }
    } while ($conn->more_results() && $conn->next_result());
    return $out;
}

// Escape text before putting it inside a CALL statement.
function esc($conn, $s) {
    return $conn->real_escape_string((string)$s);
}

// Show a green success message or a red error message.
function flash($msg, $err) {
    if ($msg) echo '<p class="ok">' . h($msg) . '</p>';
    if ($err) echo '<p class="err"><b>Database says:</b> ' . h($err) . '</p>';
}
