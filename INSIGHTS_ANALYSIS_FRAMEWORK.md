# Walmart Sales Data - Analysis Framework for Insights

---

## I. GEOGRAPHIC & INFRASTRUCTURE ANALYSIS

**Q1:** How many unique cities are there in the dataset?

```sql
SELECT city, count(branch) AS num_branch
FROM walmart_details
GROUP BY city;
```
| City      | Number of Transactions |
| --------- | ---------------------: |
| Yangon    |                    340 |
| Mandalay  |                    332 |
| Naypyitaw |                    328 |

Insight: Transaction volume is relatively balanced across the three cities, indicating an evenly distributed customer base.


---

**Q2:** In which city is each branch?

```sql
SELECT DISTINCT city, branch
FROM walmart_details;
```
| City      | Branch |
| --------- | ------ |
| Yangon    | A      |
| Mandalay  | B      |
| Naypyitaw | C      |

Insight: Each city is represented by a single branch, making branch-level performance directly comparable to city-level performance.

---

## II. PRODUCT PERFORMANCE ANALYSIS

**Q1:** What product categories are in the dataset?

```sql
SELECT DISTINCT product_line
FROM walmart_details;
```
| Product Line           |
| ---------------------- |
| Fashion accessories    |
| Electronic accessories |
| Health and beauty      |
| Food and beverages     |
| Sports and travel      |
| Home and lifestyle     |

Insight: The business operates across six major product categories, providing a diversified revenue portfolio.



---

**Q2:** What is the most selling product categories?

**Data to collect:**

```sql
SELECT product_line, count(*) AS num_transactions
FROM walmart_details
GROUP BY product_line
ORDER BY num_transactions DESC;
```
| Product Line           | Transactions |
| ---------------------- | -----------: |
| Fashion accessories    |          178 |
| Food and beverages     |          174 |
| Electronic accessories |          170 |
| Sports and travel      |          166 |
| Home and lifestyle     |          160 |
| Health and beauty      |          152 |

Insight: Fashion accessories generate the highest transaction volume, reflecting strong and consistent customer demand.




---

**Q3:** Which product line generates the highest revenue?
```sql
SELECT product_line, round(sum(total), 2) AS total_revenue
FROM walmart_details
GROUP BY product_line
ORDER BY total_revenue DESC;
```
| Product Line           |   Revenue |
| ---------------------- | --------: |
| Food and beverages     | 56,144.84 |
| Sports and travel      | 55,122.83 |
| Electronic accessories | 54,337.53 |
| Fashion accessories    | 54,305.90 |
| Home and lifestyle     | 53,861.91 |
| Health and beauty      | 49,193.74 |

Insight: Food and beverages contribute the highest revenue, making it the most valuable product category.

---

**Q4:** Classify each product line as "Good" or "Bad" based on sales performance

```sql
WITH total_product_line AS (
    SELECT product_line, ROUND(SUM(total), 2) AS total_sales
    FROM walmart_details
    GROUP BY product_line
)
SELECT product_line, total_sales,
    CASE
        WHEN total_sales >= AVG(total_sales) OVER ()
        THEN 'Good'
        ELSE 'Bad'
    END AS sales_performance
FROM total_product_line;
```
| Product Line           | Total Sales | Performance |
| ---------------------- | ----------: | ----------- |
| Food and beverages     |   56,144.84 | Good        |
| Sports and travel      |   55,122.83 | Good        |
| Electronic accessories |   54,337.53 | Good        |
| Fashion accessories    |   54,305.90 | Good        |
| Home and lifestyle     |   53,861.91 | Good        |
| Health and beauty      |   49,193.74 | Bad         |

Insight: Health and beauty is the only category performing below the overall average sales benchmark.

---

**Q5:** Which product line shows an anomaly between revenue and customer rating?

