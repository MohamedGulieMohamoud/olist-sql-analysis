USE olist;

-- Q6A: Payment methods: share of payments and of money paid
SELECT payment_type,
       COUNT(*) AS payments,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                   AS pct_of_payments,
       ROUND(SUM(payment_value), 2)                                       AS total_value,
       ROUND(100 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 1) AS pct_of_value,
       ROUND(AVG(payment_value), 2)                                       AS avg_value
FROM payments
GROUP BY payment_type
ORDER BY payments DESC;


-- Q6B: How many installments do card customers choose, and how much do they spend?
SELECT CASE WHEN payment_installments <= 1 THEN '1. Paid at once'
            WHEN payment_installments <= 3 THEN '2. 2-3 installments'
            WHEN payment_installments <= 6 THEN '3. 4-6 installments'
            ELSE '4. 7+ installments' END AS installment_group,
       COUNT(*) AS payments,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_card_payments,
       ROUND(AVG(payment_value), 2) AS avg_value
FROM payments
WHERE payment_type = 'credit_card'
GROUP BY installment_group
ORDER BY installment_group;


-- Q6C: How many orders were paid in several parts or with several methods?
WITH per_order AS (
    SELECT order_id,
           COUNT(*)                     AS payment_parts,
           COUNT(DISTINCT payment_type) AS methods
    FROM payments
    GROUP BY order_id
)
SELECT COUNT(*) AS orders,
       SUM(CASE WHEN payment_parts > 1 THEN 1 ELSE 0 END) AS split_payment_orders,
       ROUND(100 * SUM(CASE WHEN payment_parts > 1 THEN 1 ELSE 0 END)
                 / COUNT(*), 1) AS split_pct,
       SUM(CASE WHEN methods > 1 THEN 1 ELSE 0 END) AS mixed_method_orders
FROM per_order;


-- FINDINGS (Business question 6)
-- 1. Credit card dominates: 73.9% of payments and 78.3% of all money paid.
--    Boleto (cash bank slip) is second with 19.0%: about 1 in 5 payments
--    comes from customers who may not have or want to use a card.
-- 2. Brazilians love paying in installments: only 33.1% of card payments are
--    paid at once; the average is 3.5 installments.
-- 3. Bigger purchases use more installments: 7+ installments average 334.51
--    vs 95.87 for paying at once. Installments help customers afford
--    expensive items.
-- 4. Vouchers are mostly small top-ups (avg 65.70), often combined with
--    another method: 2,246 orders mixed payment methods.
-- 5. Business idea: keep installments interest-free on expensive categories
--    (e.g. watches_gifts from Q2), and keep boleto, so customers without cards
--    can still buy.