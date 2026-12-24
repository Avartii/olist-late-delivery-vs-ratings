# Do late deliveries lower customer ratings?
### A beginner data analytics project on the Olist Brazilian E-Commerce dataset

**Tools:** SQL (MySQL / SQLite) · Python (pandas, SciPy) · Power BI

## The question
When an online order arrives **after the delivery date the shop promised**, do customers give it fewer stars?

## The answer: yes, clearly
| | On time | Late |
|---|---|---|
| Average review score (1-5) | **4.29** | **2.27** |
| Bad reviews (1-2 stars) | 9.3% | **62.4%** |
| 5-star reviews | 62.3% | 16.5% |

- Only **6.7%** of orders arrive late, but more than **half** of them get a 1-star review.
- Even **1-3 days late** costs about 1 star. After **a week late**, the average falls below 2 stars.
- The difference is statistically significant (Mann-Whitney U test, p < 0.001).

## Visuals

### Power BI dashboard
![Power BI dashboard](visuals/powerbi_dashboard.jpg)

### Late orders get about 2 stars less
![Average rating, on time vs late](visuals/1_on_time_vs_late.png)

### The later the delivery, the lower the rating
![Average rating by days late](visuals/2_score_by_delivery_group.png)

Full results, limits and business recommendations: [findings.md](findings.md)

## Data
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0), about 100k orders from 2016 to 2018.
Three tables were used: `orders`, `order_reviews`, `customers`.
The raw files are not in this repo. Download them from Kaggle.

**"Late"** = delivered after `order_estimated_delivery_date`, the date promised to the customer.

## How it was done
1. **Load** the 3 CSVs into MySQL ([sql/mysql/00_load_data.sql](sql/mysql/00_load_data.sql)).
2. **Clean and join** with SQL ([sql/mysql/01_clean.sql](sql/mysql/01_clean.sql)):
   - keep only delivered orders with real dates
   - keep one review per order (latest, using `ROW_NUMBER()`)
   - join orders, reviews and customers
   - add `days_late`, `is_late` and `delivery_group` with `DATEDIFF` and `CASE WHEN`
3. **Analyse** with SQL ([sql/mysql/02_analysis.sql](sql/mysql/02_analysis.sql)): % late, average score, bad-review share, score by delivery group, late rate by state.
4. **Test** that the gap is real, in Python ([notebook/03_optional_stats_test.ipynb](notebook/03_optional_stats_test.ipynb)).
5. **Visualise** in Power BI ([powerbi/](powerbi/)).

SQLite versions of the same scripts are in [sql/sqlite/](sql/sqlite/).

## Repository layout
```
sql/mysql/        load, clean and analysis scripts (MySQL 8)
sql/sqlite/       the same cleaning and analysis for SQLite
notebook/         Python statistical test
data/clean/       olist_delivery_reviews.csv, the cleaned table (95,824 rows)
powerbi/          Power BI dashboard: the .pbix file, plus the same report as a text-based project (.pbip)
visuals/          dashboard screenshot and charts used in this README
findings.md       full results and recommendations
```

## Open the Power BI dashboard
Download `powerbi/Olist Late Delivery Dashboard.pbix` and open it in Power BI Desktop. The data is already inside the file.

To refresh it from the CSV, go to **Transform data > Data source settings > Change Source**, pick `data/clean/olist_delivery_reviews.csv`, and click **Refresh**.

## Limits
- This shows a strong link, not proof that lateness causes every bad review. Product quality and seller issues matter too.
- Only delivered orders that have a review are included.

## Author
Avarti · [GitHub](https://github.com/Avartii)