```sql
SELECT product_line, total_revenue, avg(total_revenue) OVER() AS avg_total_revenue,
    avg_rating, avg(avg_rating) OVER() AS all_avg_rating
FROM (
    SELECT product_line, round(sum(total)::NUMERIC, 2) AS total_revenue,
        round(avg(rating)::NUMERIC, 2) AS avg_rating
    FROM walmart_details
    GROUP BY product_line
    ORDER BY total_revenue DESC
);
```
| Product Line           |   Revenue | Avg Revenue | Rating | Avg Rating |
| ---------------------- | --------: | ----------: | -----: | ---------: |
| Food and beverages     | 56,144.84 |   53,827.79 |   7.11 |       6.97 |
| Sports and travel      | 55,122.83 |   53,827.79 |   6.92 |       6.97 |
| Electronic accessories | 54,337.53 |   53,827.79 |   6.92 |       6.97 |
| Fashion accessories    | 54,305.90 |   53,827.79 |   7.03 |       6.97 |
| Home and lifestyle     | 53,861.91 |   53,827.79 |   6.84 |       6.97 |
| Health and beauty      | 49,193.74 |   53,827.79 |   7.00 |       6.97 |

Insight: Health and beauty receives above-average customer ratings despite generating below-average revenue, suggesting untapped growth potential.

---

**Q6:** What is the average rating for each product line?
```sql
SELECT product_line, round(avg(rating::numeric), 2) AS avg_rating
FROM walmart_details
GROUP BY product_line;
```

| Product Line           | Avg Rating |
| ---------------------- | ---------: |
| Food and beverages     |       7.11 |
| Fashion accessories    |       7.03 |
| Health and beauty      |       7.00 |
| Electronic accessories |       6.92 |
| Sports and travel      |       6.92 |
| Home and lifestyle     |       6.84 |


Insight: Food and beverages lead both revenue and customer satisfaction, indicating strong product-market fit.

---

**Q7:** Create a composite score for product ranking (40% Revenue, 30% Profit, 30% Rating)

```sql
WITH metrics_table AS (
    SELECT product_line, SUM(total) AS total_revenue,
        SUM(gross_income) AS total_income, AVG(rating) AS avg_rating
    FROM walmart_details
    GROUP BY product_line
),
score_table AS (
    SELECT product_line,
        (total_revenue - MIN(total_revenue) OVER ()) * 100.0 /
        (MAX(total_revenue) OVER () - MIN(total_revenue) OVER ()) AS revenue_score,
        (total_income - MIN(total_income) OVER ()) * 100.0 /
        (MAX(total_income) OVER () - MIN(total_income) OVER ()) AS profit_score,
        (avg_rating - MIN(avg_rating) OVER ()) * 100.0 /
        (MAX(avg_rating) OVER () - MIN(avg_rating) OVER ()) AS rating_score
    FROM metrics_table
)
SELECT product_line,
    ROUND(revenue_score::numeric * 0.4 + profit_score::numeric * 0.3 +
        rating_score::numeric * 0.3, 2) AS final_score,
    RANK() OVER(ORDER BY revenue_score::numeric * 0.4 +
        profit_score::numeric * 0.3 + rating_score::numeric * 0.3 DESC) AS product_rank
FROM score_table;
```

| Product Line           | Final Score | Rank |
| ---------------------- | ----------: | ---: |
| Food and beverages     |      100.00 |    1 |
| Fashion accessories    |       72.34 |    2 |
| Sports and travel      |       68.28 |    3 |
| Electronic accessories |       61.29 |    4 |
| Home and lifestyle     |       47.01 |    5 |
| Health and beauty      |       18.04 |    6 |

Insight: Food and beverages significantly outperform all other categories when revenue, profitability, and customer satisfaction are evaluated together.

---

## III. CUSTOMER ANALYSIS

**Q1:** How many unique payment methods does the data have?

```sql
SELECT DISTINCT payment_method
FROM walmart_details;
```

| Payment Method |
| -------------- |
| Credit Card    |
| Ewallet        |
| Cash           |

Insight: Customers are offered multiple payment options, supporting both digital and traditional purchasing preferences.



---

**Q2:** What is the most common payment method?
```sql
SELECT payment_method, count(*) AS num_payment
FROM walmart_details
GROUP BY payment_method
ORDER BY num_payment DESC;
```


**Q3:** How many unique customer types does the data have?
```sql
SELECT DISTINCT customer_type
FROM walmart_details;
```
| Customer Type |
| ------------- |
| Normal        |
| Member        |

Insight: The business serves both loyalty program members and regular customers, enabling comparative customer behavior analysis.

---

**Q4:** Which is the gender of most of the customers?
```sql
SELECT gender, count(gender) AS num_customers
FROM walmart_details
GROUP BY gender;
```

