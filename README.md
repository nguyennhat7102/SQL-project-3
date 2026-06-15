# Walmart Sales Analysis - SQL Project

<p align="center">  
	<a href="https://www.walmart.com/">
        <img width="50%" src="https://i5.walmartimages.com/dfw/63fd9f59-b3e1/7a569e53-f29a-4c3d-bfaf-6f7a158bfadd/v1/walmartLogo.svg"> 
    </a>
</p>

---

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Dataset Description](#-dataset-description)
- [Project Structure](#-project-structure)
- [Database Schema](#️-database-schema)
- [Feature Engineering](#️-feature-engineering)
- [Analysis Framework](#-analysis-framework)
- [Key Findings](#-key-findings)
- [Advanced SQL Techniques Used](#-advanced-sql-techniques-used)


---

## 🎯 Project Overview

This SQL project provides a **comprehensive analysis framework** for Walmart retail sales data. It demonstrates:

- **Advanced SQL techniques**: Window functions, CTEs, complex aggregations, subqueries
- **Data-driven insights**: 22+ business questions answered with actual data
- **Business value delivery**: Actionable recommendations backed by analytics
- **Reusable framework**: Easily adaptable to similar retail datasets

**Primary Objectives:**
1. Analyze branch and product performance across multiple dimensions
2. Identify customer behavior patterns and preferences
3. Uncover sales trends and seasonal patterns
4. Generate actionable business recommendations

---

## 📊 Dataset Description

**Source:** Walmart retail transaction data (1,000 records)

**Time Period:** Multi-month period with transactions across 3 cities and 3 branches

**Data Dimensions:**
- **Geographic**: 3 cities, 3 branches (A, B, C)
- **Products**: 6 product categories (Fashion, Electronics, Health & Beauty, Food & Beverages, Sports, Home & Lifestyle)
- **Customers**: 2 types (Member, Normal) × 2 genders (Male, Female)
- **Transactions**: 1,000 records with detailed sales metrics
- **Time Coverage**: Multiple months with hourly timestamps

**Key Fields:**
```
- invoice_id: Unique transaction identifier
- branch, city: Location data
- customer_type, gender: Customer demographics
- product_line: Product category
- unit_price, quantity: Product details
- cogs, vat, total, gross_income: Financial metrics
- date, time: Temporal data
- payment_method: Transaction payment type
- rating: Customer satisfaction score
```

---

## 📁 Project Structure

```
SQL-3-Walmart-Sales/
├── README.md                              # This file
├── schema.sql                             # Database schema & feature engineering
├── SQL-3-solution.sql                     # SQL queries organized by category
├── WalmartSalesData.csv                   # Raw transaction data
├── financial-guide.md                     # Financial calculations reference
├── INSIGHTS_ANALYSIS_FRAMEWORK.md         # Complete analysis framework with results
└── queries_organized_by_business_questions.sql  # Alternative query organization
```

---

## 🗄️ Database Schema

**Database Name:** `walmartSales`

**Table Name:** `wm_sales_data` (enhanced with derived columns)

**Table Structure:**
| Column | Data Type | Purpose |
|--------|-----------|---------|
| invoice_id | VARCHAR(20) | Primary key - unique transaction ID |
| branch | VARCHAR(10) | Store branch (A, B, C) |
| city | VARCHAR(10) | City location (Yangon, Mandalay, Naypyitaw) |
| customer_type | VARCHAR(30) | Member or Normal |
| gender | VARCHAR(10) | Male or Female |
| product_line | VARCHAR(100) | Product category |
| unit_price | DECIMAL(10,2) | Price per unit |
| quantity | INT | Units purchased |
| vat | FLOAT | Tax amount (5% of COGS) |
| total | DECIMAL(12,4) | Total sale amount (COGS + VAT) |
| date | DATETIME | Transaction date and time |
| time | TIME | Transaction time |
| payment_method | VARCHAR(15) | Cash, Card, or Ewallet |
| cogs | DECIMAL(10,2) | Cost of goods sold |
| gross_margin_pct | FLOAT | Gross margin percentage |
| gross_income | DECIMAL(12,4) | Gross profit |
| rating | FLOAT | Customer satisfaction (1-10) |

**Derived Columns (Added via Feature Engineering):**
- `time_of_day`: Morning, Afternoon, Evening
- `day_name`: Mon, Tue, Wed, Thu, Fri
- `month_name`: Jan, Feb, Mar, etc.

---

## ⚙️ Feature Engineering

Three derived columns enhance analytical capability:

### 1. **time_of_day** - Sales Time Categorization
```sql
CASE 
  WHEN time BETWEEN '00:00:00' AND '12:00:00' THEN 'morning'
  WHEN time BETWEEN '12:01:00' AND '16:00:00' THEN 'afternoon'
  ELSE 'evening'
END AS time_of_day
```
**Use:** Identify peak shopping hours and customer behavior by time

### 2. **day_name** - Day of Week Extraction
```sql
DAYNAME(date) AS day_name
```
**Use:** Analyze weekly patterns, weekend vs. weekday behavior

### 3. **month_name** - Month Extraction
```sql
MONTHNAME(date) AS month_name
```
**Use:** Track seasonal patterns and monthly trends

---

## 📈 Analysis Framework

The complete analysis covers **6 business dimensions** with **22+ questions**:

### **I. Geographic & Infrastructure** (2 questions)
- City and branch distribution
- Transaction volume by location

### **II. Product Performance** (7 questions)
- Product category analysis
- Revenue by category
- Customer preferences by product
- Performance rankings

### **III. Customer Analysis** (7 questions)
- Customer type distribution
- Gender preferences and spending
- Payment method preferences
- Customer segmentation

### **IV. Time & Seasonality** (4 questions)
- Monthly revenue trends
- Peak sales periods
- Day-of-week patterns
- Time-of-day analysis

### **V. Branch Performance** (1 question)
- Branch satisfaction ratings
- Comparative analysis

### **VI. Revenue & Financial** (1 question)
- City revenue comparison
- Financial metrics

📄 **See detailed framework with data and insights:** [INSIGHTS_ANALYSIS_FRAMEWORK.md](INSIGHTS_ANALYSIS_FRAMEWORK.md)

---

## 💡 Key Findings

**Top-Level Insights:**

- **Product Performance:** Food & Beverages leads in revenue (56,144.84) with highest satisfaction (7.11 rating)
- **Customer Behavior:** Clear gender preferences by product (Women→Fashion, Men→Health & Beauty)
- **Temporal Patterns:** January shows highest revenue; weekends outperform weekdays
- **Branch Performance:** Branch C achieves best customer satisfaction (7.07 rating)
- **Geographic:** Even transaction distribution across 3 cities (Yangon, Mandalay, Naypyitaw)

📊 **Full results and detailed insights:** See [INSIGHTS_ANALYSIS_FRAMEWORK.md](INSIGHTS_ANALYSIS_FRAMEWORK.md)

---

## 🔧 Advanced SQL Techniques Used

### Window Functions
```sql
ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC)
RANK() OVER (PARTITION BY branch ORDER BY rating DESC)
AVG() OVER (PARTITION BY product_line)
```

### Common Table Expressions (CTEs)
```sql
WITH category_analysis AS (
    SELECT product_line, SUM(total) as category_revenue
    FROM wm_sales_data
    GROUP BY product_line
)
SELECT * FROM category_analysis WHERE category_revenue > 50000;
```

### Complex Aggregations
```sql
SELECT 
    product_line,
    COUNT(*) as transactions,
    AVG(rating) as avg_rating,
    SUM(total) as revenue
FROM wm_sales_data
GROUP BY product_line
ORDER BY revenue DESC;
```

### 🌟 Advanced: Composite Scoring with Min-Max Normalization

**Technique:** Multi-dimensional ranking using weighted criteria with normalization

**Business Purpose:** Rank products on weighted composite score (40% Revenue, 30% Profit, 30% Rating)

```sql
-- Composite Score Ranking: Normalize multiple metrics & apply weights
WITH metrics_table AS (
    SELECT
        product_line,
        SUM(total) AS total_revenue,
        SUM(gross_income) AS total_income,
        AVG(rating) AS avg_rating
    FROM walmart_details
    GROUP BY product_line
),
score_table AS (
    SELECT
        product_line,
        -- Min-Max Normalization: Scale to 0-100
        (total_revenue - MIN(total_revenue) OVER ()) * 100.0 /
        (MAX(total_revenue) OVER () - MIN(total_revenue) OVER ()) AS revenue_score,
        
        (total_income - MIN(total_income) OVER ()) * 100.0 /
        (MAX(total_income) OVER () - MIN(total_income) OVER ()) AS profit_score,
        
        (avg_rating - MIN(avg_rating) OVER ()) * 100.0 /
        (MAX(avg_rating) OVER () - MIN(avg_rating) OVER ()) AS rating_score
    FROM metrics_table
)
SELECT
    product_line,
    ROUND(
        revenue_score * 0.4 +
        profit_score * 0.3 +
        rating_score * 0.3,
        2
    ) AS final_score,
    RANK() OVER (ORDER BY 
        revenue_score * 0.4 +
        profit_score * 0.3 +
        rating_score * 0.3 DESC
    ) AS product_rank
FROM score_table;
```

**Advanced Concepts Demonstrated:**
- ✅ **Multiple CTEs** - Breaking complex logic into readable steps
- ✅ **Window Functions** - MIN/MAX for normalization, RANK for ranking
- ✅ **Min-Max Scaling** - Normalize different metrics to 0-100 scale
- ✅ **Weighted Aggregation** - Combine metrics with business priorities
- ✅ **Practical Analytics** - Real-world ranking and decision support

**Business Output Example:**
| Product Line           | Final Score | Rank |
| ---------------------- | ----------: | ---: |
| Food and beverages     |      100.00 |    1 |
| Fashion accessories    |       72.34 |    2 |
| Sports and travel      |       68.28 |    3 |
| Electronic accessories |       61.29 |    4 |
| Home and lifestyle     |       47.01 |    5 |
| Health and beauty      |       18.04 |    6 |

---



## 📚 Financial Metrics Reference

See [financial-guide.md](financial-guide.md) for detailed calculations of:
- **COGS:** Cost of Goods Sold = unit_price × quantity
- **VAT:** Value Added Tax = 5% × COGS
- **Total:** Gross Sales = VAT + COGS
- **Gross Income:** Gross Profit = total - COGS
- **Gross Margin %:** Profitability = gross_income / total

---

## 💼 Portfolio & Interview Use

**Showcase this project by:**

1. **Explain the Business:** Sales analysis across 3 Walmart branches in Myanmar
2. **Highlight Techniques:** Window functions, CTEs, aggregations, feature engineering
3. **Present Results:** Data-driven insights from 1,000 transaction records
4. **Demonstrate Impact:** Actionable recommendations backed by analysis
5. **Show Adaptability:** Explain how to apply framework to other datasets

**Interview talking points:**
- **Advanced Scoring:** Composite scoring with min-max normalization for multi-dimensional ranking
- **Window Functions:** Using ROW_NUMBER(), RANK(), MIN/MAX OVER for comparative analysis
- **CTEs:** Breaking complex queries into readable, maintainable steps
- **Data Normalization:** Business metrics scaled to comparable 0-100 scale using min-max formula
- **Weighted Analysis:** Combining multiple metrics with business-defined priorities (40/30/30 weights)
- **Real-World Application:** Product ranking based on revenue, profitability, and customer satisfaction
- How you extracted meaningful insights from raw data
- Business recommendations derived from analysis
- Potential for expansion to predictive analytics


---

## 🌐 Resources

- **INSIGHTS_ANALYSIS_FRAMEWORK.md** - Complete analysis framework with data and insights
- **financial-guide.md** - Detailed financial calculations and formulas
- **schema.sql** - Database structure and feature engineering documentation
- **SQL-3-solution.sql** - All queries organized by analysis category
- **WalmartSalesData.csv** - Source transaction data

---

## ⭐ If This Helped You

If this project inspired you, helped you learn SQL, or provided value for your portfolio, please give it a star! 🌟
