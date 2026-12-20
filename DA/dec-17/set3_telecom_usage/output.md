# Set 3 - Telecom Usage and Billing Reporting - output

This is the real output from MySQL (ran on my local mysql 8 server after loading schema_seed.sql). Each query is shown with its purpose and result.

## Query 1

Total voice call minutes for each plan. Data sessions are left out. NULL durations are skipped by SUM.

```sql
SELECT p.plan_name, COUNT(c.call_id) AS voice_calls, SUM(c.duration_min) AS total_minutes
FROM plans p
JOIN subscribers s ON s.plan_id = p.plan_id
LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
GROUP BY p.plan_id, p.plan_name
ORDER BY total_minutes DESC;
```

Output:

```
+-----------+-------------+---------------+
| plan_name | voice_calls | total_minutes |
+-----------+-------------+---------------+
| Premium   |           3 |           240 |
| Standard  |           3 |            80 |
| Unlimited |           1 |            30 |
| Basic     |           3 |            17 |
+-----------+-------------+---------------+
```

## Query 2

Subscribers whose data used in November 2026 is more than plan limit (GB x 1024 = MB). The date filter is in WHERE, the limit check is in HAVING. Imran's October usage is not counted.

```sql
SELECT s.sub_id, s.name, p.plan_name, p.data_limit_gb * 1024 AS limit_mb,
       SUM(c.data_mb) AS used_mb
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
JOIN call_records c ON c.sub_id = s.sub_id
WHERE c.start_time >= '2026-11-01' AND c.start_time < '2026-12-01'
GROUP BY s.sub_id, s.name, p.plan_name, p.data_limit_gb
HAVING SUM(c.data_mb) > p.data_limit_gb * 1024
ORDER BY used_mb DESC;
```

Output:

```
+--------+-------+-----------+----------+----------+
| sub_id | name  | plan_name | limit_mb | used_mb  |
+--------+-------+-----------+----------+----------+
|      4 | Dev   | Premium   |    30720 | 35000.00 |
|      3 | Charu | Standard  |    10240 | 11000.00 |
|      1 | Arjun | Basic     |     2048 |  2400.00 |
+--------+-------+-----------+----------+----------+
```

## Query 3

Revenue by invoice month, billed and the part already collected (paid).

```sql
SELECT DATE_FORMAT(inv_date, '%Y-%m') AS month,
       COUNT(*) AS invoices,
       SUM(amount) AS billed,
       SUM(CASE WHEN paid_date IS NOT NULL THEN amount ELSE 0 END) AS collected
FROM invoices
GROUP BY DATE_FORMAT(inv_date, '%Y-%m')
ORDER BY month;
```

Output:

```
+---------+----------+---------+-----------+
| month   | invoices | billed  | collected |
+---------+----------+---------+-----------+
| 2026-10 |        4 | 1696.00 |   1297.00 |
| 2026-11 |        8 | 4992.00 |   3695.00 |
| 2026-12 |        4 | 1396.00 |    399.00 |
+---------+----------+---------+-----------+
```

## Query 4

Unpaid invoices that crossed the due date by more than 15 days (today = 20 Dec 2026).

```sql
SELECT i.inv_id, s.name, i.due_date, i.amount,
       DATEDIFF('2026-12-20', i.due_date) AS days_overdue
FROM invoices i
JOIN subscribers s ON s.sub_id = i.sub_id
WHERE i.paid_date IS NULL
  AND DATEDIFF('2026-12-20', i.due_date) > 15
ORDER BY days_overdue DESC;
```

Output:

```
+--------+--------+------------+--------+--------------+
| inv_id | name   | due_date   | amount | days_overdue |
+--------+--------+------------+--------+--------------+
|      3 | Charu  | 2026-10-15 | 399.00 |           66 |
|      6 | Bala   | 2026-11-15 | 399.00 |           35 |
|      9 | Fatima | 2026-11-15 | 699.00 |           35 |
|     16 | Imran  | 2026-11-20 | 199.00 |           30 |
+--------+--------+------------+--------+--------------+
```

## Query 5

Subscribers that have no row in call_records.

```sql
SELECT s.sub_id, s.name, s.circle
FROM subscribers s
LEFT JOIN call_records c ON c.sub_id = s.sub_id
WHERE c.call_id IS NULL;
```

Output:

```
+--------+-------+------------+
| sub_id | name  | circle     |
+--------+-------+------------+
|     12 | Lata  | Karnataka  |
|     13 | Mohan | Tamil Nadu |
+--------+-------+------------+
```

## Query 6

ARPU (average revenue per user) by circle for November 2026. The month filter is in the ON clause of the LEFT JOIN so circles/subscribers with no invoice still count in the divisor.

