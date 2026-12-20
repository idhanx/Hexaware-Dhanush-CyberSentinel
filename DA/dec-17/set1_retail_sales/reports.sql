-- retail sales reports (mysql 8)
USE retail_db;

-- query 1 : top 5 products by revenue
SELECT p.pname, p.category, SUM(oi.qty) AS units_sold, SUM(oi.line_total) AS revenue
FROM order_items oi
JOIN products p ON p.prod_id = oi.prod_id
GROUP BY p.prod_id, p.pname, p.category
ORDER BY revenue DESC
LIMIT 5;

-- query 2 : month wise sales
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.line_total) AS sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- query 3 : customers with more than 3 orders
SELECT c.cust_id, c.name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON o.cust_id = c.cust_id
GROUP BY c.cust_id, c.name
HAVING COUNT(o.order_id) > 3;

-- query 4 : average basket value per city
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

-- query 5 : orders without payment
SELECT o.order_id, c.name, o.order_date
FROM orders o
JOIN customers c ON c.cust_id = o.cust_id
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.pay_id IS NULL;

-- query 6 : customers with no orders
SELECT c.cust_id, c.name, c.city
FROM customers c
LEFT JOIN orders o ON o.cust_id = c.cust_id
WHERE o.order_id IS NULL;

-- query 7 : category revenue share
SELECT p.category,
       SUM(oi.line_total) AS revenue,
       ROUND(SUM(oi.line_total) * 100 / SUM(SUM(oi.line_total)) OVER (), 2) AS share_pct
FROM order_items oi
JOIN products p ON p.prod_id = oi.prod_id
GROUP BY p.category
ORDER BY revenue DESC;

-- query 8 : day with highest sales
SELECT o.order_date, SUM(oi.line_total) AS day_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_date
ORDER BY day_sales DESC
LIMIT 1;

-- query 9 : customer friendly output column (task 2)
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

-- query 10 : null behaviour (task 3)
SELECT COUNT(*) AS count_star, COUNT(email) AS count_email
FROM customers;

-- query 11 : null behaviour on rating
SELECT COUNT(*) AS all_orders, COUNT(rating) AS rated_orders,
       SUM(rating) AS sum_rating,
       AVG(rating) AS avg_ignoring_null,
       SUM(rating) / COUNT(*) AS wrong_way,
       AVG(IFNULL(rating, 0)) AS avg_null_as_zero
FROM orders;
