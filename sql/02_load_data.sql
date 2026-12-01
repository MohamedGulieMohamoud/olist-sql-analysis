-- =====================================================
-- Load the 8 Olist CSV files into the tables.
-- Run 01_create_tables.sql first.
-- Order matters: parent tables before child tables.
--
-- One-time setup (MySQL blocks loading local files by default):
--   1. Run:  SET GLOBAL local_infile = 1;
--   2. Workbench: Database > Manage Connections > your connection
--      > Advanced > in "Others" add:  OPT_LOCAL_INFILE=1
--      then close Workbench's connection tab and reconnect.
-- =====================================================
USE olist;

-- 1. customers
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 2. sellers
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 3. category_translation (this file uses Windows line endings: \r\n)
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- 4. products: empty cells become NULL
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @category, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET product_category_name      = NULLIF(@category, ''),
    product_name_length        = NULLIF(@name_len, ''),
    product_description_length = NULLIF(@desc_len, ''),
    product_photos_qty         = NULLIF(@photos, ''),
    product_weight_g           = NULLIF(@weight, ''),
    product_length_cm          = NULLIF(@length, ''),
    product_height_cm          = NULLIF(@height, ''),
    product_width_cm           = NULLIF(@width, '');

-- 5. orders: missing dates become NULL
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, @estimated)
SET order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, ''),
    order_estimated_delivery_date = NULLIF(@estimated, '');

-- 6. order_items
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 7. payments
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 8. reviews: Windows line endings, comments can contain line breaks
--    and backslashes, so backslash is NOT treated as a special character
LOAD DATA LOCAL INFILE 'C:/Users/Mohamed Gulie Mohamo/olist-sql-analysis/data/olist_order_reviews_dataset.csv'
INTO TABLE reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, @created, @answered)
SET review_comment_title    = NULLIF(@title, ''),
    review_comment_message  = NULLIF(@message, ''),
    review_creation_date    = NULLIF(@created, ''),
    review_answer_timestamp = NULLIF(@answered, '');

-- Check: row counts should be 99441, 3095, 71, 32951, 99441, 112650, 103886, 99224
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;
