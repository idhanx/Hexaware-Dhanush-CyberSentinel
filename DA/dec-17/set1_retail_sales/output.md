# Set 1 - Retail Sales Reporting - output

This is the real output from MySQL (ran on my local mysql 8 server after loading schema_seed.sql). Each query is shown with its purpose and result.

## Query 1

Top 5 products by revenue, so the team knows what sells most.

```sql
SELECT p.pname, p.category, SUM(oi.qty) AS units_sold, SUM(oi.line_total) AS revenue
FROM order_items oi
JOIN products p ON p.prod_id = oi.prod_id
GROUP BY p.prod_id, p.pname, p.category
ORDER BY revenue DESC
LIMIT 5;
```

Output:

```
+--------------+-------------+------------+-----------+
| pname        | category    | units_sold | revenue   |
+--------------+-------------+------------+-----------+
| Laptop       | Electronics |          3 | 165000.00 |
| Office Chair | Furniture   |          4 |  26000.00 |
| Keyboard     | Electronics |          5 |   6000.00 |
| Mouse        | Electronics |          6 |   3000.00 |
| Pen Pack     | Stationery  |         22 |   2640.00 |
+--------------+-------------+------------+-----------+
```

## Query 2

Month wise orders and sales.

```sql
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.line_total) AS sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;
```

Output:

```
+-------------+--------+-----------+
| sales_month | orders | sales     |
+-------------+--------+-----------+
| 2026-10     |      4 | 119800.00 |
| 2026-11     |      5 |  12820.00 |
| 2026-12     |      5 |  72000.00 |
+-------------+--------+-----------+
```

## Query 3

Customers who placed more than 3 orders. HAVING is used because the count is only known after grouping.

```sql
SELECT c.cust_id, c.name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON o.cust_id = c.cust_id
GROUP BY c.cust_id, c.name
HAVING COUNT(o.order_id) > 3;
```

Output:

```
+---------+------------+--------------+
| cust_id | name       | total_orders |
+---------+------------+--------------+
|       1 | Arun Kumar |            4 |
+---------+------------+--------------+
```

## Query 4

Average basket value (value of one order) for each city. I first total each order in a CTE and then average it per city.

```sql
-- basket = total of one order
WITH basket AS (
    SELECT order_id, SUM(line_total) AS basket_value
    FROM order_items
    GROUP BY order_id
)
SELECT c.city, COUNT(*) AS orders, ROUND(AVG(b.basket_value), 2) AS avg_basket
FROM basket b
JOIN orders o ON o.order_id = b.order_id
JOIN customers c ON c.cust_id = o.cust_id
GROUP BY c.city
ORDER BY avg_basket DESC;
```

Output:

```
+-----------+--------+------------+
| city      | orders | avg_basket |
+-----------+--------+------------+
| Delhi     |      2 |   28350.00 |
| Kochi     |      3 |   19300.00 |
| Chennai   |      7 |   11688.57 |
| Bangalore |      2 |    4100.00 |
+-----------+--------+------------+
```

## Query 5

Orders that have no row in payments (LEFT JOIN and then IS NULL).

```sql
SELECT o.order_id, c.name, o.order_date
FROM orders o
JOIN customers c ON c.cust_id = o.cust_id
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.pay_id IS NULL;
```

Output:

```
+----------+-----------+------------+
| order_id | name      | order_date |
+----------+-----------+------------+
|        6 | Sneha Rao | 2026-11-02 |
|       13 | Karthik S | 2026-12-05 |
+----------+-----------+------------+
```

## Query 6

Customers who never placed an order.

```sql
SELECT c.cust_id, c.name, c.city
FROM customers c
LEFT JOIN orders o ON o.cust_id = c.cust_id
WHERE o.order_id IS NULL;
```

Output:

```
+---------+--------------+-------+
| cust_id | name         | city  |
+---------+--------------+-------+
|       7 | Vikram Singh | Delhi |
|       8 | Divya Menon  | Kochi |
+---------+--------------+-------+
```

## Query 7

How much of total revenue each category gives, in percent (window function over the grouped sums).

```sql
SELECT p.category,
       SUM(oi.line_total) AS revenue,
       ROUND(SUM(oi.line_total) * 100 / SUM(SUM(oi.line_total)) OVER (), 2) AS share_pct
FROM order_items oi
JOIN products p ON p.prod_id = oi.prod_id
GROUP BY p.category
ORDER BY revenue DESC;
```

Output:

```
+-------------+-----------+-----------+
| category    | revenue   | share_pct |
+-------------+-----------+-----------+
| Electronics | 174000.00 |     85.04 |
| Furniture   |  26000.00 |     12.71 |
| Stationery  |   4620.00 |      2.26 |
+-------------+-----------+-----------+
```

## Query 8

The single day with the highest sales.

```sql
SELECT o.order_date, SUM(oi.line_total) AS day_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_date
ORDER BY day_sales DESC
LIMIT 1;
```

