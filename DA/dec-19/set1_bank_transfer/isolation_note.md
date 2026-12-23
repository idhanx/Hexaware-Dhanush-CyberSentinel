# Isolation levels note (set 1)

I used MySQL 8 (InnoDB). try/catch is done with a stored procedure using `DECLARE EXIT HANDLER FOR SQLEXCEPTION` and errors are raised with `SIGNAL` (this is like THROW). Rollback is `rollback;` inside the handler.

## Rollback evidence (real run, output is in NOTE.md)

| step                                  | acc 101 | acc 102 |
| ------------------------------------- | ------- | ------- |
| start                                 | 5000    | 2000    |
| transfer 1000 committed               | 4000    | 3000    |
| insufficient balance / frozen account | 4000    | 3000    |
| failure after debit (500)             | 4000    | 3000    |

The debit of 500 was done inside the transaction but the handler rolled it back, so balances did not change. With the savepoint, the fee step was undone (`rollback to savepoint before_fee`) but the transfer of 200 stayed: 101 went 4000 to 3800 and 102 went 3000 to 3200. After that a normal run with a 25 fee posted the fee (101 = 3575).

## READ COMMITTED vs SNAPSHOT

READ COMMITTED: every select sees the last committed data at the time of that statement. So if session B commits in between, session A reads a different value the second time (non repeatable read).

In REPEATABLE READ (the default in InnoDB) the whole transaction sees the data as it was at its first read, because it uses MVCC. This is the snapshot style behaviour in MySQL.

Two session example I ran (output is in NOTE.md). Balance of acc 102 was 1000:

| step | session A                              | session B                     |
| ---- | -------------------------------------- | ----------------------------- |
| 1    | start transaction, read balance = 1000 |                               |
| 2    |                                        | update balance = 1500, commit |
| 3    | read again                             |                               |

Result of step 3: READ COMMITTED gives 1500, REPEATABLE READ gives 1000 (still the snapshot).

## Mongo version

transaction.js does the same transfer with a session, startTransaction, two updates with $inc, an insert and commitTransaction (abortTransaction in the catch). It only works on a replica set. I could not run it here (no mongod running), I only checked the syntax with node --check.

Cost of a mongo transaction: needs a replica set, extra memory and oplog work, it holds locks and snapshot so long transactions are slow, there is a 60 second default time limit, and write conflicts throw TransientTransactionError so the app has to retry. In MySQL InnoDB it is normal and cheap, in Mongo it is better to design the data so that one document update is enough where possible.

Note: the server I used reports version 26.10 but it is MySQL 8 compatible, all the syntax used here is standard MySQL 8.

## Output of the two session run

```
---- session A level: READ COMMITTED
---- session B: update to 1500 and commit
step
B committed
+--------------+---------+
| step         | balance |
+--------------+---------+
| A first read | 1000.00 |
+--------------+---------+
+---------------+---------+
| step          | balance |
+---------------+---------+
| A second read | 1500.00 |
+---------------+---------+
---- session A level: REPEATABLE READ
---- session B: update to 1500 and commit
step
B committed
+--------------+---------+
| step         | balance |
+--------------+---------+
| A first read | 1000.00 |
+--------------+---------+
+---------------+---------+
| step          | balance |
+---------------+---------+
| A second read | 1000.00 |
+---------------+---------+
```

The two sessions are run like this:

```bash
# two sessions, run for real. A reads twice, B updates in between
S=/tmp/mysql.sock
for lvl in "READ COMMITTED" "REPEATABLE READ"; do
  mysql -uroot -S $S -e "update bank_db.accounts set balance = 1000 where acc_id = 102"
  echo "---- session A level: $lvl"
  (
    echo "use bank_db; set session transaction isolation level $lvl; start transaction;"
    echo "select 'A first read' as step, balance from accounts where acc_id = 102;"
    sleep 3
    echo "select 'A second read' as step, balance from accounts where acc_id = 102;"
    echo "commit;"
  ) | mysql -uroot -S $S -t &
  sleep 1
  echo "---- session B: update to 1500 and commit"
  mysql -uroot -S $S -e "update bank_db.accounts set balance = 1500 where acc_id = 102; select 'B committed' as step"
  wait
done
```
