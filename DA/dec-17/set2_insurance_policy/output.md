# Set 2 - Insurance Policy Reporting - output

This is the real output from MySQL (ran on my local mysql 8 server after loading schema_seed.sql). Each query is shown with its purpose and result.

## Query 1

Active policies whose end date falls in the next 30 days (from 20 Dec 2026), so renewal team can call the customers.

```sql
SELECT p.policy_id, p.policy_no, c.name, p.end_date,
       DATEDIFF(p.end_date, '2026-12-20') AS days_left
FROM policies p
JOIN customers c ON c.cust_id = p.cust_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN '2026-12-20' AND DATE_ADD('2026-12-20', INTERVAL 30 DAY)
ORDER BY p.end_date;
```

Output:

```
+-----------+---------------+-------------+------------+-----------+
| policy_id | policy_no     | name        | end_date   | days_left |
+-----------+---------------+-------------+------------+-----------+
|         3 | POL-2024-0003 | Bhavna Rao  | 2026-12-24 |         4 |
|        13 | POL-2026-0013 | Deepa Nair  | 2026-12-31 |        11 |
|         1 | POL-2025-0001 | Anil Sharma | 2027-01-09 |        20 |
+-----------+---------------+-------------+------------+-----------+
```

## Query 2

Total premium money received for each product.

```sql
SELECT pr.product_name, COUNT(*) AS payments, SUM(m.amount) AS premium_collected
FROM premiums m
JOIN policies p ON p.policy_id = m.policy_id
JOIN products pr ON pr.product_id = p.product_id
GROUP BY pr.product_id, pr.product_name
ORDER BY premium_collected DESC;
```

Output:

```
+--------------+----------+-------------------+
| product_name | payments | premium_collected |
+--------------+----------+-------------------+
| Life         |        3 |          95000.00 |
| Health       |        4 |          79000.00 |
| Motor        |        6 |          50500.00 |
| Home         |        3 |          14000.00 |
+--------------+----------+-------------------+
```

## Query 3

Customers holding more than one ACTIVE policy. WHERE removes the non active ones, HAVING keeps only customers with count above 1.

```sql
SELECT c.cust_id, c.name, COUNT(*) AS active_policies
FROM customers c
JOIN policies p ON p.cust_id = c.cust_id
WHERE p.status = 'ACTIVE'
GROUP BY c.cust_id, c.name
HAVING COUNT(*) > 1;
```

Output:

```
+---------+-------------+-----------------+
| cust_id | name        | active_policies |
+---------+-------------+-----------------+
|       1 | Anil Sharma |               2 |
|       2 | Bhavna Rao  |               2 |
|       3 | Chandru M   |               2 |
|       4 | Deepa Nair  |               2 |
+---------+-------------+-----------------+
```

## Query 4

Claim ratio per product = approved claims / premium collected. Premiums and claims are totalled in separate subqueries so the join does not repeat rows.

```sql
-- ratio = approved claim amount / premium collected
-- premiums and claims are totalled separately first, otherwise rows get repeated by the join
SELECT pr.product_name,
       IFNULL(pm.collected, 0) AS premium_collected,
       IFNULL(cl.paid, 0) AS claims_paid,
       ROUND(IFNULL(cl.paid, 0) * 100 / pm.collected, 2) AS claim_ratio_pct
FROM products pr
LEFT JOIN (SELECT p.product_id, SUM(m.amount) AS collected
           FROM premiums m JOIN policies p ON p.policy_id = m.policy_id
           GROUP BY p.product_id) pm ON pm.product_id = pr.product_id
LEFT JOIN (SELECT p.product_id, SUM(c.approved_amount) AS paid
           FROM claims c JOIN policies p ON p.policy_id = c.policy_id
           GROUP BY p.product_id) cl ON cl.product_id = pr.product_id
ORDER BY claim_ratio_pct DESC;
```

Output:

```
+--------------+-------------------+-------------+-----------------+
| product_name | premium_collected | claims_paid | claim_ratio_pct |
+--------------+-------------------+-------------+-----------------+
| Home         |          14000.00 |    12000.00 |           85.71 |
| Health       |          79000.00 |    53000.00 |           67.09 |
| Motor        |          50500.00 |    18000.00 |           35.64 |
| Life         |          95000.00 |        0.00 |            0.00 |
+--------------+-------------------+-------------+-----------------+
```

## Query 5

Policies that never had a claim (LEFT JOIN and IS NULL).

```sql
SELECT p.policy_id, p.policy_no, p.status
FROM policies p
LEFT JOIN claims c ON c.policy_id = p.policy_id
WHERE c.claim_id IS NULL
ORDER BY p.policy_id;
```

Output:

