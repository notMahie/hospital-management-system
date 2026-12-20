<?php
require 'header.php';
$tables = array_map(function ($r) { return array_values($r)[0]; }, rows($conn, "SHOW TABLES"));
$t = $_GET['t'] ?? '';
?>
<h2>All tables in hms_db (<?= count($tables) ?>)</h2>
<p>
<?php foreach ($tables as $name): ?>
  <a href="tables.php?t=<?= h($name) ?>"><?= $name === $t ? '<b>' . h($name) . '</b>' : h($name) ?></a> &nbsp;
<?php endforeach; ?>
</p>
<?php
// Only allow names that really exist in the database (safe)
if (in_array($t, $tables, true)) {
    $count = $conn->query("SELECT COUNT(*) FROM `$t`")->fetch_row()[0];
    echo '<h3>' . h($t) . ' (' . h($count) . ' rows, showing up to 200)</h3>';
    echo table_html(rows($conn, "SELECT * FROM `$t` LIMIT 200"));
}
require 'footer.php';
