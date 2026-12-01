USE olist;

-- Q2A: Revenue by product category, ranked (delivered orders only)
WITH category_sales AS (
    SELECT COALESCE(t.product_category_name_english,
                    p.product_category_name, 'unknown') AS category,
           COUNT(DISTINCT o.order_id) AS orders,
           COUNT(*)                   AS items_sold,
           SUM(i.price)               AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    JOIN products p    ON i.product_id = p.product_id
    LEFT JOIN category_translation t
           ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
)
SELECT RANK() OVER (ORDER BY revenue DESC)          AS revenue_rank,
       category,
       orders,
       items_sold,
       ROUND(revenue, 2)                            AS revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 1) AS pct_of_revenue,
       ROUND(revenue / items_sold, 2)               AS avg_item_price
FROM category_sales
ORDER BY revenue_rank;




-- Q2B: What share of revenue comes from the top 5 and top 10 categories?
WITH category_sales AS (
    SELECT COALESCE(t.product_category_name_english,
                    p.product_category_name, 'unknown') AS category,
           SUM(i.price) AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    JOIN products p    ON i.product_id = p.product_id
    LEFT JOIN category_translation t
           ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
),
ranked AS (
    SELECT category, revenue,
           RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
    FROM category_sales
)
SELECT ROUND(SUM(revenue), 2) AS total_revenue,
       ROUND(100 * SUM(CASE WHEN revenue_rank <= 5  THEN revenue END) / SUM(revenue), 1) AS top5_pct,
       ROUND(100 * SUM(CASE WHEN revenue_rank <= 10 THEN revenue END) / SUM(revenue), 1) AS top10_pct
FROM ranked;



-- FINDINGS (Business question 2)
-- 1. 74 categories, but sales are concentrated: the top 10 bring 62.4% of
--    revenue, and the top 5 alone bring 39.8%.
-- 2. health_beauty is #1 (1.23M, 9.3% of revenue).
-- 3. Volume vs value: bed_bath_table has the MOST orders (9,272) but ranks #3,
--    because its items are cheap (avg 93). watches_gifts ranks #2 with far
--    fewer orders (5,495) because its items are expensive (avg 199).
-- 4. Business idea: promoting high-value categories (watches_gifts, cool_stuff)
--    raises revenue faster than chasing more orders in cheap categories.