| Gender | Total |
| ------ | -----------: |
| Female |          501 |
| Male   |          499 |

Insight: The customer base is almost perfectly balanced between male and female shoppers.

---

**Q5:** What is the most common customer type and which type spends more?
```sql
SELECT
	customer_type,
	count(*) AS num_transactions,
	sum(total) AS total_revenue
FROM
	walmart_details
GROUP BY
	customer_type;
```

| Customer Type | Transactions |    Revenue |
| ------------- | -----------: | ---------: |
| Member        |          501 | 164,223.44 |
| Normal        |          499 | 158,743.31 |


Insight: Members generate slightly higher revenue despite having a similar transaction volume to normal customers.

---

**Q6:** Which product line is most popular by gender? (Method 1: ROW_NUMBER)
```sql
SELECT
	gender, product_line, num_trans, RANK
FROM
	(
	SELECT
		gender,product_line,count(*) AS num_trans,
		ROW_NUMBER() OVER(PARTITION BY gender ORDER BY count(*) DESC) AS RANK
	FROM
		walmart_details
	GROUP BY
		gender,
		product_line
	ORDER BY
		gender
	)
WHERE
	RANK = 1;
```

| Gender | Product Line        | Transactions | Rank |
| ------ | ------------------- | -----------: | ---: |
| Female | Fashion accessories |           96 |    1 |
| Male   | Health and beauty   |           88 |    1 |

Insight: Product demand varies across customer segments, highlighting the importance of personalized promotions.

---

**Q6:** Which product line is most popular by gender? (Method 2: DISTINCT ON)
```sql
SELECT
	DISTINCT ON (gender)
    gender,
	product_line,
	COUNT(*) AS num_trans
FROM
	walmart_details
GROUP BY
	gender,
	product_line
ORDER BY
	gender,
	COUNT(*) DESC;
```
| Gender | Product Line        | Transactions | Rank |
| ------ | ------------------- | -----------: | ---: |
| Female | Fashion accessories |           96 |    1 |
| Male   | Health and beauty   |           88 |    1 |


---

**Q6:** Which product line is most popular by gender? (Method 3: Correlated Subquery)
```sql
WITH product_counts AS (
SELECT
	gender,
	product_line,
	COUNT(*) AS num_trans
FROM
	walmart_details
GROUP BY
	gender,
	product_line
)	
SELECT
	*
FROM
	product_counts pc
WHERE
	num_trans = (
	SELECT
		MAX(num_trans)
	FROM
		product_counts pc2
	WHERE
		pc2.gender = pc.gender
);
```
| Gender | Product Line        | Transactions | Rank |
| ------ | ------------------- | -----------: | ---: |
| Female | Fashion accessories |           96 |    1 |
| Male   | Health and beauty   |           88 |    1 |


---

**Q7:** What is the gender distribution in each branch?

```sql
SELECT
	branch,
	gender,
	count(gender) AS num_transactions
FROM
	walmart_details
GROUP BY
	branch,
	gender
ORDER BY branch, num_transactions DESC;
```
| Branch | Gender | Transactions |
| ------ | ------ | -----------: |
| A      | Male   |          179 |
| A      | Female |          161 |
| B      | Male   |          170 |
| B      | Female |          162 |
| C      | Female |          178 |
| C      | Male   |          150 |

Insight: Branch C attracts a noticeably higher proportion of female customers compared to the other branches.

---
## IV. TIME & SEASONALITY ANALYSIS

**1:** What is the total revenue by month?
```sql 
SELECT
	month_name,
	round(sum(total), 2) AS total_month
FROM
	walmart_details
GROUP BY
	month_name
ORDER BY
	total_month DESC;
```
| Month    |    Revenue |
| -------- | ---------: |
| January  | 116,291.87 |
| March    | 109,455.51 |
| February |  97,219.37 |

Insight: January delivered the strongest sales performance, indicating higher post-holiday consumer spending.

---
**2:** Which month had the highest cost of goods sold?
```sql
SELECT
	month_name,
	round(sum(cogs), 2) AS total_cogs_month
FROM
	walmart_details
GROUP BY
	month_name
ORDER BY
	total_cogs_month DESC;
```
| Month    |       COGS |
| -------- | ---------: |
| January  | 110,754.16 |
| March    | 104,243.34 |
| February |  92,589.88 |