```sql
-- arpu = billed amount / all subscribers of the circle
SELECT s.circle,
       COUNT(DISTINCT s.sub_id) AS subscribers,
       IFNULL(SUM(i.amount), 0) AS billed,
       ROUND(IFNULL(SUM(i.amount), 0) / COUNT(DISTINCT s.sub_id), 2) AS arpu
FROM subscribers s
LEFT JOIN invoices i ON i.sub_id = s.sub_id
                    AND i.inv_date >= '2026-11-01' AND i.inv_date < '2026-12-01'
GROUP BY s.circle
ORDER BY arpu DESC;
```

Output:

```
+------------+-------------+---------+--------+
| circle     | subscribers | billed  | arpu   |
+------------+-------------+---------+--------+
| Delhi      |           3 | 1698.00 | 566.00 |
| Kerala     |           3 | 1498.00 | 499.33 |
| Karnataka  |           3 |  999.00 | 333.00 |
| Tamil Nadu |           4 |  797.00 | 199.25 |
+------------+-------------+---------+--------+
```

## Query 7

How many subscribers each plan has and its share in percent.

```sql
SELECT p.plan_name, COUNT(s.sub_id) AS subscribers,
       ROUND(COUNT(s.sub_id) * 100 / SUM(COUNT(s.sub_id)) OVER (), 2) AS share_pct
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscribers DESC, p.plan_name;
```

Output:

```
+-----------+-------------+-----------+
| plan_name | subscribers | share_pct |
+-----------+-------------+-----------+
| Basic     |           4 |     30.77 |
| Standard  |           4 |     30.77 |
| Premium   |           3 |     23.08 |
| Unlimited |           2 |     15.38 |
+-----------+-------------+-----------+
```

## Query 8

Top 10 subscribers by total data used. Only 11 subscribers have data so the last one is cut.

```sql
SELECT s.name, s.circle, ROUND(SUM(c.data_mb) / 1024, 2) AS used_gb
FROM subscribers s
JOIN call_records c ON c.sub_id = s.sub_id
GROUP BY s.sub_id, s.name, s.circle
ORDER BY SUM(c.data_mb) DESC
LIMIT 10;
```

Output:

```
+--------+------------+---------+
| name   | circle     | used_gb |
+--------+------------+---------+
| Gopal  | Delhi      |   87.89 |
| Dev    | Karnataka  |   34.18 |
| Fatima | Delhi      |   24.41 |
| Jaya   | Kerala     |   11.72 |
| Charu  | Kerala     |   10.74 |
| Kiran  | Delhi      |    8.79 |
| Imran  | Tamil Nadu |    4.69 |
| Bala   | Tamil Nadu |    3.91 |
| Hema   | Karnataka  |    2.44 |
| Arjun  | Tamil Nadu |    2.34 |
+--------+------------+---------+
```

## Query 9

Task 2: formatted invoice number (INV-yyyymm-00000) and the due date status.

```sql
SELECT CONCAT('INV-', DATE_FORMAT(inv_date, '%Y%m'), '-', LPAD(inv_id, 5, '0')) AS invoice_no,
       due_date, paid_date,
       CASE
         WHEN paid_date IS NOT NULL AND paid_date <= due_date THEN 'Paid on time'
         WHEN paid_date IS NOT NULL THEN CONCAT('Paid late by ', DATEDIFF(paid_date, due_date), ' days')
         WHEN due_date < '2026-12-20' THEN CONCAT('Overdue by ', DATEDIFF('2026-12-20', due_date), ' days')
         ELSE CONCAT('Due in ', DATEDIFF(due_date, '2026-12-20'), ' days')
       END AS due_status
FROM invoices
ORDER BY inv_id;
```

Output:

```
+------------------+------------+------------+---------------------+
| invoice_no       | due_date   | paid_date  | due_status          |
+------------------+------------+------------+---------------------+
| INV-202610-00001 | 2026-10-15 | 2026-10-10 | Paid on time        |
| INV-202610-00002 | 2026-10-15 | 2026-10-12 | Paid on time        |
| INV-202610-00003 | 2026-10-15 | NULL       | Overdue by 66 days  |
| INV-202610-00004 | 2026-10-15 | 2026-10-14 | Paid on time        |
| INV-202611-00005 | 2026-11-15 | 2026-11-20 | Paid late by 5 days |
| INV-202611-00006 | 2026-11-15 | NULL       | Overdue by 35 days  |
| INV-202611-00007 | 2026-11-15 | 2026-11-16 | Paid late by 1 days |
| INV-202611-00008 | 2026-11-15 | 2026-11-10 | Paid on time        |
| INV-202611-00009 | 2026-11-15 | NULL       | Overdue by 35 days  |
| INV-202611-00010 | 2026-11-15 | 2026-11-14 | Paid on time        |
| INV-202612-00011 | 2026-12-15 | NULL       | Overdue by 5 days   |
| INV-202612-00012 | 2026-12-15 | NULL       | Overdue by 5 days   |
| INV-202612-00013 | 2026-12-15 | NULL       | Overdue by 5 days   |
| INV-202611-00014 | 2026-11-15 | 2026-11-12 | Paid on time        |
| INV-202612-00015 | 2026-12-15 | 2026-12-05 | Paid on time        |
| INV-202611-00016 | 2026-11-20 | NULL       | Overdue by 30 days  |
+------------------+------------+------------+---------------------+
```

