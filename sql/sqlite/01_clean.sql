-- =====================================================================
-- 01_clean.sql
-- Project : Do late deliveries lower customer review scores? (Olist)
-- Tool    : SQLite (run it in DB Browser for SQLite, "Execute SQL" tab)
--
-- Before running: import these 3 CSV files with
--   File > Import > Table from CSV file...  (tick "Column names in first line")
-- and KEEP the default table names:
--   olist_orders_dataset
--   olist_order_reviews_dataset
--   olist_customers_dataset
--
-- What this script does:
--   1. Keeps only orders that were actually delivered (with real dates)
--   2. Keeps ONE review per order (the latest one)
--   3. Joins orders + reviews + customers into one table
--   4. Adds easy columns: days_late, is_late, delivery_group, ...
--   5. Saves the result as a new table called delivery_reviews
-- =====================================================================


-- Start fresh: if we ran this script before, remove the old result table.
DROP TABLE IF EXISTS delivery_reviews;


CREATE TABLE delivery_reviews AS

-- ---------------------------------------------------------------------
-- STEP 1: delivered orders only
-- NULLIF(x, '') turns empty text into NULL, because DB Browser imports
-- missing dates as empty text instead of NULL.
-- ---------------------------------------------------------------------
WITH delivered_orders AS (
    SELECT
        order_id,
        customer_id,
        order_purchase_timestamp       AS purchase_date,
        order_delivered_customer_date  AS delivered_date,
        order_estimated_delivery_date  AS estimated_date
    FROM olist_orders_dataset
    WHERE order_status = 'delivered'
      AND NULLIF(order_delivered_customer_date, '') IS NOT NULL
      AND NULLIF(order_estimated_delivery_date, '') IS NOT NULL
),

-- ---------------------------------------------------------------------
-- STEP 2: one review per order
-- Some orders have more than one review. ROW_NUMBER() numbers the
-- reviews of each order from newest (1) to oldest, so we keep rn = 1.
-- ---------------------------------------------------------------------
ranked_reviews AS (
    SELECT
        order_id,
        CAST(review_score AS INTEGER) AS review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC, review_creation_date DESC
        ) AS rn
    FROM olist_order_reviews_dataset
),
one_review_per_order AS (
    SELECT order_id, review_score
    FROM ranked_reviews
    WHERE rn = 1
),

-- ---------------------------------------------------------------------
-- STEP 3: join the three tables together
-- INNER JOIN on reviews = we only keep orders that have a review.
-- LEFT JOIN on customers = keep the order even if the state is missing.
-- ---------------------------------------------------------------------
joined AS (
    SELECT
        o.order_id,
        c.customer_state,
        o.purchase_date,
        o.delivered_date,
        o.estimated_date,
        r.review_score,
        -- days_late: delivered day minus promised day.
        -- date() drops the time, julianday() turns a date into a number
        -- so we can subtract. Negative = early, 0 = on the day, 5 = 5 days late.
        CAST(julianday(date(o.delivered_date)) - julianday(date(o.estimated_date)) AS INTEGER) AS days_late,
        -- how many days the customer waited from purchase to delivery
        CAST(julianday(date(o.delivered_date)) - julianday(date(o.purchase_date)) AS INTEGER) AS delivery_days
    FROM delivered_orders AS o
    INNER JOIN one_review_per_order AS r ON r.order_id = o.order_id
    LEFT JOIN olist_customers_dataset AS c ON c.customer_id = o.customer_id
)

-- ---------------------------------------------------------------------
-- STEP 4: add the easy-to-read columns
-- The numbers in front of the group names (1., 2., ...) make Tableau
-- sort the groups in the right order automatically.
-- ---------------------------------------------------------------------
SELECT
    order_id,
    customer_state,
    purchase_date,
    delivered_date,
    estimated_date,
    strftime('%Y-%m', purchase_date) AS purchase_month,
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


-- ---------------------------------------------------------------------
-- STEP 5: quick check - how many rows did we keep? (expect about 96,000)
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS rows_in_clean_table FROM delivery_reviews;

-- Next: File > Export > Table(s) as CSV file... > pick delivery_reviews
-- and save it as files/data/clean/olist_delivery_reviews.csv
