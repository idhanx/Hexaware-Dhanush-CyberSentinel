# Bank Funds Transfer

Money moves between accounts, either both debit and credit happen or neither.

Files: schema_seed.sql, transfer.sql, statement_cte.sql, transaction.js, isolation_note.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < transfer.sql
mysql -u root -p < statement_cte.sql
mongosh --file transaction.js   # needs a replica set
```

## Mongo output (transaction.js)

```
committed
[
  {
    _id: 101,
    holder: 'Arun',
    balance: 4000,
    status: 'ACTIVE'
  },
  {
    _id: 102,
    holder: 'Meena',
    balance: 3000,
    status: 'ACTIVE'
  }
]
```

## SQL output (statement_cte.sql)

```
+----+------------+----------+---------+---------------+--------------+
| rn | txn_date   | txn_type | amount  | balance_after | prev_balance |
+----+------------+----------+---------+---------------+--------------+
|  1 | 2026-01-02 | CREDIT   | 3000.00 |       3000.00 |         0.00 |
|  2 | 2026-01-05 | DEBIT    |  500.00 |       2500.00 |      3000.00 |
|  3 | 2026-01-10 | CREDIT   | 1500.00 |       4000.00 |      2500.00 |
|  4 | 2026-01-20 | DEBIT    | 1000.00 |       3000.00 |      4000.00 |
+----+------------+----------+---------+---------------+--------------+
```

## SQL output (transfer.sql)

```
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 5000.00 | ACTIVE |
|    102 | Meena  | 2000.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+-----------+
| result    |
+-----------+
| COMMITTED |
+-----------+
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 4000.00 | ACTIVE |
|    102 | Meena  | 3000.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+-------------+
| result      |
+-------------+
| ROLLED BACK |
+-------------+
ERROR 1644 (45000) at line 57: insufficient balance
+-------------+
| result      |
+-------------+
| ROLLED BACK |
+-------------+
ERROR 1644 (45000) at line 60: from account is not active
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 4000.00 | ACTIVE |
|    102 | Meena  | 3000.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+-------------+
| result      |
+-------------+
| ROLLED BACK |
+-------------+
ERROR 1644 (45000) at line 64: deliberate failure after debit
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 4000.00 | ACTIVE |
|    102 | Meena  | 3000.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 4000.00 | ACTIVE |
|    102 | Meena  | 3000.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+---------------------------+
| info                      |
+---------------------------+
| fee undone, transfer kept |
+---------------------------+
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 3800.00 | ACTIVE |
|    102 | Meena  | 3200.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+--------+--------+---------+--------+
| acc_id | holder | balance | status |
+--------+--------+---------+--------+
|    101 | Arun   | 3575.00 | ACTIVE |
|    102 | Meena  | 3400.00 | ACTIVE |
|    103 | Ravi   | 1500.00 | FROZEN |
+--------+--------+---------+--------+
+--------+--------+------------+----------+--------+
| txn_id | acc_id | txn_date   | txn_type | amount |
+--------+--------+------------+----------+--------+
|      9 |    101 | 2026-12-20 | FEE      |  25.00 |
+--------+--------+------------+----------+--------+
```