## Query 10

Task 3: voice minutes per subscriber. Subscribers 5, 11, 12 and 13 show NULL (5 has only a voice row with no duration, the others have no voice rows).

```sql
SELECT s.sub_id, s.name, COUNT(c.call_id) AS voice_rows, SUM(c.duration_min) AS total_minutes
FROM subscribers s
LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
GROUP BY s.sub_id, s.name
ORDER BY s.sub_id;
```

Output:

```
+--------+--------+------------+---------------+
| sub_id | name   | voice_rows | total_minutes |
+--------+--------+------------+---------------+
|      1 | Arjun  |          1 |            12 |
|      2 | Bala   |          1 |            45 |
|      3 | Charu  |          1 |            20 |
|      4 | Dev    |          1 |           100 |
|      5 | Eswar  |          1 |          NULL |
|      6 | Fatima |          1 |            60 |
|      7 | Gopal  |          1 |            30 |
|      8 | Hema   |          1 |            15 |
|      9 | Imran  |          1 |             5 |
|     10 | Jaya   |          1 |            80 |
|     11 | Kiran  |          0 |          NULL |
|     12 | Lata   |          0 |          NULL |
|     13 | Mohan  |          0 |          NULL |
+--------+--------+------------+---------------+
```

## Query 11

Task 3: effect of the NULLs on COUNT, SUM and AVG.

```sql
SELECT COUNT(*) AS subscribers,
       COUNT(t.total_minutes) AS with_minutes,
       SUM(t.total_minutes) AS sum_minutes,
       AVG(t.total_minutes) AS avg_ignoring_null,
       AVG(IFNULL(t.total_minutes, 0)) AS avg_null_as_zero
FROM (SELECT s.sub_id, SUM(c.duration_min) AS total_minutes
      FROM subscribers s
      LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
      GROUP BY s.sub_id) t;
```

Output:

```
+-------------+--------------+-------------+-------------------+------------------+
| subscribers | with_minutes | sum_minutes | avg_ignoring_null | avg_null_as_zero |
+-------------+--------------+-------------+-------------------+------------------+
|          13 |            9 |         367 |           40.7778 |          28.2308 |
+-------------+--------------+-------------+-------------------+------------------+
```

## Effect of NULL on SUM and AVG (task 3)

Query 10 shows voice minutes per subscriber. Subscribers 5, 11, 12 and 13 get NULL, not 0. Eswar (5) has a voice row but its duration was not captured, so SUM of only NULLs gives NULL. The other three have no voice rows at all.

In query 11 there are 13 subscribers but only 9 have a total, COUNT(total_minutes) is 9. SUM is 367 (NULLs are skipped). AVG(total_minutes) = 367 / 9 = 40.78 because AVG ignores the NULL rows and divides only by 9. AVG(IFNULL(total_minutes, 0)) = 367 / 13 = 28.23 because now the 4 subscribers are counted as zero. So for "average minutes per subscriber" the second one is the honest number, while the first one is the average of only those who made calls.

Other functions used in task 2 (query 9): CONCAT, LPAD to make 5 digit invoice id, DATE_FORMAT for yyyymm, DATEDIFF and CASE for the status. ARPU in query 6 is for November only.

## MongoDB pipelines (task 5)

reports.js loads 18 usage events (all on 5 Nov 2026, UTC) and runs the three pipelines. Real output from mongosh:

```
hourly usage
{"_id":9,"events":4,"totalMb":12500}
{"_id":10,"events":3,"totalMb":4000}
{"_id":11,"events":2,"totalMb":20000}
{"_id":12,"events":3,"totalMb":4300}
{"_id":13,"events":2,"totalMb":9000}
{"_id":14,"events":4,"totalMb":27000}
average session length by type
{"_id":"DATA","sessions":9,"avgMin":66.11}
{"_id":"VOICE","sessions":9,"avgMin":27.33}
busiest tower
{"_id":"TWR-101","events":8,"totalMb":16000}
```

Hourly usage groups by $hour of startedAt. Average session length is split by VOICE and DATA. For busiest tower I sort by event count and take the first one, with _id as a second sort key so a tie gives the same answer every time.
