USE superstore_db;

-- 1. Total Revenue, Orders & Average Order Value
SELECT 
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS avg_order_value
FROM superstore_sales;

-- 2. Category & Sub-Category Revenue Share %
SELECT 
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Sales) * 100.0 / (SELECT SUM(Sales) FROM superstore_sales), 2) AS revenue_share_pct
FROM superstore_sales
GROUP BY Category, `Sub-Category`
ORDER BY total_sales DESC;

-- 3. Year-over-Year (YoY) Sales Growth (Window Function)
WITH yearly_sales AS (
    SELECT 
        `Order Year` AS order_year,
        ROUND(SUM(Sales), 2) AS current_year_sales
    FROM superstore_sales
    GROUP BY `Order Year`
)
SELECT 
    order_year,
    current_year_sales,
    LAG(current_year_sales) OVER (ORDER BY order_year) AS prev_year_sales,
    ROUND((current_year_sales - LAG(current_year_sales) OVER (ORDER BY order_year)) * 100.0 / 
          LAG(current_year_sales) OVER (ORDER BY order_year), 2) AS yoy_growth_pct
FROM yearly_sales;

-- 4. Top 3 Products in Each Category
WITH product_ranks AS (
    SELECT 
        Category,
        `Product Name`,
        ROUND(SUM(Sales), 2) AS product_sales,
        DENSE_RANK() OVER (PARTITION BY Category ORDER BY SUM(Sales) DESC) AS rank_num
    FROM superstore_sales
    GROUP BY Category, `Product Name`
)
SELECT Category, `Product Name`, product_sales, rank_num
FROM product_ranks
WHERE rank_num <= 3;

-- 5. Shipping Mode Efficiency
SELECT 
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(AVG(`Delivery Days`), 1) AS avg_delivery_days,
    ROUND(SUM(Sales), 2) AS total_sales
FROM superstore_sales
GROUP BY `Ship Mode`
ORDER BY total_sales DESC;