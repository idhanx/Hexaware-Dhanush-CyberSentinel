# Output: Set 2 bank loan portfolio

Real output from MySQL 8, run with schema_seed.sql then advanced_reports.sql.

## query 1: loans overdue by more than 3 instalments (left join to repayments)

```sql
select l.loan_id, l.customer_id,
  least(l.tenure, timestampdiff(month, l.start_date, '2026-06-30')) as due,
  count(r.repay_id) as paid,
  least(l.tenure, timestampdiff(month, l.start_date, '2026-06-30')) - count(r.repay_id) as overdue
from loans l
left join repayments r on r.loan_id = l.loan_id
group by l.loan_id, l.customer_id, l.tenure, l.start_date
having overdue > 3;
```

```
+---------+-------------+------+------+---------+
| loan_id | customer_id | due  | paid | overdue |
+---------+-------------+------+------+---------+
|       2 |           1 |    5 |    1 |       4 |
|       3 |           2 |    8 |    3 |       5 |
+---------+-------------+------+------+---------+
```

## query 2: customers with loans in more than one branch (inner join, group)

```sql
select c.cust_name, count(distinct l.branch_id) as branches
from customers c
inner join loans l on l.customer_id = c.customer_id
group by c.customer_id, c.cust_name
having count(distinct l.branch_id) > 1;
```

```
+-----------+----------+
| cust_name | branches |
+-----------+----------+
| Arun      |        2 |
| Bala      |        2 |
+-----------+----------+
```

## query 3: guarantors who are also borrowers (self join on customers)

```sql
select distinct g.cust_name as guarantor
from guarantors gr
inner join customers g on g.customer_id = gr.customer_id
inner join loans l on l.customer_id = g.customer_id
order by g.cust_name;
```

```
+-----------+
| guarantor |
+-----------+
| Arun      |
| Chitra    |
+-----------+
```

## query 4: branches with no loans (left join, null check)

```sql
select b.branch_id, b.branch_name
from branches b
left join loans l on l.branch_id = b.branch_id
where l.loan_id is null;
```

```
+-----------+-------------+
| branch_id | branch_name |
+-----------+-------------+
|         4 | Velachery   |
+-----------+-------------+
```

## query 5: every loan with borrower and branch name (inner join)

```sql
select l.loan_id, c.cust_name, b.branch_name, l.amount
from loans l
inner join customers c on c.customer_id = l.customer_id
inner join branches b on b.branch_id = l.branch_id
order by l.loan_id;
```

```
+---------+-----------+-------------+-----------+
| loan_id | cust_name | branch_name | amount    |
+---------+-----------+-------------+-----------+
|       1 | Arun      | Anna Nagar  | 100000.00 |
|       2 | Arun      | T Nagar     |  50000.00 |
|       3 | Bala      | Anna Nagar  | 200000.00 |
|       4 | Chitra    | Anna Nagar  |  80000.00 |
|       5 | Divya     | T Nagar     | 120000.00 |
|       6 | Elan      | Adyar       | 300000.00 |
|       7 | Bala      | Adyar       |  60000.00 |
+---------+-----------+-------------+-----------+
```

## query 6: customers with no loans (left join, null check)

```sql
select c.cust_name
from customers c
left join loans l on l.customer_id = c.customer_id
where l.loan_id is null;
```

```
+-----------+
| cust_name |
+-----------+
| Farah     |
+-----------+
```

## query 7: repayments count and total paid per loan (left join)

```sql
select l.loan_id, count(r.repay_id) as payments, coalesce(sum(r.amount),0) as total_paid
from loans l
left join repayments r on r.loan_id = l.loan_id
group by l.loan_id
order by l.loan_id;
```

```
+---------+----------+------------+
| loan_id | payments | total_paid |
+---------+----------+------------+
|       1 |        6 |   54000.00 |
|       2 |        1 |    4500.00 |
|       3 |        3 |   27000.00 |
|       4 |        3 |   21000.00 |
|       5 |        2 |   21000.00 |
|       6 |        7 |   66500.00 |
|       7 |        2 |   10600.00 |
+---------+----------+------------+
```

## query 8: loans with no guarantor (left join, null check)

```sql
select l.loan_id, l.amount
from loans l
left join guarantors g on g.loan_id = l.loan_id
where g.guarantor_id is null;
```

```
+---------+----------+
| loan_id | amount   |
+---------+----------+
|       2 | 50000.00 |
|       4 | 80000.00 |
|       7 | 60000.00 |
+---------+----------+
```

