-- telecom usage and billing reports (mysql 8)
-- today is taken as 2026-12-20 so the output stays same
USE telecom_db;

-- query 1 : total call minutes per plan (voice only)
SELECT p.plan_name, COUNT(c.call_id) AS voice_calls, SUM(c.duration_min) AS total_minutes
FROM plans p
JOIN subscribers s ON s.plan_id = p.plan_id
LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
GROUP BY p.plan_id, p.plan_name
ORDER BY total_minutes DESC;

-- query 2 : subscribers exceeding their data limit in november 2026
SELECT s.sub_id, s.name, p.plan_name, p.data_limit_gb * 1024 AS limit_mb,
       SUM(c.data_mb) AS used_mb
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
JOIN call_records c ON c.sub_id = s.sub_id
WHERE c.start_time >= '2026-11-01' AND c.start_time < '2026-12-01'
GROUP BY s.sub_id, s.name, p.plan_name, p.data_limit_gb
HAVING SUM(c.data_mb) > p.data_limit_gb * 1024
ORDER BY used_mb DESC;

-- query 3 : month wise revenue (billed and collected)
SELECT DATE_FORMAT(inv_date, '%Y-%m') AS month,
       COUNT(*) AS invoices,
       SUM(amount) AS billed,
       SUM(CASE WHEN paid_date IS NOT NULL THEN amount ELSE 0 END) AS collected
FROM invoices
GROUP BY DATE_FORMAT(inv_date, '%Y-%m')
ORDER BY month;

-- query 4 : invoices overdue by more than 15 days
SELECT i.inv_id, s.name, i.due_date, i.amount,
       DATEDIFF('2026-12-20', i.due_date) AS days_overdue
FROM invoices i
JOIN subscribers s ON s.sub_id = i.sub_id
WHERE i.paid_date IS NULL
  AND DATEDIFF('2026-12-20', i.due_date) > 15
ORDER BY days_overdue DESC;

-- query 5 : subscribers with no usage
SELECT s.sub_id, s.name, s.circle
FROM subscribers s
LEFT JOIN call_records c ON c.sub_id = s.sub_id
WHERE c.call_id IS NULL;

-- query 6 : ARPU by circle for november 2026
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

-- query 7 : plan popularity
SELECT p.plan_name, COUNT(s.sub_id) AS subscribers,
       ROUND(COUNT(s.sub_id) * 100 / SUM(COUNT(s.sub_id)) OVER (), 2) AS share_pct
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscribers DESC, p.plan_name;

-- query 8 : top 10 data consumers (all records)
SELECT s.name, s.circle, ROUND(SUM(c.data_mb) / 1024, 2) AS used_gb
FROM subscribers s
JOIN call_records c ON c.sub_id = s.sub_id
GROUP BY s.sub_id, s.name, s.circle
ORDER BY SUM(c.data_mb) DESC
LIMIT 10;

-- query 9 : formatted invoice number and due date status (task 2)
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

-- query 10 : subscribers with missing usage rows (task 3)
SELECT s.sub_id, s.name, COUNT(c.call_id) AS voice_rows, SUM(c.duration_min) AS total_minutes
FROM subscribers s
LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
GROUP BY s.sub_id, s.name
ORDER BY s.sub_id;

-- query 11 : effect of null on sum and avg
SELECT COUNT(*) AS subscribers,
       COUNT(t.total_minutes) AS with_minutes,
       SUM(t.total_minutes) AS sum_minutes,
       AVG(t.total_minutes) AS avg_ignoring_null,
       AVG(IFNULL(t.total_minutes, 0)) AS avg_null_as_zero
FROM (SELECT s.sub_id, SUM(c.duration_min) AS total_minutes
      FROM subscribers s
      LEFT JOIN call_records c ON c.sub_id = s.sub_id AND c.record_type = 'VOICE'
      GROUP BY s.sub_id) t;