Output:

```
+------------+-----------+
| order_date | day_sales |
+------------+-----------+
| 2026-12-05 |  56200.00 |
+------------+-----------+
```

## Query 9

Task 2: one readable text column for each customer using UPPER, CONCAT, DATE_FORMAT, DATEDIFF, ROUND and FORMAT.

```sql
-- using 2026-12-20 as today so the result does not change
SELECT CONCAT(UPPER(c.name), ' from ', c.city, ' - last order on ',
       DATE_FORMAT(MAX(o.order_date), '%d %b %Y'), ' (',
       DATEDIFF('2026-12-20', MAX(o.order_date)), ' days ago), spent Rs ',
       FORMAT(ROUND(SUM(oi.line_total), 0), 0)) AS customer_summary
FROM customers c
JOIN orders o ON o.cust_id = c.cust_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.cust_id, c.name, c.city
ORDER BY SUM(oi.line_total) DESC;
```

Output:

```
+------------------------------------------------------------------------------------+
| customer_summary                                                                   |
+------------------------------------------------------------------------------------+
| ARUN KUMAR from Chennai - last order on 25 Nov 2026 (25 days ago), spent Rs 65,320 |
| PRIYA NAIR from Kochi - last order on 05 Dec 2026 (15 days ago), spent Rs 57,900   |
| RAHUL VERMA from Delhi - last order on 01 Dec 2026 (19 days ago), spent Rs 56,700  |
| MEENA IYER from Chennai - last order on 12 Dec 2026 (8 days ago), spent Rs 14,100  |
| KARTHIK S from Bangalore - last order on 05 Dec 2026 (15 days ago), spent Rs 8,200 |
| SNEHA RAO from Chennai - last order on 02 Nov 2026 (48 days ago), spent Rs 2,400   |
+------------------------------------------------------------------------------------+
```

## Query 10

Task 3: COUNT(*) vs COUNT(column) on the email column which has NULLs.

```sql
SELECT COUNT(*) AS count_star, COUNT(email) AS count_email
FROM customers;
```

Output:

```
+------------+-------------+
| count_star | count_email |
+------------+-------------+
|          8 |           6 |
+------------+-------------+
```

## Query 11

Task 3: same idea with AVG on the rating column.

```sql
SELECT COUNT(*) AS all_orders, COUNT(rating) AS rated_orders,
       SUM(rating) AS sum_rating,
       AVG(rating) AS avg_ignoring_null,
       SUM(rating) / COUNT(*) AS wrong_way,
       AVG(IFNULL(rating, 0)) AS avg_null_as_zero
FROM orders;
```

Output:

```
+------------+--------------+------------+-------------------+-----------+------------------+
| all_orders | rated_orders | sum_rating | avg_ignoring_null | wrong_way | avg_null_as_zero |
+------------+--------------+------------+-------------------+-----------+------------------+
|         14 |            8 |         32 |            4.0000 |    2.2857 |           2.2857 |
+------------+--------------+------------+-------------------+-----------+------------------+
```

## NULL behaviour (task 3)

In my data 2 customers (Sneha and Vikram) have no email, so email is NULL for them. COUNT(*) counts every row, so it gives 8. COUNT(email) skips the NULLs, so it gives 6 (query 10).

The same thing happens in AVG. Only 8 of the 14 orders have a rating, the other 6 are NULL. AVG(rating) ignores the NULL rows, so it is 32 / 8 = 4.0. If I do SUM(rating) / COUNT(*) I get 32 / 14 = 2.2857, which is wrong because the unrated orders get counted as zero. AVG(IFNULL(rating,0)) also gives 2.2857 for the same reason. So I have to decide if a missing value should be ignored or treated as 0 (query 11).

## MongoDB pipelines (task 5)

reports.js loads the sample orders (same data as the sql) and runs 3 pipelines, each with $match, $group and $sort. Real output from mongosh below. It matches the sql results of queries 2, 1 and 4.

```
month wise sales
{"sales":119800,"month":"2026-10","orders":4}
{"sales":12820,"month":"2026-11","orders":5}
{"sales":72000,"month":"2026-12","orders":5}
top 5 products
{"_id":"Laptop","units":3,"revenue":165000}
{"_id":"Office Chair","units":4,"revenue":26000}
{"_id":"Keyboard","units":5,"revenue":6000}
{"_id":"Mouse","units":6,"revenue":3000}
{"_id":"Pen Pack","units":22,"revenue":2640}
average basket per city
{"orders":2,"city":"Delhi","avgBasket":28350}
{"orders":3,"city":"Kochi","avgBasket":19300}
{"orders":7,"city":"Chennai","avgBasket":11688.57}
{"orders":2,"city":"Bangalore","avgBasket":4100}
```

I used $unwind for month wise sales and top products so each item becomes its own row, and $map inside $addFields to get the basket value of one order for the third report.
