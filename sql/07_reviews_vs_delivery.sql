USE olist;

-- Q4A: Review scores for late vs on-time orders
WITH delivered AS (
    SELECT order_id,
           CASE WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 'Late' ELSE 'On time' END AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT d.delivery_status,
       COUNT(*)                     AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)
                 / COUNT(*), 1)      AS negative_pct,
       ROUND(100 * SUM(CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END)
                 / COUNT(*), 1)      AS five_star_pct
FROM delivered d
JOIN reviews r ON d.order_id = r.order_id
GROUP BY d.delivery_status;


-- Q4B: Review score by how many days late the order was
WITH delivered AS (
    SELECT order_id,
           DATEDIFF(order_delivered_customer_date,
                    order_estimated_delivery_date) AS days_late
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
),
grouped AS (
    SELECT order_id,
           CASE WHEN days_late <= 0 THEN '1. On time or early'
                WHEN days_late <= 3 THEN '2. 1-3 days late'
                WHEN days_late <= 7 THEN '3. 4-7 days late'
                ELSE '4. 8+ days late' END AS lateness
    FROM delivered
)
SELECT g.lateness,
       COUNT(*)                      AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)
                 / COUNT(*), 1)       AS negative_pct
FROM grouped g
JOIN reviews r ON g.order_id = r.order_id
GROUP BY g.lateness
ORDER BY g.lateness;


-- Q4C: Share of all negative reviews (1-2 stars) caused by late orders
WITH delivered AS (
    SELECT order_id,
           CASE WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 'Late' ELSE 'On time' END AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT d.delivery_status,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all_reviews,
       ROUND(100 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)
                 / SUM(SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)) OVER (), 1)
             AS pct_of_negative_reviews
FROM delivered d
JOIN reviews r ON d.order_id = r.order_id
GROUP BY d.delivery_status;


-- FINDINGS (Business question 4)
-- 1. Yes: late delivery is strongly linked to bad reviews. Late orders average
--    2.27 stars vs 4.29 for on-time orders; 62.4% of late orders get a
--    1-2 star review vs 9.3% of on-time orders.
-- 2. Every extra day hurts: avg score falls from 4.29 (on time) to 3.29
--    (1-3 days late), 2.10 (4-7 days) and 1.70 (8+ days late, 79.2% negative).
-- 3. Late orders are only 6.7% of reviews but cause 32.4% of all negative
--    reviews: fixing late deliveries is the single biggest lever to improve
--    customer satisfaction.
-- Note: this shows a strong link (correlation); other factors such as product
-- quality can also affect reviews.