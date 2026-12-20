# Output: Set 1 logistics shipments

Real output from MySQL 8, run with schema_seed.sql then advanced_reports.sql.

## query 1: shipments delayed more than 2 days with carrier name (inner join)

```sql
select s.ship_id, c.carrier_name, datediff(s.delivered_date, s.promised_date) as delay_days
from shipments s
inner join carriers c on c.carrier_id = s.carrier_id
where datediff(s.delivered_date, s.promised_date) > 2
order by s.ship_id;
```

```
+---------+--------------+------------+
| ship_id | carrier_name | delay_days |
+---------+--------------+------------+
|       1 | FastLine     |          4 |
|       5 | FastLine     |          4 |
|       7 | RoadKing     |          4 |
|      11 | RoadKing     |          3 |
+---------+--------------+------------+
```

## query 2: hubs with no outbound shipments (left join, null check)

```sql
select h.hub_id, h.hub_name
from hubs h
left join shipments s on s.origin_hub_id = h.hub_id
where s.ship_id is null;
```

```
+--------+-------------+
| hub_id | hub_name    |
+--------+-------------+
|      4 | Kolkata Hub |
+--------+-------------+
```

## query 3: employees with their supervisors (self join, left so the top boss stays)

```sql
select e.emp_name as employee, b.emp_name as supervisor
from employees e
left join employees b on b.emp_id = e.supervisor_id
order by e.emp_id;
```

```
+----------+------------+
| employee | supervisor |
+----------+------------+
| Asha     | NULL       |
| Ravi     | Asha       |
| Meena    | Asha       |
| Kiran    | Ravi       |
| Joe      | Meena      |
| Tara     | Meena      |
+----------+------------+
```

## query 4: shipment count per customer, including customers with none (left join)

```sql
select c.cust_name, count(s.ship_id) as shipments
from customers c
left join shipments s on s.customer_id = c.customer_id
group by c.customer_id, c.cust_name
order by c.customer_id;
```

```
+---------------+-----------+
| cust_name     | shipments |
+---------------+-----------+
| Acme Steel    |         5 |
| Birla Fabs    |         3 |
| Crown Infra   |         2 |
| Delta Works   |         1 |
| Eagle Tubes   |         1 |
| Zenith Metals |         0 |
+---------------+-----------+
```

## query 5: full join customers and shipments (mysql has no full join, so left join union right join)

```sql
select c.cust_name, s.ship_id
from customers c
left join shipments s on s.customer_id = c.customer_id
union
select c.cust_name, s.ship_id
from customers c
right join shipments s on s.customer_id = c.customer_id
order by ship_id, cust_name;
```

```
+---------------+---------+
| cust_name     | ship_id |
+---------------+---------+
| Zenith Metals |    NULL |
| Acme Steel    |       1 |
| Acme Steel    |       2 |
| Acme Steel    |       3 |
| Acme Steel    |       4 |
| Birla Fabs    |       5 |
| Birla Fabs    |       6 |
| Crown Infra   |       7 |
| Crown Infra   |       8 |
| Delta Works   |       9 |
| Birla Fabs    |      10 |
| Eagle Tubes   |      11 |
| Acme Steel    |      12 |
| NULL          |      13 |
+---------------+---------+
```

## query 6: shipments with origin and destination hub names (two joins to the same table)

```sql
select s.ship_id, o.hub_name as origin, d.hub_name as destination
from shipments s
inner join hubs o on o.hub_id = s.origin_hub_id
inner join hubs d on d.hub_id = s.dest_hub_id
order by s.ship_id;
```

```
+---------+-------------+-------------+
| ship_id | origin      | destination |
+---------+-------------+-------------+
|       1 | Chennai Hub | Mumbai Hub  |
|       2 | Chennai Hub | Delhi Hub   |
|       3 | Mumbai Hub  | Kolkata Hub |
|       4 | Delhi Hub   | Chennai Hub |
|       5 | Chennai Hub | Mumbai Hub  |
|       6 | Mumbai Hub  | Delhi Hub   |
|       7 | Mumbai Hub  | Delhi Hub   |
|       8 | Delhi Hub   | Mumbai Hub  |
|       9 | Chennai Hub | Mumbai Hub  |
|      10 | Mumbai Hub  | Kolkata Hub |
|      11 | Delhi Hub   | Chennai Hub |
|      12 | Chennai Hub | Mumbai Hub  |
|      13 | Chennai Hub | Mumbai Hub  |
+---------+-------------+-------------+
```

