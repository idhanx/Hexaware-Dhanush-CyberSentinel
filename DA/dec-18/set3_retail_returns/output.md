# Output: Set 3 retail returns and refunds

Real output from MySQL 8, run with schema_seed.sql then advanced_reports.sql.

## query 1: products with return rate above 10 percent (sold and returned qty summed separately first)

```sql
select p.product_name, sl.sold, coalesce(rt.returned,0) as returned,
  round(coalesce(rt.returned,0) * 100 / sl.sold, 1) as return_pct
from products p
inner join (select product_id, sum(qty) as sold from sales group by product_id) sl on sl.product_id = p.product_id
left join (select product_id, sum(qty) as returned from returns group by product_id) rt on rt.product_id = p.product_id
where coalesce(rt.returned,0) * 100 / sl.sold > 10;
```

```
+--------------+------+----------+------------+
| product_name | sold | returned | return_pct |
+--------------+------+----------+------------+
| Laptop       |   20 |        4 |       20.0 |
| Headset      |   30 |        6 |       20.0 |
+--------------+------+----------+------------+
```

## query 2: customers with returns but no refund (left join, null check)

```sql
select distinct c.cust_name, r.return_id
from returns r
inner join customers c on c.customer_id = r.customer_id
left join refunds f on f.return_id = r.return_id
where f.refund_id is null;
```

```
+-----------+-----------+
| cust_name | return_id |
+-----------+-----------+
| Priya     |         6 |
| Quinn     |         8 |
+-----------+-----------+
```

## query 3: store with the highest refund value

```sql
select store_name, total_refund
from store_refunds
where total_refund = (select max(total_refund) from store_refunds);
```

```
+------------+--------------+
| store_name | total_refund |
+------------+--------------+
| Central    |      1900.00 |
+------------+--------------+
```

## query 4: employees and their managers (self join, left so Gita stays)

```sql
select e.emp_name as employee, m.emp_name as manager
from employees e
left join employees m on m.emp_id = e.manager_id
order by e.emp_id;
```

```
+----------+---------+
| employee | manager |
+----------+---------+
| Gita     | NULL    |
| Hari     | Gita    |
| Indu     | Gita    |
| Jai      | Indu    |
| Kavi     | Indu    |
| Lata     | Hari    |
+----------+---------+
```

## query 5: every return with product, customer and store (inner joins)

```sql
select r.return_id, p.product_name, c.cust_name, s.store_name, r.reason
from returns r
inner join products p on p.product_id = r.product_id
inner join customers c on c.customer_id = r.customer_id
inner join stores s on s.store_id = r.store_id
order by r.return_id;
```

```
+-----------+--------------+-----------+------------+--------------+
| return_id | product_name | cust_name | store_name | reason       |
+-----------+--------------+-----------+------------+--------------+
|         1 | Laptop       | Mohan     | Central    | defect       |
|         2 | Laptop       | Nisha     | Hilltop    | defect       |
|         3 | Phone        | Mohan     | Central    | changed mind |
|         4 | Phone        | Omar      | Harbour    | defect       |
|         5 | Headset      | Nisha     | Hilltop    | wrong item   |
|         6 | Headset      | Priya     | Lakeside   | defect       |
|         7 | Cable        | Omar      | Harbour    | changed mind |
|         8 | Cable        | Quinn     | Central    | wrong item   |
+-----------+--------------+-----------+------------+--------------+
```

## query 6: refund total per store, stores with no refund also shown (left join inside the view)

```sql
select store_name, region, total_refund from store_refunds order by store_id;
```

```
+--------------+--------+--------------+
| store_name   | region | total_refund |
+--------------+--------+--------------+
| Central      | North  |      1900.00 |
| Hilltop      | North  |      1100.00 |
| Harbour      | South  |       500.00 |
| Lakeside     | South  |         0.00 |
| Desert Point | West   |         0.00 |
+--------------+--------+--------------+
```

## query 7: products that were never returned (left join, null check)

```sql
select p.product_name
from products p
left join returns r on r.product_id = p.product_id
where r.return_id is null;
```

```
+--------------+
| product_name |
+--------------+
| Bag          |
+--------------+
```

## query 8: returns and refunded money per reason (left join so unrefunded returns still count)

```sql
select r.reason, count(*) as returns, coalesce(sum(f.amount),0) as refunded
from returns r
left join refunds f on f.return_id = r.return_id
group by r.reason;
```

```
+--------------+---------+----------+
| reason       | returns | refunded |
+--------------+---------+----------+
| defect       |       4 |  2400.00 |
| changed mind |       2 |   500.00 |
| wrong item   |       2 |   600.00 |
+--------------+---------+----------+
```

## query 9: returns with feedback rating, no feedback shows null (left join)

