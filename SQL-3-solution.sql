-- I. GEOGRAPHIC & INFRASTRUCTURE ANALYSIS

-- 1: How many unique cities are there in the dataset?
SELECT
	city,
	count(branch) AS num_branch
FROM
	walmart_details
GROUP BY
	city;

	
-- 2: In which city is each branch?
SELECT
	DISTINCT city,
	branch
FROM
	walmart_details;


-- II. PRODUCT PERFORMANCE ANALYSIS

-- 1: What product categories are in the dataset?
SELECT
	DISTINCT product_line
FROM
	walmart_details;

-- 2: What is the most selling product categories?
SELECT
	product_line,
	count(*) AS num_transactions
FROM
	walmart_details
GROUP BY
	product_line
ORDER BY
	num_transactions DESC;

-- 3: Which product line generates the highest revenue?
SELECT
	product_line,
	round(sum(total), 2) AS total_revenue
FROM
	walmart_details
GROUP BY
	product_line
ORDER BY
	total_revenue DESC;

-- 4: Classify each product line as "Good" or "Bad" based on sales performance
WITH total_product_line AS (
    SELECT
        product_line,
        ROUND(SUM(total), 2) AS total_sales
    FROM walmart_details
    GROUP BY product_line
)
SELECT
    product_line,
    total_sales,
    CASE
        WHEN total_sales >= AVG(total_sales) OVER ()
        THEN 'Good'
        ELSE 'Bad'
    END AS sales_performance
FROM total_product_line;

-- 5: Which product line shows an anomaly between revenue and customer rating?
SELECT
	product_line,
	total_revenue,
	avg(total_revenue) OVER() AS avg_total_revenue,
	avg_rating,
	avg(avg_rating) OVER() AS all_avg_rating
FROM
	(
	SELECT
		product_line,
		round(sum(total)::NUMERIC, 2) AS total_revenue,
		round(avg(rating)::NUMERIC, 2) AS avg_rating
	FROM
		walmart_details
	GROUP BY
		product_line
	ORDER BY
		total_revenue DESC
);

-- 6: What is the average rating for each product line?
SELECT
	product_line,
	round(avg(rating:: numeric), 2) AS avg_rating
FROM
	walmart_details
GROUP BY
	product_line;

-- 7: Create a composite score for product ranking (40% Revenue, 30% Profit, 30% Rating)
WITH metrics_table AS (
SELECT
	product_line,
	SUM(total) AS total_revenue,
	SUM(gross_income) AS total_income,
	AVG(rating) AS avg_rating
FROM
	walmart_details
GROUP BY
	product_line
),
score_table AS (
SELECT
	product_line,
	(
            total_revenue - MIN(total_revenue) OVER ()
        ) * 100.0 /
        (
            MAX(total_revenue) OVER ()
            - MIN(total_revenue) OVER ()
        ) AS revenue_score,
	(
            total_income - MIN(total_income) OVER ()
        ) * 100.0 /
        (
            MAX(total_income) OVER ()
            - MIN(total_income) OVER ()
        ) AS profit_score,
	(
            avg_rating - MIN(avg_rating) OVER ()
        ) * 100.0 /
        (
            MAX(avg_rating) OVER ()
            - MIN(avg_rating) OVER ()
        ) AS rating_score
FROM
	metrics_table
)
SELECT
	product_line,
	ROUND(
        revenue_score::numeric * 0.4 +
        profit_score::numeric * 0.3 +
        rating_score::numeric * 0.3
    , 2) AS final_score,
	RANK() OVER(
        ORDER BY
        revenue_score::numeric * 0.4 +
        profit_score::numeric * 0.3 +
        rating_score::numeric * 0.3 DESC
    ) AS product_rank
FROM
	score_table;


-- III. CUSTOMER ANALYSIS

-- 1: How many unique payment methods does the data have?
SELECT
	DISTINCT payment_method
FROM
	walmart_details;

-- 2: What is the most common payment method?
SELECT
	payment_method,
	count(*) AS num_payment
FROM
	walmart_details
GROUP BY
	payment_method
ORDER BY
	num_payment DESC;

-- 3: How many unique customer types does the data have?
SELECT
	DISTINCT customer_type
FROM
	walmart_details;

-- 4: Which is the gender of most of the customers?
SELECT
	gender,
	count(gender) AS num_customers
FROM
	walmart_details
GROUP BY
	gender;

-- 5: What is the most common customer type and which type spends more?
SELECT
	customer_type,
	count(*) AS num_transactions,
	sum(total) AS total_revenue
FROM
	walmart_details
GROUP BY
	customer_type;

-- 6: Which product line is most popular by gender? (Method 1: ROW_NUMBER)
SELECT
	gender,
	product_line,
	num_trans,
	RANK
FROM
	(
	SELECT
		gender,
		product_line,
		count(*) AS num_trans,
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

-- 6: Which product line is most popular by gender? (Method 2: DISTINCT ON)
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

-- 6: Which product line is most popular by gender? (Method 3: Correlated Subquery)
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

-- 7: What is the gender distribution in each branch?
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


-- IV. TIME & SEASONALITY ANALYSIS

-- 1: What is the total revenue by month?
SELECT
	month_name,
	round(sum(total), 2) AS total_month
FROM
	walmart_details
GROUP BY
	month_name
ORDER BY
	total_month DESC;

-- 2: Which month had the highest cost of goods sold?
SELECT
	month_name,
	round(sum(cogs), 2) AS total_cogs_month
FROM
	walmart_details
GROUP BY
	month_name
ORDER BY
	total_cogs_month DESC;

-- 3: Which day of the week has the best total revenue per branch?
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

-- 4: What is the busiest session (peak hour) on February 14th per branch?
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


-- V. BRANCH/STORE PERFORMANCE ANALYSIS

-- 1: What is the average rating for each branch?
SELECT
	branch,
	avg(rating) AS avg_rating
FROM
	walmart_details
GROUP BY
	branch
ORDER BY avg_rating DESC;


-- VI. REVENUE & FINANCIAL ANALYSIS

-- 1: Which city generates the highest revenue?
SELECT
	city,
	round(sum(total), 2) AS total_revenue
FROM
	walmart_details
GROUP BY
	city
ORDER BY
	total_revenue DESC;