```
+-----------+---------------+-----------+
| policy_id | policy_no     | status    |
+-----------+---------------+-----------+
|         4 | POL-2023-0004 | ACTIVE    |
|         7 | POL-2022-0007 | ACTIVE    |
|         8 | POL-2025-0008 | EXPIRED   |
|        10 | POL-2026-0010 | ACTIVE    |
|        11 | POL-2026-0011 | ACTIVE    |
|        12 | POL-2026-0012 | ACTIVE    |
|        14 | POL-2026-0014 | CANCELLED |
+-----------+---------------+-----------+
```

## Query 6

Average annual premium for each customer age band.

```sql
SELECT CASE
         WHEN FLOOR(DATEDIFF('2026-12-20', c.dob) / 365.25) < 30 THEN 'Under 30'
         WHEN FLOOR(DATEDIFF('2026-12-20', c.dob) / 365.25) < 45 THEN '30 to 44'
         WHEN FLOOR(DATEDIFF('2026-12-20', c.dob) / 365.25) < 60 THEN '45 to 59'
         ELSE '60 and above'
       END AS age_band,
       COUNT(*) AS policies,
       ROUND(AVG(p.annual_premium), 2) AS avg_premium
FROM policies p
JOIN customers c ON c.cust_id = p.cust_id
GROUP BY age_band
ORDER BY MIN(c.dob) DESC;
```

Output:

```
+--------------+----------+-------------+
| age_band     | policies | avg_premium |
+--------------+----------+-------------+
| Under 30     |        4 |    11500.00 |
| 30 to 44     |        4 |    13750.00 |
| 45 to 59     |        2 |    29500.00 |
| 60 and above |        4 |    21000.00 |
+--------------+----------+-------------+
```

## Query 7

Number of new policies started in each month of 2026.

```sql
SELECT DATE_FORMAT(start_date, '%Y-%m') AS month, COUNT(*) AS new_policies
FROM policies
WHERE start_date >= '2026-01-01'
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY month;
```

Output:

```
+---------+--------------+
| month   | new_policies |
+---------+--------------+
| 2026-01 |            1 |
| 2026-02 |            1 |
| 2026-03 |            1 |
| 2026-04 |            1 |
| 2026-05 |            1 |
| 2026-06 |            1 |
| 2026-07 |            1 |
| 2026-08 |            1 |
| 2026-12 |            1 |
+---------+--------------+
```

## Query 8

Top 5 agents by premium collected.

```sql
SELECT a.agent_name, COUNT(DISTINCT p.policy_id) AS policies, SUM(m.amount) AS premium
FROM agents a
JOIN policies p ON p.agent_id = a.agent_id
JOIN premiums m ON m.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY premium DESC
LIMIT 5;
```

Output:

```
+------------+----------+----------+
| agent_name | policies | premium  |
+------------+----------+----------+
| Manoj      |        2 | 59000.00 |
| Nisha      |        2 | 46000.00 |
| Ravi       |        3 | 43000.00 |
| Kiran      |        2 | 38000.00 |
| Suman      |        3 | 26500.00 |
+------------+----------+----------+
```

## Query 9

Task 2: masked policy number (first 4 and last 4 characters shown) and policy age band using CASE and DATEDIFF.

```sql
SELECT CONCAT(LEFT(policy_no, 4), REPEAT('X', LENGTH(policy_no) - 8), RIGHT(policy_no, 4)) AS masked_no,
       start_date,
       DATEDIFF('2026-12-20', start_date) AS age_days,
       CASE
         WHEN DATEDIFF('2026-12-20', start_date) < 90 THEN 'New (under 3 months)'
         WHEN DATEDIFF('2026-12-20', start_date) < 365 THEN 'Running (under 1 year)'
         WHEN DATEDIFF('2026-12-20', start_date) < 1095 THEN 'Mature (1 to 3 years)'
         ELSE 'Old (3 years and above)'
       END AS policy_age_band
FROM policies
ORDER BY start_date;
```

Output:

```
+---------------+------------+----------+-------------------------+
| masked_no     | start_date | age_days | policy_age_band         |
+---------------+------------+----------+-------------------------+
| POL-XXXXX0007 | 2022-04-10 |     1715 | Old (3 years and above) |
| POL-XXXXX0004 | 2023-03-01 |     1390 | Old (3 years and above) |
| POL-XXXXX0009 | 2025-07-20 |      518 | Mature (1 to 3 years)   |
| POL-XXXXX0008 | 2025-11-05 |      410 | Mature (1 to 3 years)   |
| POL-XXXXX0003 | 2025-12-25 |      360 | Running (under 1 year)  |
| POL-XXXXX0001 | 2026-01-10 |      344 | Running (under 1 year)  |
| POL-XXXXX0005 | 2026-02-15 |      308 | Running (under 1 year)  |
| POL-XXXXX0011 | 2026-03-12 |      283 | Running (under 1 year)  |
| POL-XXXXX0013 | 2026-04-01 |      263 | Running (under 1 year)  |
| POL-XXXXX0014 | 2026-05-10 |      224 | Running (under 1 year)  |
| POL-XXXXX0002 | 2026-06-01 |      202 | Running (under 1 year)  |
| POL-XXXXX0010 | 2026-07-20 |      153 | Running (under 1 year)  |
| POL-XXXXX0006 | 2026-08-01 |      141 | Running (under 1 year)  |
| POL-XXXXX0012 | 2026-12-01 |       19 | New (under 3 months)    |
+---------------+------------+----------+-------------------------+
```

