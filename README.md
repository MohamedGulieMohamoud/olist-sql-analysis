# Olist E-commerce Analysis with SQL

Analysis of **99,441 real orders** from Olist, a Brazilian online marketplace, using **MySQL**. I designed the database, loaded and checked the data, and answered 6 business questions about sales, products, delivery, customer satisfaction, loyalty and payments.

![Every day late lowers the review score](images/reviews_vs_lateness.png)

## Key findings at a glance

| Question | Answer |
| --- | --- |
| How did sales grow? | Revenue grew fast through 2017, peaked on **Black Friday (Nov 2017, +52% vs October)**, then levelled off in 2018. |
| What sells? | **74 categories**, but the **top 10 bring 62.4%** of revenue. Health & beauty is #1. |
| Are deliveries on time? | Orders take **12.5 days** on average; **6.8% arrive late**. Northern states wait up to **3x longer** than São Paulo. |
| Does lateness hurt reviews? | Yes. Late orders average **2.27 stars vs 4.29**, and cause **32.4% of all bad reviews** while being only 6.7% of orders. |
| Do customers come back? | Only **3.1%** of customers ever ordered a second time. |
| How do customers pay? | **Credit card (73.9%)**, mostly in **installments**; cash bank slips (boleto) are 19.0%. |

## Business problem

Olist connects small sellers to large Brazilian marketplaces. As its data analyst, management asked me:

1. How did orders and revenue grow month by month?
2. Which product categories make the most money?
3. How often are deliveries late, and which states wait the longest?
4. Do late deliveries cause bad reviews?
5. How many customers come back to buy again?
6. How do customers pay?

## Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/olistbr/brazilian-ecommerce) on Kaggle (license: CC BY-NC-SA 4.0)
- **Period:** September 2016 to October 2018
- **Size:** 8 tables used, about 550,000 rows

| Table | Rows | What one row is |
| --- | --- | --- |
| orders | 99,441 | one order |
| customers | 99,441 | the customer of one order (`customer_unique_id` = the real person) |
| order_items | 112,650 | one item inside an order |
| products | 32,951 | one product |
| sellers | 3,095 | one seller |
| payments | 103,886 | one payment for an order |
| reviews | 99,224 | one customer review |
| category_translation | 71 | Portuguese category name to English |

The CSV files are not included in this repository (about 125 MB). Download them from Kaggle into a `data/` folder to run the project.

