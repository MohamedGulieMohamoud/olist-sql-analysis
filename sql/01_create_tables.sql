CREATE DATABASE IF NOT EXISTS olist;
USE olist;

CREATE TABLE customers (
    customer_id              CHAR(32)     PRIMARY KEY,
    customer_unique_id       CHAR(32)     NOT NULL,
    customer_zip_code_prefix VARCHAR(5),
    customer_city            VARCHAR(100),
    customer_state           CHAR(2)
);
CREATE TABLE IF NOT EXISTS sellers (
    seller_id              CHAR(32)     PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(5),
    seller_city            VARCHAR(100),
    seller_state           CHAR(2)
);

-- Portuguese category name -> English name (one-to-one)
CREATE TABLE IF NOT EXISTS category_translation (
    product_category_name         VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100) NOT NULL
);

-- No foreign key to category_translation: 2 categories in the
-- data have no translation, and 610 products have no category.
-- Column names fixed: the CSV spells "lenght".
CREATE TABLE IF NOT EXISTS products (
    product_id                 CHAR(32)     PRIMARY KEY,
    product_category_name      VARCHAR(100),
    product_name_length        INT,
    product_description_length INT,
    product_photos_qty         INT,
    product_weight_g           INT,
    product_length_cm          INT,
    product_height_cm          INT,
    product_width_cm           INT
);

CREATE TABLE IF NOT EXISTS orders (
    order_id                      CHAR(32)    PRIMARY KEY,
    customer_id                   CHAR(32)    NOT NULL,
    order_status                  VARCHAR(20) NOT NULL,
    order_purchase_timestamp      DATETIME    NOT NULL,
    order_approved_at             DATETIME,
    order_delivered_carrier_date  DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Junction table: connects orders, products and sellers.
-- Primary key = 2 columns together: (order, item number).
CREATE TABLE IF NOT EXISTS order_items (
    order_id            CHAR(32)      NOT NULL,
    order_item_id       INT           NOT NULL,
    product_id          CHAR(32)      NOT NULL,
    seller_id           CHAR(32)      NOT NULL,
    shipping_limit_date DATETIME,
    price               DECIMAL(10,2) NOT NULL,
    freight_value       DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id)  REFERENCES sellers(seller_id)
);

-- One order can be paid in several parts (card + voucher...)
CREATE TABLE IF NOT EXISTS payments (
    order_id             CHAR(32)      NOT NULL,
    payment_sequential   INT           NOT NULL,
    payment_type         VARCHAR(20)   NOT NULL,
    payment_installments INT,
    payment_value        DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- review_id alone is NOT unique in this data (some reviews cover
-- several orders), so the primary key uses both columns.
CREATE TABLE IF NOT EXISTS reviews (
    review_id               CHAR(32)    NOT NULL,
    order_id                CHAR(32)    NOT NULL,
    review_score            TINYINT     NOT NULL,
    review_comment_title    VARCHAR(50),
    review_comment_message  TEXT,
    review_creation_date    DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);


SHow Tables;

-- Not created: olist_geolocation_dataset.csv (1 million rows, no key,
-- many duplicates). Our 6 business questions don't need it.