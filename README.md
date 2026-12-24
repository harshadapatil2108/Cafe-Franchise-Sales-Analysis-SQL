
# Cafe Franchise Sales Analysis - SQL

## Project Overview
This project analyzes sales data of Ajey Cafe franchise using SQL to understand revenue performance across cities, best-selling items, and year-on-year growth.

The goal is to help the business identify top-performing locations and products to make better decisions.

## Dataset
- **Table:** cafe_orders
- **Columns:** order_id, cafe_name, city, item_name, quantity, price, total_amount, order_date, payment_method

## Tools Used
- MySQL
- MySQL Workbench

## Key Business Questions Answered

### 1. Which city generates the highest revenue?
Surat generated the highest revenue among all cities.

![City Wise Revenue](screenshots/1_city_wise_revenue.png)

### 2. What is the most selling item?
Identified the top-selling item based on total quantity sold.

![Top Selling Item](screenshots/2_top_selling_item.png)

### 3. Which cafe branch performs the best?
Compared total revenue and total orders for each cafe branch.

![Branch Performance](screenshots/3_branch_performance.png)

### 4. What is the monthly sales trend?
Analyzed month-wise revenue to find peak sales months.

![Monthly Trend](screenshots/4_monthly_trend.png)

### 5. What is the Year-on-Year (YoY) growth?
Ajey Cafe - Bengaluru showed the highest YoY growth of 2.53% in 2025.

![YoY Growth](screenshots/5_yoy_growth.png)

## Key Insights
- Surat is the highest revenue-generating city.
- Bengaluru branch showed the highest YoY growth in 2025.
- A few items contribute to maximum sales, so focus should be on their availability.
- Sales show a clear monthly pattern which can help in planning offers and inventory.

## SQL Concepts Used
- SELECT, WHERE, GROUP BY, ORDER BY
- Aggregate Functions: SUM(), COUNT(), AVG()
- Window Functions: LAG() OVER()
- CTEs (Common Table Expressions)
- Date Functions: YEAR(), MONTH()

## Conclusion
This analysis helps the cafe franchise understand where revenue is coming from, which products to promote, and which branches are growing fastest.