### Database design

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : "sold as"
    SELLERS ||--o{ ORDER_ITEMS : sells
    ORDERS ||--o{ PAYMENTS : "paid by"
    ORDERS ||--o{ REVIEWS : receives
    CATEGORY_TRANSLATION |o--o{ PRODUCTS : names
```

`order_items` is the junction table that links orders, products and sellers (many-to-many). Primary and foreign keys are defined in [`sql/01_create_tables.sql`](sql/01_create_tables.sql).

## Approach

| Step | File | What I did |
| --- | --- | --- |
| 1 | [`01_create_tables.sql`](sql/01_create_tables.sql) | Designed 8 tables with data types, primary keys (including composite keys) and foreign keys |
| 2 | [`02_load_data.sql`](sql/02_load_data.sql) | Loaded the CSVs with `LOAD DATA`, turning empty cells into `NULL` |
| 3 | [`03_data_quality.sql`](sql/03_data_quality.sql) | Checked row counts, date range, missing values and inconsistencies |
| 4 | [`04`](sql/04_sales_trends.sql) to [`09`](sql/09_payments.sql) | Answered the 6 business questions, one file each, with findings written at the end of each file |
| 5 | [`charts.py`](charts.py) | Ran 3 queries from Python and drew the charts with matplotlib |

## Findings

### 1. Sales trends ([`04_sales_trends.sql`](sql/04_sales_trends.sql))

![Monthly revenue](images/monthly_revenue.png)

- The busiest month was **November 2017 (7,544 orders)**. On **24 November 2017, Black Friday**, 1,176 orders were placed, the busiest day in the data.
- Revenue jumped **52.4%** from October to November 2017, then fell 26.5% in December.
- Revenue for January to August 2018 (7.22M BRL) was **2.4 times** the same period of 2017 (2.99M BRL).
- From March 2018, monthly revenue levelled off at about 840k to 980k BRL: growth slowed after the fast 2017 expansion.

### 2. Top product categories ([`05_top_categories.sql`](sql/05_top_categories.sql))

![Top 10 categories by revenue](images/top_categories.png)

- Sales are concentrated: the **top 10 of 74 categories bring 62.4%** of revenue, and the top 5 alone bring 39.8%.
- **Health & beauty** is #1 with 1.23M BRL (9.3% of revenue).
- **Volume vs value:** bed, bath & table has the most orders (9,272) but ranks #3 because its items are cheap (average 93 BRL). Watches & gifts ranks #2 with far fewer orders (5,495) because its items are expensive (average 199 BRL).

### 3. Delivery performance ([`06_delivery.sql`](sql/06_delivery.sql))

- Orders take **12.5 days** on average to arrive, and **6.8%** (6,534 of 96,470) arrive after the promised date.
- Location matters most: São Paulo (SP) customers wait **8.7 days**, while northern states wait about 3 times longer (RR 29.3, AP 27.2, AM 26.4 days).
- The worst at keeping promises are in the northeast: **AL 21.4%, MA 17.4% and SE 15.2%** of orders are late.
- **Rio de Janeiro (RJ)**, the 2nd-biggest market, has **12.1%** late orders, almost 3 times São Paulo's rate (4.5%).
- Late deliveries peaked after busy periods: March 2018 (19.0%), February 2018 (14.1%) and November 2017 (12.4%).

### 4. Reviews vs late delivery ([`07_reviews_vs_delivery.sql`](sql/07_reviews_vs_delivery.sql))

- Late orders average **2.27 stars**, compared with **4.29** for on-time orders. 62.4% of late orders get a 1 or 2 star review, compared with 9.3% of on-time orders.
- Every extra day hurts: the average score falls from 4.29 (on time) to 3.29 (1 to 3 days late), 2.10 (4 to 7 days) and 1.70 (8 or more days late).
- Late orders are only **6.7%** of reviews but cause **32.4% of all negative reviews**.
- This shows a strong link (correlation). Other factors, such as product quality, can also affect reviews.

### 5. Repeat customers ([`08_repeat_customers.sql`](sql/08_repeat_customers.sql))

- Only **3.1% of customers** (2,997 of 96,096) ever ordered a second time.
- Only 203 people ordered 3 times and 49 ordered 4 or more times.
- Repeat customers spend **260 BRL** on average, almost twice as much as one-time customers (138 BRL), but they bring only 5.5% of revenue.

### 6. Payments ([`09_payments.sql`](sql/09_payments.sql))

- **Credit card** is used for 73.9% of payments and 78.3% of the money paid. **Boleto**, a bank slip paid in cash, is second with 19.0%.
- Only **33.1%** of card payments are paid at once; the average is **3.5 installments**.
- Bigger purchases use more installments: payments with 7 or more installments average 334.51 BRL, compared with 95.87 BRL for paying at once.

## Recommendations

1. **Fix late deliveries first**, starting with Rio de Janeiro and the northeast. It is the biggest lever for customer satisfaction, because lateness drives a third of all bad reviews.
2. **Plan extra delivery capacity after peaks** such as Black Friday, when late deliveries rise.
3. **Invest in retention:** follow-up emails, discounts on a second order and loyalty points. Almost no customers come back today, and those who do spend twice as much.
4. **Promote high-value categories** such as watches & gifts, and keep installments and boleto available so customers without cards can still buy.

## Data quality notes

- 97% of orders were delivered (96,478); about 1,200 were canceled or unavailable.
- 8 orders are marked "delivered" but have no delivery date; they were excluded from delivery-time calculations.
- 610 products have no category, and 2 categories have no English translation. They are kept as "unknown" or in Portuguese.
- `customer_id` changes with every order, so real customers were counted with `customer_unique_id`.
- Revenue means the sum of item prices for **delivered** orders, without freight. Late means delivered after the estimated delivery date.

## SQL skills used

- Database design: data types, primary keys, composite keys, foreign keys
- Data loading with `LOAD DATA` and `NULLIF`
- `JOIN` and `LEFT JOIN` across up to 4 tables, avoiding double counting with `COUNT(DISTINCT)`
- Aggregation with `GROUP BY` and `HAVING`
- `CASE WHEN`, including conditional counting with `SUM(CASE ...)`
- Date functions: `DATE_FORMAT`, `DATEDIFF`, `YEAR`, `DATE`
- CTEs (`WITH ... AS`) to solve questions in steps
- Window functions: `RANK`, `LAG`, `SUM() OVER ()` for percentages

## How to run it

1. Install **MySQL 8** and **MySQL Workbench**.
2. Download the dataset from [Kaggle](https://www.kaggle.com/olistbr/brazilian-ecommerce) and unzip the CSV files into a `data/` folder.
3. Run [`sql/01_create_tables.sql`](sql/01_create_tables.sql) in Workbench.
4. Allow local file loading: run `SET GLOBAL local_infile = 1;`, and add `OPT_LOCAL_INFILE=1` to your Workbench connection (Database > Manage Connections > Advanced > Others). Then edit the file paths in [`sql/02_load_data.sql`](sql/02_load_data.sql) and run it.
5. Run the analysis files `03` to `09`.
6. Charts (optional): `pip install matplotlib mysqlclient`, set your password with `$env:MYSQL_PASSWORD="..."` (PowerShell), then run `python charts.py`.

## Project structure

```
olist-sql-analysis/
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_data_quality.sql
│   ├── 04_sales_trends.sql
│   ├── 05_top_categories.sql
│   ├── 06_delivery.sql
│   ├── 07_reviews_vs_delivery.sql
│   ├── 08_repeat_customers.sql
│   └── 09_payments.sql
├── images/          charts used in this README
├── charts.py        draws the charts from MySQL
└── README.md
```

## Author

**Mohamed Guliye Mohamud**, aspiring data analyst (SQL, Excel, Power BI, Python), Mogadishu, Somalia

- Portfolio: [mohamedguliemohamoud.github.io](https://mohamedguliemohamoud.github.io)
- GitHub: [MohamedGulieMohamoud](https://github.com/MohamedGulieMohamoud)
