# Findings: Do late deliveries lower customer review scores?

Dataset: Olist Brazilian E-Commerce (Kaggle), orders from 2016 to 2018.
Analysed: **95,824 delivered orders that have a review** (one review per order).
"Late" = delivered after the date Olist promised the customer.

## Short answer
**Yes, clearly.** Late orders get an average of **2.27 stars**, against **4.29 stars** for orders that arrived on time. That's 2 stars lower.

## Key numbers
| Question | Result |
|---|---|
| Orders analysed (delivered, with a review) | 95,824 |
| Orders delivered late | 6,381 (6.7%) |
| Avg review score, on time | 4.29 |
| Avg review score, late | 2.27 |
| Bad reviews (1-2 stars), on time | 9.3% |
| Bad reviews (1-2 stars), late | 62.4% (about 6.7x more) |
| 5-star reviews, on time | 62.3% |
| 5-star reviews, late | 16.5% |
| 1-star reviews, late | 53.8% (more than half) |
| Avg score, 8-14 days late | 1.67 |
| Mann-Whitney U test, late vs on time (p-value) | p < 0.001 (statistically significant) |
| Spearman correlation, days late vs score (late orders only) | -0.40 (moderate: the later, the lower) |

## Score by delivery group
| Delivery group | Orders | Avg score | % bad reviews (1-2 stars) |
|---|---|---|---|
| 1. Early | 88,163 | 4.29 | 9.2% |
| 2. On the promised day | 1,280 | 4.03 | 12.4% |
| 3. 1-3 days late | 1,852 | 3.29 | 32.1% |
| 4. 4-7 days late | 1,748 | 2.10 | 67.7% |
| 5. 8-14 days late | 1,446 | 1.67 | 80.2% |
| 6. 15+ days late | 1,335 | 1.72 | 78.4% |

## States with the most late deliveries (at least 100 orders)
| State | Orders | % late | Avg score |
|---|---|---|---|
| AL (Alagoas) | 394 | 20.8% | 3.85 |
| MA (Maranhão) | 712 | 17.1% | 3.83 |
| SE (Sergipe) | 334 | 15.0% | 3.91 |
| PI (Piauí) | 471 | 13.8% | 3.99 |
| CE (Ceará) | 1,273 | 13.7% | 3.94 |
| ... | | | |
| SP (São Paulo) | 40,266 | 4.4% | 4.25 |
| PR (Paraná) | 4,900 | 4.0% | 4.24 |

States in the north-east are late 3 to 5 times more often than São Paulo, and their average scores are lower too.

## What it means
- Late delivery is one of the strongest drivers of bad reviews. More than half of late orders get 1 star.
- Even 1 to 3 days late costs about 1 star (4.29 to 3.29). After 4 days late, most reviews are bad.
- Score drops a little even when the order arrives exactly on the promised day (4.03), so arriving early matters.
- Only 6.7% of orders are late, but they produce a big share of the negative reviews.
- The gap isn't luck: the statistical test gives p < 0.001.

## Limits
- This shows a strong link, not proof that lateness *causes* every low score. Product quality, wrong items or seller issues also cause bad reviews.
- Only delivered orders with a review are included. Canceled and undelivered orders are left out.
- "Late" is measured against the promised date, not against total waiting time.

## Recommendation for the business
- Give more realistic (slightly longer) delivery estimates in the north-east states, where lateness is highest.
- Flag orders that are at risk of being late and message the customer early, ideally with a small voucher.
- Track "% late" as a key metric, because each late order is very likely to become a 1-star review.

## Portfolio summary (for LinkedIn / CV)
> Analysed 95,824 orders from the Olist Brazilian e-commerce dataset to test whether late deliveries lower customer ratings. Cleaned and joined 3 tables with SQL (MySQL: CTEs, joins, window functions, CASE WHEN), confirmed the result with a Mann-Whitney test in Python (p < 0.001), and built a Power BI dashboard. Late orders averaged 2.27 stars vs 4.29 for on-time orders, and got 6.7x more 1-2 star reviews.

