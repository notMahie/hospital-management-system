<?php require_once __DIR__ . '/config.php'; ?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hospital Management System</title>
<style>
  body { font-family: Arial, Helvetica, sans-serif; margin: 0; background: #f4f6f8; color: #222; }
  header { background: #0b5c7a; color: #fff; padding: 10px 20px; }
  header h1 { margin: 0 0 8px 0; font-size: 20px; }
  nav a { color: #fff; margin-right: 14px; text-decoration: none; font-size: 14px; }
  nav a:hover { text-decoration: underline; }
  main { padding: 20px; max-width: 1200px; margin: auto; }
  h2 { border-bottom: 2px solid #0b5c7a; padding-bottom: 4px; }
  table { border-collapse: collapse; background: #fff; margin: 8px 0 20px 0; font-size: 14px; }
  th { background: #0b5c7a; color: #fff; text-align: left; }
  th, td { border: 1px solid #ccd3d9; padding: 5px 9px; }
  tr:nth-child(even) td { background: #f0f5f8; }
  .scroll { overflow-x: auto; }
  .muted { color: #888; }
  .ok  { background: #dff3e4; border-left: 4px solid #2e9e4f; padding: 8px 12px; }
  .err { background: #fde4e4; border-left: 4px solid #d33; padding: 8px 12px; }
  form.box { background: #fff; border: 1px solid #ccd3d9; padding: 12px; margin-bottom: 20px; }
  form.box label { display: inline-block; margin: 4px 10px 4px 0; font-size: 13px; }
  input, select, button { padding: 5px; font-size: 14px; }
  button { background: #0b5c7a; color: #fff; border: 0; padding: 6px 12px; cursor: pointer; }
  button.danger { background: #c0392b; }
  .cards { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 20px; }
  .card { background: #fff; border: 1px solid #ccd3d9; padding: 14px 20px; min-width: 150px; }
  .card .num { font-size: 28px; font-weight: bold; color: #0b5c7a; }
  pre { background: #272b33; color: #e8e8e8; padding: 10px; overflow-x: auto; font-size: 13px; }
  .q { background: #fff; border: 1px solid #ccd3d9; padding: 10px 14px; margin-bottom: 16px; }
  .q h3 { margin: 0 0 6px 0; font-size: 15px; color: #0b5c7a; }
  form.inline { display: inline; }
</style>
</head>
<body>
<header>
  <h1>Hospital Management System</h1>
  <nav>
    <a href="index.php">Dashboard</a>
    <a href="patients.php">Patients</a>
    <a href="appointments.php">Appointments</a>
    <a href="admissions.php">Admissions</a>
    <a href="billing.php">Billing</a>
    <a href="tables.php">All Tables</a>
    <a href="queries.php">Run All Queries</a>
  </nav>
</header>
<main>
