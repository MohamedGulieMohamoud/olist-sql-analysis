USE olist;

-- Q3A: Average delivery time and share of late orders
SELECT COUNT(*) AS delivered_orders,
       ROUND(AVG(DATEDIFF(order_delivered_customer_date,
                          order_purchase_timestamp)), 1) AS avg_delivery_days,
       SUM(CASE WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100 * SUM(CASE WHEN DATE(order_delivered_customer_date)
                                 > DATE(order_estimated_delivery_date)
                            THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
  
  
  -- Q3B: Delivery time and late % by customer state (slowest first)
SELECT c.customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date,
                          o.order_purchase_timestamp)), 1) AS avg_delivery_days,
       ROUND(100 * SUM(CASE WHEN DATE(o.order_delivered_customer_date)
                                 > DATE(o.order_estimated_delivery_date)
                            THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;


-- Q3C: Months with the highest late % (full months only)
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(*) AS orders,
       ROUND(100 * SUM(CASE WHEN DATE(order_delivered_customer_date)
                                 > DATE(order_estimated_delivery_date)
                            THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01'
GROUP BY month
ORDER BY late_pct DESC
LIMIT 4;

-- FINDINGS (Business question 3)
-- 1. Orders take 12.5 days on average to arrive; 6.8% arrive after the
--    promised date (6,534 of 96,470 delivered orders).
-- 2. Location matters most: SP (the biggest market) gets orders in 8.7 days,
--    while northern states wait 3x longer (RR 29.3, AP 27.2, AM 26.4 days).
-- 3. The far north is slow but rarely "late" (AM 2.8%), because Olist promises
--    longer delivery dates there. The worst at keeping promises are in the
--    northeast: AL 21.4%, MA 17.4%, SE 15.2% late.
-- 4. RJ is the 2nd-biggest market (12,350 orders) but 12.1% of its orders are
--    late, almost 3x SP's rate (4.5%): a priority to fix.
-- 5. Late deliveries peaked after busy periods: March 2018 (19.0%),
--    Feb 2018 (14.1%) and Nov 2017 / Black Friday (12.4%).