## query 9: borrower and guarantor name per loan (customers joined twice)

```sql
select l.loan_id, c.cust_name as borrower, g.cust_name as guarantor
from loans l
inner join customers c on c.customer_id = l.customer_id
left join guarantors gr on gr.loan_id = l.loan_id
left join customers g on g.customer_id = gr.customer_id
order by l.loan_id;
```

```
+---------+----------+-----------+
| loan_id | borrower | guarantor |
+---------+----------+-----------+
|       1 | Arun     | Chitra    |
|       2 | Arun     | NULL      |
|       3 | Bala     | Farah     |
|       4 | Chitra   | NULL      |
|       5 | Divya    | Arun      |
|       6 | Elan     | Chitra    |
|       7 | Bala     | NULL      |
+---------+----------+-----------+
```

## query 10: loan count and total amount per branch, all branches shown (left join)

```sql
select b.branch_name, count(l.loan_id) as loans, coalesce(sum(l.amount),0) as total_amount
from branches b
left join loans l on l.branch_id = b.branch_id
group by b.branch_id, b.branch_name
order by b.branch_id;
```

```
+-------------+-------+--------------+
| branch_name | loans | total_amount |
+-------------+-------+--------------+
| Anna Nagar  |     3 |    380000.00 |
| T Nagar     |     2 |    170000.00 |
| Adyar       |     2 |    360000.00 |
| Velachery   |     0 |         0.00 |
+-------------+-------+--------------+
```

## query 11: uncorrelated, customers whose total exposure is above the bank wide average loan

```sql
select c.cust_name, sum(l.amount) as exposure
from customers c
inner join loans l on l.customer_id = c.customer_id
group by c.customer_id, c.cust_name
having sum(l.amount) > (select avg(amount) from loans);
```

```
+-----------+-----------+
| cust_name | exposure  |
+-----------+-----------+
| Arun      | 150000.00 |
| Bala      | 260000.00 |
| Elan      | 300000.00 |
+-----------+-----------+
```

## query 12: correlated, exposure in a branch above that branch's average loan

```sql
select c.cust_name, l.branch_id, sum(l.amount) as exposure
from loans l
inner join customers c on c.customer_id = l.customer_id
group by c.customer_id, c.cust_name, l.branch_id
having sum(l.amount) > (select avg(x.amount) from loans x where x.branch_id = l.branch_id);
```

```
+-----------+-----------+-----------+
| cust_name | branch_id | exposure  |
+-----------+-----------+-----------+
| Bala      |         1 | 200000.00 |
| Divya     |         2 | 120000.00 |
| Elan      |         3 | 300000.00 |
+-----------+-----------+-----------+
```

## query 13: customers with a loan but no repayment in last 60 days, on any of their loans

```sql
select c.cust_name
from customers c
where exists (select 1 from loans l where l.customer_id = c.customer_id)
  and not exists (
    select 1 from loans l
    inner join repayments r on r.loan_id = l.loan_id
    where l.customer_id = c.customer_id
      and r.paid_date >= date_sub('2026-06-30', interval 60 day)
  );
```

```
+-----------+
| cust_name |
+-----------+
| Bala      |
| Divya     |
+-----------+
```

## query 14: same but per loan (loans with no payment in last 60 days)

```sql
select l.loan_id, l.customer_id
from loans l
where not exists (
  select 1 from repayments r
  where r.loan_id = l.loan_id and r.paid_date >= date_sub('2026-06-30', interval 60 day)
);
```

```
+---------+-------------+
| loan_id | customer_id |
+---------+-------------+
|       2 |           1 |
|       3 |           2 |
|       7 |           2 |
|       5 |           4 |
+---------+-------------+
```

## query 15: branches whose highest loan is above the average of the branch maximums

```sql
select b.branch_name, max(l.amount) as highest
from branches b
inner join loans l on l.branch_id = b.branch_id
group by b.branch_id, b.branch_name
having max(l.amount) > (
  select avg(m.max_amt) from (
    select max(amount) as max_amt from loans group by branch_id
  ) m
);
```

```
+-------------+-----------+
| branch_name | highest   |
+-------------+-----------+
| Adyar       | 300000.00 |
+-------------+-----------+
```

## query 16: the average used in query 15 (to check by hand)

```sql
select avg(m.max_amt) as avg_of_max
from (select max(amount) as max_amt from loans group by branch_id) m;
```

```
+---------------+
| avg_of_max    |
+---------------+
| 206666.666667 |
+---------------+
```
