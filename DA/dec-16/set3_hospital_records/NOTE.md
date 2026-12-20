# Hospital Patient Records and Clinical Notes

Visits are in one wide sheet. Split it into Patient, Doctor, Department, Visit and Billing, and keep clinical notes in MongoDB.

Files: schema.sql, seed_data.sql, alter_table.sql, queries.sql, collections.js, er_diagram.md.

## Run

```bash
mysql -u root -p < schema.sql
mysql -u root -p < seed_data.sql
mysql -u root -p < alter_table.sql
mysql -u root -p < queries.sql
mongosh --file collections.js
```


---

# Set 3 notes

## Normalisation steps
Wide sheet: patient, address, doctor, department, visit date, diagnosis, prescription, bill amount, notes.

1. 1NF: one value per cell. Prescription can have many drugs, I kept it as one text field per visit for now (could be its own table later). Notes are free text and go to MongoDB.
2. Patient: name, address, phone depend only on the patient, repeated on every visit, so moved to patient table. Fixes update anomaly (address change).
3. Doctor and Department: department depends on the doctor, not on the visit (doctor -> department). That is a transitive dependency, so doctor table and department table.
4. Visit: visit date, diagnosis and prescription depend on the visit itself (visit_id) so stay in visit with patient_id and doctor_id as foreign keys.
5. Billing: bill amount depends on the visit and has its own status and rules (non negative, default Open), so separate billing table with visit_id unique.

## ALTER TABLE effects (alter_table.sql, real output)
| change | effect |
|---|---|
| add insurance_id to patient | new column is NULL for all 10 existing rows, so it had to be nullable. After update, patient 1 had INS-1001, others still NULL |
| rename billing to visit_bill | table list showed visit_bill, 12 rows still there. Foreign key and constraints move with it. Any query using the old name would now fail |
| drop check chk_bill_amount | before drop insert of -10 gave ERROR 3819 Check constraint 'chk_bill_amount' is violated. After drop the same insert worked and a row with -10.00 was saved. So dropping the constraint removes the protection, existing data is not changed |

## Query results (queries.sql)
Default status: bill inserted without status came out as Open.
November visits: Aarav Sharma, Bindu Menon, Chitra Devi, Dinesh Kumar, Esha Gupta.
Cardiology doctors (like 'Cardio%'): Dr. Anand Rao, Dr. Bhuvana S.
Deleting visit 13 also deleted its bill (cascade), counts went back to 12 visits and 12 bills.

Failing statements (real errors):
```
ERROR 1062 (23000) at line 35: Duplicate entry '12' for key 'billing.visit_id'
ERROR 3819 (HY000) at line 36: Check constraint 'chk_bill_amount' is violated.
ERROR 3819 (HY000) at line 37: Check constraint 'chk_visit_date' is violated.
```
The visit date check only has a lower limit (>= 2000-01-01) because MySQL does not allow curdate() inside a check.

## MongoDB
Clinical notes differ a lot (consultation has vitals and symptoms, lab has a list of tests), so documents fit better than columns. collections.js has two shapes and the diagnosis query. It was only syntax checked (node --check), not run on a server. Expected output: 'Hypertension' query returns 2 notes (patient 1, on 2026-11-02 and 2026-12-14), lab notes count is 2, and the last insert is rejected by the validator.

## Mongo output (collections.js)

```
Hypertension notes:
[
  {
    patient_id: 1,
    note_type: 'consultation',
    created_at: ISODate('2026-11-02T00:00:00.000Z')
  },
  {
    patient_id: 1,
    note_type: 'consultation',
    created_at: ISODate('2026-12-14T00:00:00.000Z')
  }
]
lab notes: 2
validation error: Document failed validation
```
