# Retail Inventory Reservation

Reserve stock when an order is placed and release it if payment fails.

Files: schema_seed.sql, reservation.sql, rank_report.sql, stock_update.js, explanation.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < reservation.sql
# reload schema_seed.sql before the next one
mysql -u root -p < rank_report.sql
mongosh --file stock_update.js
```

## Mongo output (stock_update.js)

```
headset matched: 1 modified: 1
{
  _id: 3,
  pname: 'Headset',
  category: 'Electronics',
  stock: 35,
  reserved: 5
}
tablet matched: 0 modified: 0
{
  _id: 4,
  pname: 'Tablet',
  category: 'Electronics',
  stock: 5,
  reserved: 0
}
{
  _id: 3,
  pname: 'Headset',
  category: 'Electronics',
  stock: 40,
  reserved: 0
}
```

## SQL output (rank_report.sql)

```
+-------------+----+--------+-------------+
| category    | rn | pname  | total_sales |
+-------------+----+--------+-------------+
| Electronics |  1 | Laptop |   300000.00 |
| Electronics |  2 | Phone  |   200000.00 |
| Electronics |  3 | Tablet |    90000.00 |
| Furniture   |  1 | Desk   |    32000.00 |
| Furniture   |  2 | Chair  |    18000.00 |
| Furniture   |  3 | Shelf  |     7500.00 |
+-------------+----+--------+-------------+
+---------+---------+-----------+------------+------------+------------+
| pname   | mon     | sales     | prev_sales | change_amt | next_sales |
+---------+---------+-----------+------------+------------+------------+
| Chair   | 2026-02 |  12000.00 |       NULL |       NULL |    6000.00 |
| Chair   | 2026-03 |   6000.00 |   12000.00 |   -6000.00 |       NULL |
| Desk    | 2026-01 |   8000.00 |       NULL |       NULL |   16000.00 |
| Desk    | 2026-02 |  16000.00 |    8000.00 |    8000.00 |    8000.00 |
| Desk    | 2026-03 |   8000.00 |   16000.00 |   -8000.00 |       NULL |
| Headset | 2026-01 |  20000.00 |       NULL |       NULL |   16000.00 |
| Headset | 2026-02 |  16000.00 |   20000.00 |   -4000.00 |   10000.00 |
| Headset | 2026-03 |  10000.00 |   16000.00 |   -6000.00 |       NULL |
| Laptop  | 2026-01 | 100000.00 |       NULL |       NULL |   50000.00 |
| Laptop  | 2026-02 |  50000.00 |  100000.00 |  -50000.00 |  150000.00 |
| Laptop  | 2026-03 | 150000.00 |   50000.00 |  100000.00 |       NULL |
| Monitor | 2026-03 |  48000.00 |       NULL |       NULL |       NULL |
| Phone   | 2026-01 |  60000.00 |       NULL |       NULL |  100000.00 |
| Phone   | 2026-02 | 100000.00 |   60000.00 |   40000.00 |   40000.00 |
| Phone   | 2026-03 |  40000.00 |  100000.00 |  -60000.00 |       NULL |
| Shelf   | 2026-03 |   7500.00 |       NULL |       NULL |       NULL |
| Tablet  | 2026-02 |  60000.00 |       NULL |       NULL |   30000.00 |
| Tablet  | 2026-03 |  30000.00 |   60000.00 |  -30000.00 |       NULL |
+---------+---------+-----------+------------+------------+------------+
```

## SQL output (reservation.sql)

```
+------------+---------+-------+
| product_id | pname   | stock |
+------------+---------+-------+
|          2 | Phone   |    25 |
|          3 | Headset |    40 |
|          4 | Tablet  |     5 |
+------------+---------+-------+
+---------------+
| orders_before |
+---------------+
|             6 |
+---------------+
+--------------+----------+
| result       | order_id |
+--------------+----------+
| ORDER PLACED |        7 |
+--------------+----------+
+------------+---------+-------+
| product_id | pname   | stock |
+------------+---------+-------+
|          2 | Phone   |    22 |
|          3 | Headset |    35 |
|          4 | Tablet  |     5 |
+------------+---------+-------+
+---------------------------+
| result                    |
+---------------------------+
| ORDER FAILED, ROLLED BACK |
+---------------------------+
ERROR 1644 (45000) at line 53: not enough stock for line 2
+------------+---------+-------+
| product_id | pname   | stock |
+------------+---------+-------+
|          2 | Phone   |    22 |
|          3 | Headset |    35 |
|          4 | Tablet  |     5 |
+------------+---------+-------+
+--------------+
| orders_after |
+--------------+
|            7 |
+--------------+
+-------------+
| lines_total |
+-------------+
|          20 |
+-------------+
+------------+---------+-------+
| product_id | pname   | stock |
+------------+---------+-------+
|          2 | Phone   |    25 |
|          3 | Headset |    40 |
|          4 | Tablet  |     5 |
+------------+---------+-------+
+------------+---------+-------------+-------+
| product_id | pname   | category    | stock |
+------------+---------+-------------+-------+
|          4 | Tablet  | Electronics |     5 |
|          1 | Laptop  | Electronics |    10 |
|          5 | Monitor | Electronics |    15 |
|          6 | Desk    | Furniture   |     8 |
|          8 | Shelf   | Furniture   |    12 |
+------------+---------+-------------+-------+
```