## query 7: total and average cost per carrier (inner join)

```sql
select c.carrier_name, count(*) as shipments, sum(s.cost) as total_cost, round(avg(s.cost),2) as avg_cost
from carriers c
inner join shipments s on s.carrier_id = c.carrier_id
group by c.carrier_id, c.carrier_name;
```

```
+---------------+-----------+------------+----------+
| carrier_name  | shipments | total_cost | avg_cost |
+---------------+-----------+------------+----------+
| FastLine      |         4 |    2550.00 |   637.50 |
| BlueDart Lite |         5 |    2100.00 |   420.00 |
| RoadKing      |         4 |    2500.00 |   625.00 |
+---------------+-----------+------------+----------+
```

## query 8: shipments that have no delivered event (left join, null check)

```sql
select s.ship_id, s.customer_id
from shipments s
left join delivery_events e on e.ship_id = s.ship_id and e.event_type = 'DELIVERED'
where e.event_id is null;
```

```
+---------+-------------+
| ship_id | customer_id |
+---------+-------------+
|      13 |        NULL |
|       9 |           4 |
+---------+-------------+
```

## query 9: event count and last event time per shipment (left join so ship 13 shows)

```sql
select s.ship_id, count(e.event_id) as events, max(e.event_time) as last_event
from shipments s
left join delivery_events e on e.ship_id = s.ship_id
group by s.ship_id
order by s.ship_id;
```

```
+---------+--------+---------------------+
| ship_id | events | last_event          |
+---------+--------+---------------------+
|       1 |      3 | 2026-01-09 15:00:00 |
|       2 |      2 | 2026-01-07 12:00:00 |
|       3 |      2 | 2026-01-08 16:00:00 |
|       4 |      2 | 2026-01-10 10:00:00 |
|       5 |      3 | 2026-01-13 14:00:00 |
|       6 |      2 | 2026-01-10 17:00:00 |
|       7 |      3 | 2026-01-16 11:00:00 |
|       8 |      2 | 2026-01-14 11:00:00 |
|       9 |      1 | 2026-01-10 08:00:00 |
|      10 |      2 | 2026-01-15 09:00:00 |
|      11 |      2 | 2026-01-19 09:00:00 |
|      12 |      2 | 2026-01-18 09:00:00 |
|      13 |      0 | NULL                |
+---------+--------+---------------------+
```

## query 10: employees who work in a different hub than their supervisor (self join)

```sql
select e.emp_name, eh.hub_name as emp_hub, b.emp_name as supervisor, bh.hub_name as boss_hub
from employees e
inner join employees b on b.emp_id = e.supervisor_id
inner join hubs eh on eh.hub_id = e.hub_id
inner join hubs bh on bh.hub_id = b.hub_id
where e.hub_id <> b.hub_id;
```

```
+----------+------------+------------+-------------+
| emp_name | emp_hub    | supervisor | boss_hub    |
+----------+------------+------------+-------------+
| Meena    | Mumbai Hub | Asha       | Chennai Hub |
| Tara     | Delhi Hub  | Meena      | Mumbai Hub  |
+----------+------------+------------+-------------+
```

## query 11: customers who shipped to every hub (double not exists)

```sql
select c.cust_name
from customers c
where not exists (
  select 1 from hubs h
  where not exists (
    select 1 from shipments s
    where s.customer_id = c.customer_id and s.dest_hub_id = h.hub_id
  )
);
```

```
+------------+
| cust_name  |
+------------+
| Acme Steel |
+------------+
```

## query 12: same question with count, to cross check

```sql
select c.cust_name
from customers c
where (select count(distinct s.dest_hub_id) from shipments s where s.customer_id = c.customer_id)
    = (select count(*) from hubs);
```

