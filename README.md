Hospital Management System (MySQL)

A database project for the Red & White Skill Education practical brief. It models patients, doctors, appointments, medical records, billing, departments, and the many-to-many relationship between doctors and departments. The script includes fictional sample data and demonstrates the requested SQL concepts.

## Requirements

- MySQL 8.0 or later (window functions, enforced `CHECK` constraints, and utf8mb4 collation support)
- A MySQL account allowed to create a database and tables

## Run

From a terminal with the MySQL client installed:

```sh
mysql -u YOUR_USER -p < hospital_management.sql
```

Or open `hospital_management.sql` in MySQL Workbench and execute the whole file. It creates and selects the `hospital_management` database, rebuilds the project tables, inserts sample rows, creates views, and runs demonstration SELECT queries. **Rerunning the file drops and recreates these project tables and their contents.** Do not point it at a database containing data you need to keep.

To inspect the result:

```sql
USE hospital_management;
SHOW TABLES;
SELECT * FROM vw_patient_risk;
SELECT * FROM vw_department_revenue;
```

## Schema

| Table | Purpose | Relationships |
|---|---|---|
| `patients` | Demographics and registration | One patient can have many appointments, medical records, and invoices |
| `doctors` | Specialty, availability, fee, and experience | One doctor can have many appointments and records |
| `appointments` | Patient/doctor visit schedule and status | References one patient and one doctor |
| `medical_records` | Diagnosis, prescription, and treatment date | References one patient and one doctor |
| `billing` | Invoice amount and payment status/date | References a patient and optionally one appointment |
| `departments` | Hospital departments | Unique department names |
| `doctor_department` | Doctor-to-department mapping | Composite primary key; supports many-to-many assignments |

Primary keys identify each entity. Foreign keys protect references and define update/delete behavior. Unique emails avoid duplicate contact records; a unique appointment key in `billing` permits at most one invoice per appointment. Amount and paid-date checks enforce basic billing rules. Indexes support common date, status, patient, doctor, and specialty lookups.

## What the script demonstrates

The script includes examples for INSERT/SELECT/UPDATE/DELETE (the mutations are commented), `WHERE`, `HAVING`-style grouping, `ORDER BY`, `LIMIT`, `AND`/`OR`/`NOT`, aggregates (`SUM`, `AVG`, `MAX`, `MIN`, `COUNT`), primary and foreign keys, joins, subqueries, date/time and string functions, window functions (`RANK` and running totals), and `CASE` classifications. The two views provide patient record risk levels and department paid revenue.

The task photos do not show every word of the intermediate task list. This implementation covers all named requirements visible in the brief and includes common supporting query examples.

## Notes

- Sample names, contact details, and clinical notes are fictional and use reserved `.test` email addresses.
- `registration_date` defaults to the current date. For historical seed data it is set explicitly.
- “Patients who have not visited in the past year” is interpreted as no non-cancelled appointment in the trailing year; edit that predicate if the assignment defines a visit differently.
- Revenue counts only invoices marked `Paid`; pending and cancelled invoices are excluded from department totals.
- This is a learning database, not a production hospital information system. Production use would require access controls, audit logging, privacy safeguards, backups, and validated clinical workflows.

## Repository files

- `hospital_management.sql` — database creation, schema, fictional sample data, views, and example queries.
- `README.md` — setup, schema relationships, and project notes.
