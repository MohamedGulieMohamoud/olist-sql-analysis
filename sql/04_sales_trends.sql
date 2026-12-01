USE olist;

-- Q1A: How many orders were placed each month?
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;


-- Q1B: Orders and revenue per month (delivered orders only)
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.price), 2)     AS revenue
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;


-- Q1C: Month-over-month revenue growth (full months only: 2017-01 to 2018-08)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
           SUM(i.price) AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS previous_month,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
                 / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
WHERE month BETWEEN '2017-01' AND '2018-08'
ORDER BY month;


-- Q1D: The 3 busiest days
SELECT DATE(order_purchase_timestamp) AS day, COUNT(*) AS orders
FROM orders
GROUP BY day
ORDER BY orders DESC
LIMIT 3;



-- FINDINGS (Business question 1)
-- 1. Busiest month: November 2017 (7,544 orders), driven by Black Friday:
--    24 Nov 2017 alone had 1,176 orders, the busiest day in the data.
-- 2. Revenue jumped 52.4% from Oct to Nov 2017, then fell 26.5% in Dec.
-- 3. Jan-Aug 2018 revenue (7.22M) was 2.4x Jan-Aug 2017 (2.99M): +141%.
-- 4. From March 2018, monthly revenue levelled off at about 840k-980k:
--    growth slowed after the fast 2017 expansion.