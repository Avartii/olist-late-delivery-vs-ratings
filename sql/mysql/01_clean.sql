-- =====================================================================
-- 01_clean.sql  (MySQL 8 / MySQL Workbench version)
-- Run 00_load_data.sql first.
--
-- What this script does:
--   1. Keeps only orders that were actually delivered (with real dates)
--   2. Keeps ONE review per order (the latest one)
--   3. Joins orders + reviews + customers into one table
--   4. Adds easy columns: days_late, is_late, delivery_group, ...
--   5. Saves the result as a new table called delivery_reviews
-- =====================================================================
USE olist;

-- Start fresh: remove the old result table if we ran this before.
DROP TABLE IF EXISTS delivery_reviews;

CREATE TABLE delivery_reviews AS

-- STEP 1: delivered orders only (missing dates were stored as NULL)
WITH delivered_orders AS (
    SELECT
        order_id,
        customer_id,
        order_purchase_timestamp       AS purchase_date,
        order_delivered_customer_date  AS delivered_date,
        order_estimated_delivery_date  AS estimated_date
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
),

-- STEP 2: one review per order.
-- ROW_NUMBER() numbers each order's reviews from newest (1) to oldest.
ranked_reviews AS (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC, review_creation_date DESC
        ) AS rn
    FROM order_reviews
),
one_review_per_order AS (
    SELECT order_id, review_score
    FROM ranked_reviews
    WHERE rn = 1
),

-- STEP 3: join the tables.
-- DATEDIFF(a, b) = number of days from b to a (it ignores the time of day).
joined AS (
    SELECT
        o.order_id,
        c.customer_state,
        o.purchase_date,
        o.delivered_date,
        o.estimated_date,
        r.review_score,
        DATEDIFF(o.delivered_date, o.estimated_date) AS days_late,      -- negative = early
        DATEDIFF(o.delivered_date, o.purchase_date)  AS delivery_days   -- days the customer waited
    FROM delivered_orders AS o
    INNER JOIN one_review_per_order AS r ON r.order_id = o.order_id
    LEFT JOIN customers AS c ON c.customer_id = o.customer_id
)

-- STEP 4: add easy-to-read columns.
-- The numbers in the group names (1., 2., ...) make Tableau sort them correctly.
SELECT
    order_id,
    customer_state,
    purchase_date,
    delivered_date,
    estimated_date,
    DATE_FORMAT(purchase_date, '%Y-%m') AS purchase_month,
    delivery_days,
    days_late,
    CASE WHEN days_late > 0 THEN 'Late' ELSE 'On time' END AS is_late,
    CASE
        WHEN days_late < 0   THEN '1. Early'
        WHEN days_late = 0   THEN '2. On the promised day'
        WHEN days_late <= 3  THEN '3. 1-3 days late'
        WHEN days_late <= 7  THEN '4. 4-7 days late'
        WHEN days_late <= 14 THEN '5. 8-14 days late'
        ELSE                      '6. 15+ days late'
    END AS delivery_group,
    review_score,
    CASE WHEN review_score <= 2 THEN 1 ELSE 0 END AS is_bad_review,   -- 1 or 2 stars
    CASE WHEN review_score = 5 THEN 1 ELSE 0 END AS is_five_star
FROM joined;

-- STEP 5: check. You should see 95824.
SELECT COUNT(*) AS rows_in_clean_table FROM delivery_reviews;

-- To export for Tableau: run  SELECT * FROM delivery_reviews;
-- then click the "Export" button above the result grid and save as CSV.
-- (The ready-made file is already in files\data\clean\.)