```
+------------+
| cust_name  |
+------------+
| Acme Steel |
+------------+
```

## query 13: carriers whose average delay is above the overall average

```sql
select c.carrier_name, round(avg(datediff(s.delivered_date, s.promised_date)),2) as avg_delay
from carriers c
inner join shipments s on s.carrier_id = c.carrier_id
where s.delivered_date is not null
group by c.carrier_id, c.carrier_name
having avg(datediff(s.delivered_date, s.promised_date)) >
  (select avg(datediff(delivered_date, promised_date)) from shipments where delivered_date is not null);
```

```
+--------------+-----------+
| carrier_name | avg_delay |
+--------------+-----------+
| FastLine     |      3.00 |
| RoadKing     |      2.25 |
+--------------+-----------+
```

## query 14: IN, customers who used carrier FastLine

```sql
select cust_name from customers
where customer_id in (select customer_id from shipments where carrier_id = 1);
```

```
+-------------+
| cust_name   |
+-------------+
| Acme Steel  |
| Birla Fabs  |
| Delta Works |
+-------------+
```

## query 15: EXISTS, hubs that received at least one shipment

```sql
select hub_name from hubs h
where exists (select 1 from shipments s where s.dest_hub_id = h.hub_id);
```

```
+-------------+
| hub_name    |
+-------------+
| Chennai Hub |
| Mumbai Hub  |
| Delhi Hub   |
| Kolkata Hub |
+-------------+
```

## query 16: ANY, shipments costing more than any shipment of Birla Fabs (customer 2)

```sql
select ship_id, cost from shipments
where cost > any (select cost from shipments where customer_id = 2)
order by ship_id;
```

```
+---------+--------+
| ship_id | cost   |
+---------+--------+
|       1 | 500.00 |
|       2 | 700.00 |
|       3 | 650.00 |
|       4 | 400.00 |
|       5 | 900.00 |
|       7 | 800.00 |
|       8 | 600.00 |
|       9 | 450.00 |
|      10 | 550.00 |
|      11 | 350.00 |
|      12 | 750.00 |
+---------+--------+
```

## query 17: ALL, shipments costing more than all shipments of RoadKing (carrier 3)

```sql
select ship_id, cost from shipments
where cost > all (select cost from shipments where carrier_id = 3)
order by ship_id;
```

```
+---------+--------+
| ship_id | cost   |
+---------+--------+
|       5 | 900.00 |
+---------+--------+
```

## query 18: query 14 as a join (distinct needed because a customer can have many shipments)

```sql
select distinct c.cust_name
from customers c
inner join shipments s on s.customer_id = c.customer_id
where s.carrier_id = 1;
```

```
+-------------+
| cust_name   |
+-------------+
| Acme Steel  |
| Birla Fabs  |
| Delta Works |
+-------------+
```

## query 19: query 13 as a join against a derived table with the overall average

```sql
select c.carrier_name, round(t.avg_delay,2) as avg_delay
from (
  select carrier_id, avg(datediff(delivered_date, promised_date)) as avg_delay
  from shipments where delivered_date is not null
  group by carrier_id
) t
inner join carriers c on c.carrier_id = t.carrier_id
inner join (
  select avg(datediff(delivered_date, promised_date)) as overall
  from shipments where delivered_date is not null
) o on t.avg_delay > o.overall;
```

```
+--------------+-----------+
| carrier_name | avg_delay |
+--------------+-----------+
| FastLine     |      3.00 |
| RoadKing     |      2.25 |
+--------------+-----------+
```

## query 20

```sql
select h.hub_name, t.second_cost
from hubs h
inner join (
  select s.origin_hub_id, max(s.cost) as second_cost
  from shipments s
  where s.cost < (select max(cost) from shipments x where x.origin_hub_id = s.origin_hub_id)
  group by s.origin_hub_id
) t on t.origin_hub_id = h.hub_id
order by h.hub_id;
```

```
+-------------+-------------+
| hub_name    | second_cost |
+-------------+-------------+
| Chennai Hub |      750.00 |
| Mumbai Hub  |      650.00 |
| Delhi Hub   |      400.00 |
+-------------+-------------+
```
