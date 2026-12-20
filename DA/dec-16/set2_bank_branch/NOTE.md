# Bank Branch Accounts and Customer Activity

A branch keeps accounts in one flat sheet. Normalise it, build the tables, test DROP/TRUNCATE/DELETE and store activity logs in MongoDB.

Files: schema.sql, seed_data.sql, experiment.sql, queries.sql, failing_checks.sql, collections.js, er_diagram.md.

## Run

```bash
mysql -u root -p < schema.sql
mysql -u root -p < seed_data.sql
mysql -u root -p < experiment.sql
mysql -u root -p < queries.sql
mongosh --file collections.js
```


---

# Set 2 notes

## Normalisation and keys
Sheet columns: customer, address, account number, account type, branch, relationship manager, balance, last transaction text.

- 1NF: last transaction text had many things in one cell (type, amount, date), so I made a bank_txn table with one row per transaction.
- 2NF/3NF: customer address depends on customer only, so customer table. Branch depends on the manager (each manager sits in one branch), so branch moved to manager table.
- BCNF: in account the only determinant is account_number (and account_id), both are keys. manager_id -> branch_id is in the manager table where manager_id is the key. So every determinant is a key.

Keys in the original sheet: candidate key is account_number. A composite candidate key would be (customer, account type) if one customer has only one account per type, but I do not trust it because names can repeat, so I use account_number as the main candidate key and added account_id as surrogate (auto increment) primary key. bank_txn has no composite key, it has txn_id.

## Cascading rules (why)
| fk | rule | reason |
|---|---|---|
| account -> customer | delete restrict, update cascade | do not allow deleting a customer who still has money in accounts |
| account -> manager | delete restrict, update cascade | reassign accounts first |
| manager -> branch | delete restrict, update cascade | same |
| bank_txn -> account | delete restrict, update cascade | bank has to keep history, so an account with txns cannot be deleted (checked, error 1451) |

Check constraint: savings balance >= 0, current can be negative (overdraft). Failing examples (failing_checks.sql):
```
ERROR 3819 (HY000) at line 3: Check constraint 'chk_savings_bal' is violated.
ERROR 1062 (23000) at line 6: Duplicate entry 'ACC100001' for key 'account.account_number'
```

## DROP vs TRUNCATE vs DELETE (experiment.sql, real output)
Test table had 5 rows with ids 1 to 5.

| | DELETE | TRUNCATE | DROP |
|---|---|---|---|
| what it removes | rows (can use where) | all rows | whole table and structure |
| rollback | worked, inside txn count was 0 and after rollback it was 5 | did not work, after rollback count was 0 (ddl does implicit commit in mysql) | did not work, select after rollback gave ERROR 1146 table doesn't exist |
| auto increment id | not reset, next row after delete all got id 6 | reset, next row got id 1 | table is gone |

Note: in MySQL TRUNCATE cannot be rolled back, it commits straight away.

## Queries (queries.sql)
Last quarter = opened in the last 90 days, balance above 50000. Run on 2026-12-20 it gave ACC100002, ACC100003, ACC100006, ACC100008, ACC100009. Because dates in seed are relative to curdate(), the rows stay the same on any day (only the printed dates change).
Also did insert, update (ACC100004 balance 4500 -> 4600), delete of a new account, and IN / OR / BETWEEN queries.

## Why activity logs are better in MongoDB
Logs are written all the time and never updated, and each event can have different fields (device, ip, page). In MySQL this would mean a big table with lots of null columns or schema changes. A capped collection keeps the newest logs and removes old ones by itself, and it keeps insertion order so reading the latest events is fast. No joins or foreign keys are needed for logs, only customer_id as a plain field.

## Mongo query (collections.js, not run, only node --check)
Expected output: 20 documents inserted. The last five logins for customer 1 are the ones on 2026-12-15, 12-12, 12-10, 12-08 and 12-05 (newest first). Customer 1 has 7 logins in total.

## Mongo output (collections.js)

```
total docs: 20
[
  {
    customer_id: 1,
    event: 'login',
    ts: ISODate('2026-12-15T09:30:00.000Z'),
    device: 'mobile'
  },
  {
    customer_id: 1,
    event: 'login',
    ts: ISODate('2026-12-12T20:00:00.000Z'),
    device: 'web'
  },
  {
    customer_id: 1,
    event: 'login',
    ts: ISODate('2026-12-10T07:45:00.000Z'),
    device: 'mobile'
  },
  {
    customer_id: 1,
    event: 'login',
    ts: ISODate('2026-12-08T21:10:00.000Z'),
    device: 'web'
  },
  {
    customer_id: 1,
    event: 'login',
    ts: ISODate('2026-12-05T08:15:00.000Z'),
    device: 'mobile'
  }
]
```
