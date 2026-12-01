USE olist;

-- Q5A: Share of customers who ordered 2 or more times
WITH orders_per_customer AS (
    SELECT c.customer_unique_id,
           COUNT(o.order_id) AS orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)
                 / COUNT(*), 1) AS repeat_pct
FROM orders_per_customer;

-- Q5B: Customers grouped by number of orders
WITH orders_per_customer AS (
    SELECT c.customer_unique_id,
           COUNT(o.order_id) AS orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN '1 order'
            WHEN orders = 2 THEN '2 orders'
            WHEN orders = 3 THEN '3 orders'
            ELSE '4+ orders' END AS order_group,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers
FROM orders_per_customer
GROUP BY order_group
ORDER BY order_group;


-- Q5C: Average spend of repeat vs one-time customers (delivered orders)
WITH spend AS (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS orders,
           SUM(i.price)               AS spent
    FROM customers c
    JOIN orders o      ON c.customer_id = o.customer_id
    JOIN order_items i ON o.order_id    = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT CASE WHEN orders >= 2 THEN 'Repeat' ELSE 'One-time' END AS customer_type,
       COUNT(*)              AS customers,
       ROUND(AVG(spent), 2)  AS avg_spent,
       ROUND(100 * SUM(spent) / SUM(SUM(spent)) OVER (), 1) AS pct_of_revenue
FROM spend
GROUP BY customer_type;


-- FINDINGS (Business question 5)
-- 1. Only 3.1% of customers (2,997 of 96,096) ever ordered a second time;
--    96.9% bought once and never came back.
-- 2. Very few loyal customers: 203 people ordered 3 times and only 49
--    ordered 4 or more times (the maximum was 17 orders).
-- 3. Repeat customers are valuable: they spend 260 on average, almost 2x a
--    one-time customer (138), but they bring only 5.5% of revenue today.
-- 4. Business idea: retention is Olist's biggest growth opportunity.
--    Follow-up emails, discounts on a second order and loyalty points could
--    turn more one-time buyers into repeat buyers. Fixing late deliveries
--    (Q4) would help too, since unhappy customers rarely return.