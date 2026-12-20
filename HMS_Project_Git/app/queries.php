<?php
require 'header.php';
// This page reads queries.sql and runs EVERY SELECT / EXPLAIN / SHOW in it.
$file = __DIR__ . '/../database/queries.sql';
?>
<h2>Run all queries</h2>
<?php
if (!is_readable($file)) {
    echo '<p class="err">Could not find <b>database/queries.sql</b>. Keep the project folder structure as it is.</p>';
    require 'footer.php';
    exit;
}

$text   = file_get_contents($file);
$chunks = preg_split('/;[ \t]*\r?\n/', $text);
$n = 0;
$out = '';

foreach ($chunks as $chunk) {
    $title = [];
    $sqlLines = [];
    foreach (preg_split('/\r?\n/', $chunk) as $line) {
        $t = trim($line);
        if ($t === '') continue;
        if (strpos($t, '--') === 0) {
            // skip decoration lines, keep the question text
            if (strpos($t, '-- ===') === 0 || strpos($t, '-- PART') === 0) continue;
            $title[] = trim(substr($t, 2));
        } else {
            $sqlLines[] = $line;
        }
    }
    $sql = trim(implode("\n", $sqlLines));
    if (!preg_match('/^(SELECT|EXPLAIN|SHOW)\b/i', $sql)) continue;   // skip USE and CREATE VIEW

    $n++;
    $out .= '<div class="q"><h3>#' . $n . ' &nbsp;' . h(implode(' ', $title)) . '</h3>';
    $out .= '<pre>' . h($sql) . ';</pre>';
    try {
        $out .= table_html(rows($conn, $sql));
    } catch (mysqli_sql_exception $e) {
        $out .= '<p class="err">' . h($e->getMessage()) . '</p>';
    }
    $out .= '</div>';
}
echo '<p>' . $n . ' queries ran from queries.sql. Scroll down to see them all.</p>';
echo $out;
require 'footer.php';
