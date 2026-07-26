-- ============================================================
-- PORTFOLIO PROJECT: 15 PIZZA SALES SQL SOLUTIONS
-- ============================================================
select * from pizza_sales;

-- 1. Total Revenue Generated
SELECT 
    ROUND(SUM(total_price), 2) AS total_revenue 
FROM pizza_sales;

-- 2. Average Order Value (AOV)
SELECT 
    ROUND(SUM(total_price) / COUNT(DISTINCT order_id), 2) AS avg_order_value 
FROM pizza_sales;

-- 3. Total Pizzas Sold & Total Orders Placed
SELECT 
    SUM(quantity) AS total_pizzas_sold,
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales;

-- 4. Average Number of Pizzas Per Order
SELECT 
    ROUND(SUM(quantity) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM pizza_sales;

-- 5. Percentage Contribution to Revenue by Pizza Category
SELECT 
    pizza_category,
    ROUND(SUM(total_price), 2) AS category_revenue,
    ROUND((SUM(total_price) * 100.0 / (SELECT SUM(total_price) FROM pizza_sales)), 2) AS pct_revenue_contribution
FROM pizza_sales
GROUP BY pizza_category
ORDER BY category_revenue DESC;

-- 6. Sales Distribution by Pizza Size (%)
SELECT 
    pizza_size,
    SUM(quantity) AS total_pizzas_sold,
    ROUND((SUM(quantity) * 100.0 / (SELECT SUM(quantity) FROM pizza_sales)), 2) AS pct_quantity_contribution
FROM pizza_sales
GROUP BY pizza_size
ORDER BY total_pizzas_sold DESC;

-- 7. Hourly Sales Trend (Peak Ordering Hours)
SELECT 
    HOUR(order_time) AS order_hour,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_pizzas_sold
FROM pizza_sales
GROUP BY HOUR(order_time)
ORDER BY total_orders DESC;

-- 8. Daily Sales Trend (Busiest Days of the Week)
SELECT 
    DAYNAME(order_date) AS day_of_week,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(total_price), 2) AS daily_revenue
FROM pizza_sales
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY total_orders DESC;

-- 9. Top 5 Best-Selling Pizzas by Revenue
SELECT 
    pizza_name,
    ROUND(SUM(total_price), 2) AS total_revenue
FROM pizza_sales
GROUP BY pizza_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 10. Bottom 5 Least-Selling Pizzas by Total Quantity Sold
SELECT 
    pizza_name,
    SUM(quantity) AS total_pizzas_sold
FROM pizza_sales
GROUP BY pizza_name
ORDER BY total_pizzas_sold ASC
LIMIT 5;

-- 11. Top 3 Pizzas in Each Category by Revenue (Using CTE & DENSE_RANK)
WITH RankedPizzas AS (
    SELECT 
        pizza_category,
        pizza_name,
        ROUND(SUM(total_price), 2) AS total_revenue,
        DENSE_RANK() OVER (PARTITION BY pizza_category ORDER BY SUM(total_price) DESC) AS category_rank
    FROM pizza_sales
    GROUP BY pizza_category, pizza_name
)
SELECT 
    pizza_category,
    pizza_name,
    total_revenue
FROM RankedPizzas
WHERE category_rank <= 3;

-- 12. Month-over-Month (MoM) Revenue Growth Rate (Using LAG Window Function)
WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        ROUND(SUM(total_price), 2) AS current_month_revenue
    FROM pizza_sales
    GROUP BY sales_month
)
SELECT 
    sales_month,
    current_month_revenue,
    LAG(current_month_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
    ROUND(
        ((current_month_revenue - LAG(current_month_revenue) OVER (ORDER BY sales_month)) 
        / LAG(current_month_revenue) OVER (ORDER BY sales_month)) * 100, 2
    ) AS mom_growth_pct
FROM MonthlySales;

-- 13. Cumulative Sales (Running Total Revenue) Over Time
SELECT 
    order_date,
    ROUND(SUM(total_price), 2) AS daily_revenue,
    ROUND(SUM(SUM(total_price)) OVER (ORDER BY order_date), 2) AS cumulative_revenue
FROM pizza_sales
GROUP BY order_date
ORDER BY order_date ASC;

-- 14. High-Value Orders (Top 10% Orders by Spend - NTILE Window Function)
WITH OrderTotals AS (
    SELECT 
        order_id,
        SUM(total_price) AS order_value,
        NTILE(10) OVER (ORDER BY SUM(total_price) DESC) AS spend_tile
    FROM pizza_sales
    GROUP BY order_id
)
SELECT 
    order_id, 
    ROUND(order_value, 2) AS order_value 
FROM OrderTotals 
WHERE spend_tile = 1;

-- 15. Category-wise Average Order Volume
SELECT 
    pizza_category,
    ROUND(SUM(quantity) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM pizza_sales
GROUP BY pizza_category
ORDER BY avg_pizzas_per_order DESC;