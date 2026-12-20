# Hospital Management System

A DBMS course project: a **MySQL** database for a hospital (25 tables) with a **minimal PHP frontend**.
The main focus is the database design: constraints, joins, subqueries, views, stored procedures,
triggers and a transaction.

## What is inside

| Folder | Content |
|---|---|
| `database/` | All SQL files (schema, sample data, queries, procedures and triggers, demo script) |
| `app/` | Small PHP frontend (no framework, no external libraries) |
| `docs/` | ER diagram (25 entities, 34 relationships) |

## Database overview

25 tables in these groups:

- **Hospital structure:** `departments`, `specializations`, `rooms`, `beds`
- **People and accounts:** `users`, `doctors`, `nurses`, `staff`, `patients`, `insurance_providers`
- **Care:** `appointments`, `visits`, `diagnoses`, `admissions`
- **Medicines and pharmacy:** `medicines`, `prescriptions`, `prescription_items`, `suppliers`, `medicine_stock`
- **Laboratory:** `lab_tests`, `lab_orders`, `lab_results`
- **Billing:** `bills`, `bill_items`, `payments`

Database features used:

- Primary keys, foreign keys (with `RESTRICT`, `CASCADE`, `SET NULL`), `UNIQUE`, `CHECK`, `ENUM`, `DEFAULT`
- A generated column (`bill_items.line_total`)
- Indexes on frequently searched columns
- 5 views, 4 stored procedures, 6 triggers
- A transaction with rollback (`sp_admit_patient`)

## Requirements

- MySQL Server 8.x and MySQL Workbench
- PHP 8.x with the `mysqli` extension enabled

## Setup

### 1. Create the database

In MySQL Workbench, open and run these files **in this order** (lightning bolt button):

1. `database/schema.sql` creates `hms_db` and the 25 tables
2. `database/data.sql` inserts the sample data (run it only once)
3. `database/queries.sql` runs all SELECT queries and creates the 5 views
4. `database/programmability.sql` creates the triggers and stored procedures

### 2. Configure the PHP app

1. In the `app/` folder, copy `config.sample.php` to `config.php`.
2. Open `config.php` and put your MySQL root password in `$DB_PASS`.

`config.php` is listed in `.gitignore`, so your password is never committed.

### 3. Run the app

From the `app/` folder:

```
php -S localhost:8000
```

Open <http://localhost:8000> in your browser.

## Using the app

- **Dashboard:** counts, department workload view, pharmacy stock alerts view
- **Patients:** search, add, update phone, delete
- **Appointments:** book (through `sp_book_appointment`), cancel
- **Admissions:** admit (transaction in `sp_admit_patient`), discharge (`sp_discharge_patient`)
- **Billing:** record payments and add bill items (triggers update totals and status)
- **All Tables:** browse every table
- **Run All Queries:** runs every query from `database/queries.sql` and shows the results

## Live demo of procedures, triggers and transaction

`database/demo.sql` is a step-by-step script. **Do not run it all at once.**
Run one statement at a time (click inside it, press Ctrl+Enter in Workbench).
Steps marked `EXPECTED ERROR` are meant to fail: they prove that the rules work.
The script changes data. To reset, re-run `schema.sql`, `data.sql`,
`programmability.sql` and `queries.sql` in that order.

## Notes

- Passwords in the sample `users` rows are placeholders, not real hashes.
- The frontend is intentionally minimal; the database is the main part of the project.