## Query 10

Task 3: WHERE status = ACTIVE then HAVING on the total premium.

```sql
-- where filters rows before grouping, having filters the groups after
SELECT cust_id, COUNT(*) AS policies, SUM(annual_premium) AS total_premium
FROM policies
WHERE status = 'ACTIVE'
GROUP BY cust_id
HAVING SUM(annual_premium) > 25000
ORDER BY cust_id;
```

Output:

```
+---------+----------+---------------+
| cust_id | policies | total_premium |
+---------+----------+---------------+
|       1 |        2 |      30000.00 |
|       2 |        2 |      29000.00 |
|       3 |        2 |      38000.00 |
|       6 |        1 |      45000.00 |
+---------+----------+---------------+
```

## Query 11

Task 3: same query without the WHERE, to see the difference.

```sql
SELECT cust_id, COUNT(*) AS policies, SUM(annual_premium) AS total_premium
FROM policies
GROUP BY cust_id
HAVING SUM(annual_premium) > 25000
ORDER BY cust_id;
```

Output:

```
+---------+----------+---------------+
| cust_id | policies | total_premium |
+---------+----------+---------------+
|       1 |        2 |      30000.00 |
|       2 |        2 |      29000.00 |
|       3 |        2 |      38000.00 |
|       6 |        2 |      59000.00 |
|       7 |        2 |      46000.00 |
+---------+----------+---------------+
```

## Query 12

Average days from claim date to settled date, same number the mongo pipeline gives for its data (different sample, see notes).

```sql
SELECT COUNT(*) AS settled_claims, ROUND(AVG(DATEDIFF(settled_date, claim_date)), 2) AS avg_days
FROM claims
WHERE status = 'SETTLED';
```

Output:

```
+----------------+----------+
| settled_claims | avg_days |
+----------------+----------+
|              5 |    14.80 |
+----------------+----------+
```

## WHERE vs HAVING (task 3)

WHERE works on single rows before GROUP BY, so it cannot use SUM or COUNT. HAVING works on the groups after GROUP BY, so it can use aggregate functions.

In query 10 the WHERE removes the non ACTIVE policies first and then HAVING keeps customers whose active premium is above 25000. Customer 6 (Farhan) has one active policy of 45000 so he comes with 1 policy. In query 11 I removed the WHERE, so the expired policy (14000) is also added and customer 6 shows 2 policies and 59000. Customer 7 also appears now (22000 + 24000 = 46000) though one of his policies is expired. So the position of the filter changes the answer, the status filter should be in WHERE because it is a row condition, and the total check must be in HAVING.

Query 3 uses both: WHERE status = 'ACTIVE' and HAVING COUNT(*) > 1.

## Task 2 functions

In MySQL I use DATE_ADD(date, INTERVAL 30 DAY) to add days (query 1). DATEDIFF(end, start) gives the difference in days (it takes only 2 arguments). CASE is used for age bands in query 6 and 9. For masking I used LEFT, REPEAT, LENGTH and RIGHT (query 9), for example POL-2026-0012 becomes POL-XXXXX0012.

## MongoDB pipelines (task 5)

reports.js loads 12 claim notes in the claims_notes collection and runs the pipelines. Real output from mongosh:

```
claims per status
{"_id":"SETTLED","total":7}
{"_id":"OPEN","total":3}
{"_id":"REJECTED","total":2}
average settlement days by damage category
{"_id":"Fire","claims":1,"avgDays":18}
{"_id":"Collision","claims":3,"avgDays":15}
{"_id":"Hospitalisation","claims":3,"avgDays":14}
average settlement days overall
{"_id":null,"claims":7,"avgDays":15}
top 3 damage categories
{"_id":"Collision","total":4}
{"_id":"Hospitalisation","total":3}
{"_id":"Theft","total":2}
```

The collection is a separate small sample (12 claims, 7 settled), so average settlement is 15 days here, while the sql claims table has 5 settled claims with 14.8 days (query 12). Both use the same idea, settled date minus filed date. $dateDiff gives the days between the two dates.
