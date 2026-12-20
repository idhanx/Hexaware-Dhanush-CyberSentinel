-- insurance policy reports (mysql 8)
-- today is taken as 2026-12-20 everywhere so the output stays same
USE insurance_db;

-- query 1 : policies expiring in next 30 days
SELECT p.policy_id, p.policy_no, c.name, p.end_date,
       DATEDIFF(p.end_date, '2026-12-20') AS days_left
FROM policies p
JOIN customers c ON c.cust_id = p.cust_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN '2026-12-20' AND DATE_ADD('2026-12-20', INTERVAL 30 DAY)
ORDER BY p.end_date;

-- query 2 : premium collected per product
SELECT pr.product_name, COUNT(*) AS payments, SUM(m.amount) AS premium_collected
FROM premiums m
JOIN policies p ON p.policy_id = m.policy_id
JOIN products pr ON pr.product_id = p.product_id
GROUP BY pr.product_id, pr.product_name
ORDER BY premium_collected DESC;

-- query 3 : customers with more than one active policy
SELECT c.cust_id, c.name, COUNT(*) AS active_policies
FROM customers c
JOIN policies p ON p.cust_id = c.cust_id
WHERE p.status = 'ACTIVE'
GROUP BY c.cust_id, c.name
HAVING COUNT(*) > 1;

-- query 4 : claim ratio per product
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

-- query 5 : policies without claims
SELECT p.policy_id, p.policy_no, p.status
FROM policies p
LEFT JOIN claims c ON c.policy_id = p.policy_id
WHERE c.claim_id IS NULL
ORDER BY p.policy_id;

-- query 6 : average premium by customer age band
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

-- query 7 : monthly new policies in 2026
SELECT DATE_FORMAT(start_date, '%Y-%m') AS month, COUNT(*) AS new_policies
FROM policies
WHERE start_date >= '2026-01-01'
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY month;

-- query 8 : top 5 agents by premium
SELECT a.agent_name, COUNT(DISTINCT p.policy_id) AS policies, SUM(m.amount) AS premium
FROM agents a
JOIN policies p ON p.agent_id = a.agent_id
JOIN premiums m ON m.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY premium DESC
LIMIT 5;

-- query 9 : policy age band and masked policy number (task 2)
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

-- query 10 : where vs having (task 3)
-- where filters rows before grouping, having filters the groups after
SELECT cust_id, COUNT(*) AS policies, SUM(annual_premium) AS total_premium
FROM policies
WHERE status = 'ACTIVE'
GROUP BY cust_id
HAVING SUM(annual_premium) > 25000
ORDER BY cust_id;

-- query 11 : same query but status check moved to having
SELECT cust_id, COUNT(*) AS policies, SUM(annual_premium) AS total_premium
FROM policies
GROUP BY cust_id
HAVING SUM(annual_premium) > 25000
ORDER BY cust_id;

-- query 12 : average settlement days (to compare with the mongo pipeline)
SELECT COUNT(*) AS settled_claims, ROUND(AVG(DATEDIFF(settled_date, claim_date)), 2) AS avg_days
FROM claims
WHERE status = 'SETTLED';