Insight: COGS follows the same pattern as revenue, suggesting stable product margins across months.

---
**3:** Which day of the week has the best total revenue per branch?
```sql
WITH revenue_by_day AS (
    SELECT
        branch,
        day_name,
        SUM(total) AS revenue
    FROM walmart_details
    GROUP BY
        branch,
        day_name
)
SELECT
    branch,
    day_name,
    revenue,
    RANK() OVER(
        PARTITION BY branch
        ORDER BY revenue DESC
    ) AS revenue_rank
FROM revenue_by_day;
```

| Branch | Best Day |   Revenue |
| ------ | -------- | --------: |
| A      | Sunday   | 17,006.82 |
| B      | Saturday | 21,284.42 |
| C      | Saturday | 18,070.97 |

Insight: Weekend days consistently generate the highest revenue across all branches.

---

**4:** What is the busiest session (peak hour) on February 14th per branch?
```sql
SELECT
	'2019-02-14' AS date,
	time_of_day,
	branch,
	total_revenue
FROM
	(
	SELECT
		time_of_day,
		branch,
		sum(total) AS total_revenue,
		ROW_NUMBER() OVER(PARTITION BY branch ORDER BY sum(total) DESC) AS ranking
	FROM
		walmart_details
	WHERE
		date = '2019-02-14'
	GROUP BY
		time_of_day,
		branch
	)
WHERE
	ranking = 1;
```

| Date       | Time of Day | Branch | Revenue |
| ---------- | ----------- | ------ | ------: |
| 2019-02-14 | Evening     | A      |  836.30 |
| 2019-02-14 | Morning     | B      |  441.59 |
| 2019-02-14 | Morning     | C      |  290.43 |


Insight: Customer traffic patterns on Valentine's Day vary significantly across branches, suggesting different local shopping behaviors.

---
## V. BRANCH/STORE PERFORMANCE ANALYSIS 

**1:** What is the average rating for each branch?
```sql
SELECT
	branch,
	avg(rating) AS avg_rating
FROM
	walmart_details
GROUP BY
	branch
ORDER BY avg_rating DESC;
```
| Branch | Avg Rating |
| ------ | ---------: |
| C      |       7.07 |
| A      |       7.03 |
| B      |       6.82 |


Insight: Branch C achieves the highest customer satisfaction, while Branch B presents the greatest opportunity for service improvement.

---

## VI. REVENUE & FINANCIAL ANALYSIS 

**1:** Which city generates the highest revenue?
```sql
SELECT
	city,
	round(sum(total), 2) AS total_revenue
FROM
	walmart_details
GROUP BY
	city
ORDER BY
	total_revenue DESC;
```

| City      |    Revenue |
| --------- | ---------: |
| Naypyitaw | 110,568.71 |
| Yangon    | 106,200.37 |
| Mandalay  | 106,197.67 |

Insight: Revenue is evenly distributed across cities, although Naypyitaw slightly outperforms the others in overall sales contribution.

---



## Summary

### Key Findings
1. Food and beverages dominates across all metrics (revenue, rating, composite score), confirming strong product-market fit
2. Gender-driven preferences detected: females favor fashion (96 trans), males prefer health & beauty (88 trans)
3. Weekend sales significantly outperform weekdays; January generates highest revenue (116,291.87)
4. Geographic distribution balanced, but customer satisfaction varies by branch (C: 7.07 vs B: 6.82)

### Critical Issues
1. Health and beauty underperforms revenue (49,193.74) despite above-average ratings—supply/marketing gap
2. Branch B service quality lags competitors; requires immediate attention

### Top Opportunities
1. Unlock Health & beauty growth potential through targeted marketing and pricing strategy
2. Implement gender-specific promotions: Fashion for females, Health & beauty for males
3. Optimize weekend staffing to capitalize on peak traffic patterns
4. Benchmark Branch C practices to improve Branch B performance

### Recommended Actions
1. Investigate Health & beauty underperformance and develop turnaround plan
2. Conduct Branch B service audit and implement improvement program
3. Expand weekend operations and tailor inventory by branch
4. Launch gender-targeted campaigns aligned with category preferences

---



