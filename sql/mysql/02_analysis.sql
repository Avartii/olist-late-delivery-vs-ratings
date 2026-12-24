-- =====================================================================
-- 02_analysis.sql  (MySQL 8 / MySQL Workbench version)
-- Answers: Do late deliveries lower customer review scores?
-- Run 01_clean.sql first. Then run each query ONE AT A TIME:
-- click inside the query and press Ctrl+Enter (runs only that query).
-- Copy each result into files/findings.md.
-- =====================================================================
USE olist;


-- Q1. How many orders were late?
SELECT
    COUNT(*)                                                  AS total_orders,
    SUM(CASE WHEN is_late = 'Late' THEN 1 ELSE 0 END)         AS late_orders,
    ROUND(100.0 * SUM(CASE WHEN is_late = 'Late' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late
FROM delivery_reviews;


-- Q2. THE MAIN ANSWER: average review score, on time vs late
SELECT
    is_late,
    COUNT(*)                     AS orders,
    ROUND(AVG(review_score), 2)  AS avg_review_score
FROM delivery_reviews
GROUP BY is_late;


-- Q3. Share of bad (1-2 star) and 5-star reviews, on time vs late
SELECT
    is_late,
    ROUND(100.0 * AVG(is_bad_review), 1) AS pct_bad_reviews_1_2_stars,
    ROUND(100.0 * AVG(is_five_star), 1)  AS pct_five_star
FROM delivery_reviews
GROUP BY is_late;


-- Q4. Does it get worse the later the order is?
SELECT
    delivery_group,
    COUNT(*)                              AS orders,
    ROUND(AVG(review_score), 2)           AS avg_review_score,
    ROUND(100.0 * AVG(is_bad_review), 1)  AS pct_bad_reviews
FROM delivery_reviews
GROUP BY delivery_group
ORDER BY delivery_group;


-- Q5. Full star mix (how many 1,2,3,4,5 star reviews) for on time vs late
SELECT
    is_late,
    review_score,
    COUNT(*) AS reviews,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY is_late), 1) AS pct_of_group
FROM delivery_reviews
GROUP BY is_late, review_score
ORDER BY is_late, review_score;


-- Q6 (bonus). Which states have the most late deliveries?
SELECT
    customer_state,
    COUNT(*)                                                          AS orders,
    ROUND(100.0 * SUM(CASE WHEN is_late = 'Late' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late,
    ROUND(AVG(review_score), 2)                                       AS avg_review_score
FROM delivery_reviews
GROUP BY customer_state
HAVING COUNT(*) >= 100          -- skip states with very few orders
ORDER BY pct_late DESC;