```sql
select r.return_id, fb.rating, fb.comment
from returns r
left join returns_feedback fb on fb.return_id = r.return_id
order by r.return_id;
```

```
+-----------+--------+-------------------+
| return_id | rating | comment           |
+-----------+--------+-------------------+
|         1 |      2 | screen flickers   |
|         2 |      3 | ok replacement    |
|         3 |   NULL | NULL              |
|         4 |   NULL | NULL              |
|         5 |      1 | wrong colour sent |
|         6 |      2 | no refund yet     |
|         7 |   NULL | NULL              |
|         8 |   NULL | NULL              |
+-----------+--------+-------------------+
```

## query 10: full join of returns and refunds (mysql has no full join: left join union right join)

```sql
-- shows returns without refund and the goodwill refund without a return
select r.return_id, f.refund_id, f.amount
from returns r
left join refunds f on f.return_id = r.return_id
union
select r.return_id, f.refund_id, f.amount
from returns r
right join refunds f on f.return_id = r.return_id
order by refund_id, return_id;
```

```
+-----------+-----------+---------+
| return_id | refund_id | amount  |
+-----------+-----------+---------+
|         6 |      NULL |    NULL |
|         8 |      NULL |    NULL |
|         1 |         1 | 1500.00 |
|         2 |         2 |  500.00 |
|         3 |         3 |  400.00 |
|         4 |         4 |  400.00 |
|         5 |         5 |  600.00 |
|         7 |         6 |  100.00 |
|      NULL |         7 |  100.00 |
+-----------+-----------+---------+
```

## query 11: IN, returns that have a refund

```sql
select return_id from returns
where return_id in (select return_id from refunds);
```

```
+-----------+
| return_id |
+-----------+
|         1 |
|         2 |
|         3 |
|         4 |
|         5 |
|         7 |
+-----------+
```

## query 12: NOT IN, returns without refund. WRONG: refund 7 has return_id null so this gives no rows

```sql
select return_id from returns
where return_id not in (select return_id from refunds);
```

```
(empty set, 0 rows)
```

## query 13: why, a comparison with null is unknown (neither true nor false)

```sql
select 6 not in (1,2,3) as without_null, 6 not in (1,2,null) as with_null;
```

```
+--------------+-----------+
| without_null | with_null |
+--------------+-----------+
|            1 |      NULL |
+--------------+-----------+
```

## query 14: fix 1, NOT EXISTS gives the right answer (returns 6 and 8)

```sql
select r.return_id from returns r
where not exists (select 1 from refunds f where f.return_id = r.return_id);
```

```
+-----------+
| return_id |
+-----------+
|         6 |
|         8 |
+-----------+
```

## query 15: fix 2, filter the nulls out inside the subquery

```sql
select return_id from returns
where return_id not in (select return_id from refunds where return_id is not null);
```

```
+-----------+
| return_id |
+-----------+
|         6 |
|         8 |
+-----------+
```

## query 16: stores with refunds higher than at least one other store of the region (any)

```sql
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund > any (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);
```

```
+------------+--------+--------------+
| store_name | region | total_refund |
+------------+--------+--------------+
| Central    | North  |      1900.00 |
| Harbour    | South  |       500.00 |
+------------+--------+--------------+
```

## query 17: stores with refunds higher than every other store of the region (all)

```sql
-- Desert Point is alone in West, all over an empty set is true, so it shows up
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund > all (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);
```

```
+--------------+--------+--------------+
| store_name   | region | total_refund |
+--------------+--------+--------------+
| Central      | North  |      1900.00 |
| Harbour      | South  |       500.00 |
| Desert Point | West   |         0.00 |
+--------------+--------+--------------+
```

## query 18: stores with refunds lower than every other store of the region, empty set rule again

```sql
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund < all (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);
```

```
+--------------+--------+--------------+
| store_name   | region | total_refund |
+--------------+--------+--------------+
| Hilltop      | North  |      1100.00 |
| Lakeside     | South  |         0.00 |
| Desert Point | West   |         0.00 |
+--------------+--------+--------------+
```

## query 19: products that had a return with a refund above the average refund (three levels)

```sql
select product_name from products
where product_id in (
  select product_id from returns
  where return_id in (
    select return_id from refunds
    where amount > (select avg(amount) from refunds)
  )
);
```

```
+--------------+
| product_name |
+--------------+
| Laptop       |
| Headset      |
+--------------+
```

## query 20: customers who returned something at the store(s) with the highest refund value

```sql
select cust_name from customers
where customer_id in (
  select customer_id from returns
  where store_id in (
    select store_id from store_refunds
    where total_refund = (select max(total_refund) from store_refunds)
  )
);
```

```
+-----------+
| cust_name |
+-----------+
| Mohan     |
| Quinn     |
+-----------+
```
