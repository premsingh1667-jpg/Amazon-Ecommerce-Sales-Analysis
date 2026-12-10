CREATE TABLE amazon_sales (
    Order_ID VARCHAR(30) PRIMARY KEY,
    Date DATE,
    Customer_ID VARCHAR(30),
    Product_Category VARCHAR(50),
    Product_Name VARCHAR(100),
    Quantity INT,
    Unit_Price_INR NUMERIC(12,2),
    Total_Sales_INR NUMERIC(14,2),
    Payment_Method VARCHAR(50),
    Delivery_Status VARCHAR(30),
    Review_Rating INT,
    Review_Text TEXT,
    State VARCHAR(50),
    Country VARCHAR(50)
);

SELECT COUNT(*)
FROM amazon_sales;

SELECT *
FROM amazon_sales
LIMIT 10;


-- Total Orders
SELECT COUNT(*) AS total_orders
FROM amazon_sales;
--Total Revenue
SELECT
    SUM(total_sales_inr) AS total_revenue
FROM amazon_sales;
--Total Unique Customers
SELECT
    COUNT(DISTINCT customer_id) AS total_customers
FROM amazon_sales;
--Total Quantity Sold
SELECT
    SUM(quantity) AS total_quantity_sold
FROM amazon_sales;
--Average Customer Ratin
SELECT
    ROUND(AVG(review_rating), 2) AS average_rating
FROM amazon_sales;
--Category-wise Revenue Analysis
SELECT
    product_category,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue
FROM amazon_sales
GROUP BY product_category
ORDER BY total_revenue DESC;
-- Top 10 Products
SELECT
    product_name,
    SUM(quantity) AS total_quantity_sold
FROM amazon_sales
GROUP BY product_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

--Category-wise Total Orders
SELECT
    product_category,
    COUNT(*) AS total_orders
FROM amazon_sales
GROUP BY product_category
ORDER BY total_orders DESC;

--Category-wise Revenue
SELECT
    product_category,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue
FROM amazon_sales
GROUP BY product_category
ORDER BY total_revenue DESC;

--HAVING – High Revenue Categories
SELECT
    product_category,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue
FROM amazon_sales
GROUP BY product_category
HAVING SUM(total_sales_inr) > 220000000
ORDER BY total_revenue DESC;

--Delivery Status Analysis
SELECT
    delivery_status,
    COUNT(*) AS total_orders
FROM amazon_sales
GROUP BY delivery_status
ORDER BY total_orders DESC;

--Payment Method Analysis
SELECT
    payment_method,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue
FROM amazon_sales
GROUP BY payment_method
ORDER BY total_revenue DESC;

--Customers ki separate table 

CREATE TABLE customers AS
SELECT DISTINCT
    customer_id,
    country,
    state
FROM amazon_sales;

--Customers table check 
SELECT *
FROM customers
LIMIT 10;

--INNER JOIN
SELECT
    a.order_id,
    a.customer_id,
    c.state,
    a.product_name,
    a.total_sales_inr
FROM amazon_sales a
INNER JOIN customers c
ON a.customer_id = c.customer_id
LIMIT 10;

--Customer-wise Revenue
SELECT
    c.customer_id,
    c.state,
    SUM(a.total_sales_inr) AS total_revenue
FROM customers c
INNER JOIN amazon_sales a
ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.state
ORDER BY total_revenue DESC
LIMIT 10;

-- customer_id same ko remove and customer-wise revenue
SELECT
    customer_id,
    SUM(total_sales_inr) AS total_revenue
FROM amazon_sales
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 10;

--LEFT JOIN
SELECT
    a.order_id,
    a.customer_id,
    c.state,
    a.product_name,
    a.total_sales_inr
FROM amazon_sales a
LEFT JOIN customers c
ON a.customer_id = c.customer_id
LIMIT 10;
--duplicate check
SELECT
    customer_id,
    COUNT(*) AS total_records
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC
LIMIT 10;

--Left join
SELECT
    a.order_id,
    a.customer_id,
    a.state,
    a.product_name,
    a.total_sales_inr
FROM amazon_sales a
LEFT JOIN customers c
ON a.customer_id = c.customer_id
AND a.state = c.state
AND a.country = c.country
LIMIT 10;

--RIGHT JOIN
-- RIGHT JOIN

SELECT
    a.order_id,
    a.customer_id,
    c.state,
    a.product_name,
    a.total_sales_inr
FROM amazon_sales a
RIGHT JOIN customers c
ON a.customer_id = c.customer_id
AND a.state = c.state
AND a.country = c.country
LIMIT 10;

--FULL OUTER JOIN


SELECT
    a.order_id,
    a.customer_id,
    a.product_name,
    c.state,
    a.total_sales_inr
FROM amazon_sales a
FULL OUTER JOIN customers c
ON a.customer_id = c.customer_id
AND a.state = c.state
AND a.country = c.country
LIMIT 20
;

--SQL Subqueries
--Average from more than sales order
SELECT
    order_id,
    product_name,
    total_sales_inr
FROM amazon_sales
WHERE total_sales_inr > (
    SELECT AVG(total_sales_inr)
    FROM amazon_sales
)
ORDER BY total_sales_inr DESC
LIMIT 10;

--Average from more revenue wcategories
SELECT
    product_category,
    SUM(total_sales_inr) AS total_revenue
FROM amazon_sales
GROUP BY product_category
HAVING SUM(total_sales_inr) > (
    SELECT AVG(category_revenue)
    FROM (
        SELECT
            SUM(total_sales_inr) AS category_revenue
        FROM amazon_sales
        GROUP BY product_category
    ) AS category_data
)
ORDER BY total_revenue DESC;

-- Top 10 Customers by Revenue

SELECT
    customer_id,
    total_revenue
FROM (
    SELECT
        customer_id,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY customer_id
) AS customer_data
ORDER BY total_revenue DESC
LIMIT 10;

-- Customer Revenue using CTE

WITH customer_revenue AS (
    SELECT
        customer_id,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY customer_id
)

SELECT *
FROM customer_revenue
ORDER BY total_revenue DESC
LIMIT 10;

--Category-wise Revenue using CTE

WITH category_revenue AS (
    SELECT
        product_category,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY product_category
)

SELECT *
FROM category_revenue
ORDER BY total_revenue DESC;

--Multiple CTE
WITH category_revenue AS (
    SELECT
        product_category,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY product_category
),

average_revenue AS (
    SELECT AVG(total_revenue) AS avg_revenue
    FROM category_revenue
)

SELECT
    c.product_category,
    ROUND(c.total_revenue, 2) AS total_revenue,
    ROUND(a.avg_revenue, 2) AS average_revenue
FROM category_revenue c
CROSS JOIN average_revenue a
WHERE c.total_revenue > a.avg_revenue
ORDER BY c.total_revenue DESC;

--SQL Window Functions

--ROW_NUMBER()
SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr,

    ROW_NUMBER() OVER (
        PARTITION BY product_category
        ORDER BY total_sales_inr DESC
    ) AS row_num

FROM amazon_sales;

--business query top 3 product in each category
WITH ranked_products AS (
    SELECT
        order_id,
        product_category,
        product_name,
        total_sales_inr,

        ROW_NUMBER() OVER (
            PARTITION BY product_category
            ORDER BY total_sales_inr DESC
        ) AS row_num

    FROM amazon_sales
)


-- RANK() Window Function

SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr,

    RANK() OVER (
        PARTITION BY product_category
        ORDER BY total_sales_inr DESC
    ) AS sales_rank

FROM amazon_sales

ORDER BY product_category, sales_rank;

-- DENSE_RANK() Window Function

SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr,

    DENSE_RANK() OVER (
        PARTITION BY product_category
        ORDER BY total_sales_inr DESC
    ) AS dense_sales_rank

FROM amazon_sales

ORDER BY product_category, dense_sales_rank;

-- LAG() Window Function

SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr,

    LAG(total_sales_inr) OVER (
        PARTITION BY product_category
        ORDER BY date
    ) AS previous_sales

FROM amazon_sales

ORDER BY product_category, date

LIMIT 20;

---- LEAD() Window Function

SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr,

    LEAD(total_sales_inr) OVER (
        PARTITION BY product_category
        ORDER BY date
    ) AS next_sales

FROM amazon_sales

ORDER BY product_category, date

LIMIT 20;

-- Sales Growth Analysis

WITH sales_analysis AS (
    SELECT
        order_id,
        date,
        product_category,
        product_name,
        total_sales_inr,

        LAG(total_sales_inr) OVER (
            PARTITION BY product_category
            ORDER BY date
        ) AS previous_sales

    FROM amazon_sales
)

SELECT
    order_id,
    product_category,
    product_name,
    total_sales_inr AS current_sales,
    previous_sales,

    ROUND(
        (total_sales_inr - previous_sales)::NUMERIC,
        2
    ) AS sales_difference,

    ROUND(
        ((total_sales_inr - previous_sales)
        / NULLIF(previous_sales, 0) * 100)::NUMERIC,
        2
    ) AS growth_percentage

FROM sales_analysis
ORDER BY product_category, date
LIMIT 20;

---- Monthly Sales Analysis

SELECT
    DATE_TRUNC('month', date) AS sales_month,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY DATE_TRUNC('month', date)

ORDER BY sales_month;

-- Monthly Sales Growth Analysis

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date) AS sales_month,
        SUM(total_sales_inr) AS current_revenue
    FROM amazon_sales
    GROUP BY DATE_TRUNC('month', date)
),

sales_growth AS (
    SELECT
        sales_month,
        current_revenue,

        LAG(current_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_revenue

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(current_revenue, 2) AS current_revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,

    ROUND(
        current_revenue - previous_revenue, 2
    ) AS revenue_difference,

    ROUND(
        ((current_revenue - previous_revenue)
        / NULLIF(previous_revenue, 0)) * 100, 2
    ) AS growth_percentage

FROM sales_growth
ORDER BY sales_month;

-- Top 10 Customers Analysis

SELECT
    customer_id,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue,
    ROUND(AVG(total_sales_inr), 2) AS avg_order_value

FROM amazon_sales

GROUP BY customer_id

ORDER BY total_revenue DESC

LIMIT 10;

-- Delivery Status Analysis

SELECT
    delivery_status,
    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM amazon_sales), 2
    ) AS percentage_of_orders,

    ROUND(
        SUM(total_sales_inr), 2
    ) AS total_revenue

FROM amazon_sales

GROUP BY delivery_status

ORDER BY total_orders DESC;

-- Payment Method Analysis

SELECT
    payment_method,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM amazon_sales), 2
    ) AS order_percentage,

    ROUND(
        SUM(total_sales_inr), 2
    ) AS total_revenue,

    ROUND(
        AVG(total_sales_inr), 2
    ) AS avg_order_value

FROM amazon_sales

GROUP BY payment_method

ORDER BY total_revenue DESC;

-- Customer Segmentation Analysis

WITH customer_revenue AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,
        SUM(total_sales_inr) AS total_revenue

    FROM amazon_sales

    GROUP BY customer_id
),

customer_segments AS (
    SELECT
        customer_id,
        total_orders,
        total_revenue,

        CASE
            WHEN total_revenue >=
                 (SELECT AVG(total_revenue) * 2
                  FROM customer_revenue)
                THEN 'High Value'

            WHEN total_revenue >=
                 (SELECT AVG(total_revenue)
                  FROM customer_revenue)
                THEN 'Medium Value'

            ELSE 'Low Value'
        END AS customer_segment

    FROM customer_revenue
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_revenue), 2) AS total_revenue

FROM customer_segments

GROUP BY customer_segment

ORDER BY total_revenue DESC;

-- Product Category Performance Analysis

SELECT
    product_category,

    COUNT(*) AS total_orders,

    SUM(quantity) AS total_quantity,

    ROUND(
        SUM(total_sales_inr), 2
    ) AS total_revenue,

    ROUND(
        AVG(review_rating), 2
    ) AS average_rating

FROM amazon_sales

GROUP BY product_category

ORDER BY total_revenue DESC;

-- Payment Method Analysis

SELECT
    payment_method,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY payment_method

ORDER BY total_revenue DESC;

-- State-wise Sales Analysis

SELECT
    state,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY state

ORDER BY total_revenue DESC

LIMIT 10;

-- Product-wise Sales Analysis

SELECT
    product_name,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY product_name

ORDER BY total_revenue DESC

LIMIT 10;

-- Average Order Value Analysis

SELECT
    product_category,
    COUNT(*) AS total_orders,

    ROUND(
        SUM(total_sales_inr) / COUNT(*), 2
    ) AS average_order_value

FROM amazon_sales

GROUP BY product_category

ORDER BY average_order_value DESC;

-- Delivery Status Analysis

SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY delivery_status

ORDER BY total_orders DESC;

-- Monthly Revenue Analysis

SELECT
    DATE_TRUNC('month', date) AS sales_month,

    COUNT(*) AS total_orders,

    ROUND(
        SUM(total_sales_inr), 2
    ) AS total_revenue

FROM amazon_sales

GROUP BY DATE_TRUNC('month', date)

ORDER BY sales_month;

-- Monthly Sales Growth Analysis

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date) AS sales_month,
        SUM(total_sales_inr) AS current_revenue
    FROM amazon_sales
    GROUP BY DATE_TRUNC('month', date)
),

sales_growth AS (
    SELECT
        sales_month,
        current_revenue,

        LAG(current_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_revenue

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(current_revenue, 2) AS current_revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,

    ROUND(
        current_revenue - previous_revenue, 2
    ) AS revenue_difference,

    ROUND(
        (current_revenue - previous_revenue)
        / NULLIF(previous_revenue, 0) * 100, 2
    ) AS growth_percentage

FROM sales_growth
ORDER BY sales_month;


-- Business Insight 1: Category-wise Revenue Contribution

WITH category_revenue AS (
    SELECT
        product_category,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY product_category
),
total_sales AS (
    SELECT SUM(total_revenue) AS overall_revenue
    FROM category_revenue
)

SELECT
    c.product_category,
    ROUND(c.total_revenue, 2) AS total_revenue,
    ROUND(
        (c.total_revenue / t.overall_revenue) * 100,
        2
    ) AS revenue_percentage

FROM category_revenue c
CROSS JOIN total_sales t

ORDER BY total_revenue DESC;


-- Business Insight 2: Top 10 Best-Selling Products

SELECT
    product_name,
    product_category,
    SUM(quantity) AS total_quantity_sold,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY
    product_name,
    product_category

ORDER BY total_quantity_sold DESC

LIMIT 10;


-- Business Insight 3: Monthly Revenue Performance

SELECT
    DATE_TRUNC('month', date) AS sales_month,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue

FROM amazon_sales

GROUP BY DATE_TRUNC('month', date)

ORDER BY total_revenue DESC

LIMIT 12;


-- Business Insight 4: Top 10 Revenue Generating Customers

SELECT
    customer_id,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue,
    ROUND(AVG(total_sales_inr), 2) AS avg_order_value

FROM amazon_sales

GROUP BY customer_id

ORDER BY total_revenue DESC

LIMIT 10;


-- Business Insight 5: Customer Segmentation

WITH customer_revenue AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,
        SUM(total_sales_inr) AS total_revenue
    FROM amazon_sales
    GROUP BY customer_id
),

customer_segments AS (
    SELECT
        customer_id,
        total_orders,
        total_revenue,

        CASE
            WHEN total_revenue >= 300000
                THEN 'High Value'
            WHEN total_revenue >= 100000
                THEN 'Medium Value'
            ELSE 'Low Value'
        END AS customer_segment

    FROM customer_revenue
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_revenue), 2) AS total_revenue

FROM customer_segments

GROUP BY customer_segment

ORDER BY total_revenue DESC;


-- Business Insight 6: Payment Method Performance

SELECT
    payment_method,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue,
    ROUND(AVG(total_sales_inr), 2) AS avg_order_value

FROM amazon_sales

GROUP BY payment_method

ORDER BY total_revenue DESC;


-- Business Insight 7: State-wise Sales Performance

SELECT
    state,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total_sales_inr), 2) AS total_revenue,
    ROUND(AVG(total_sales_inr), 2) AS avg_order_value

FROM amazon_sales

GROUP BY state

ORDER BY total_revenue DESC

LIMIT 10;


-- Business Insight 8: Product Category Performance & Customer Rating

SELECT
    product_category,

    COUNT(*) AS total_orders,

    SUM(quantity) AS total_quantity,

    ROUND(SUM(total_sales_inr), 2) AS total_revenue,

    ROUND(AVG(total_sales_inr), 2) AS average_order_value,

    ROUND(AVG(review_rating), 2) AS average_rating

FROM amazon_sales

GROUP BY product_category

ORDER BY total_revenue DESC;


-- Business Insight 9: Delivery Status & Revenue Performance

SELECT
    delivery_status,

    COUNT(*) AS total_orders,

    SUM(quantity) AS total_quantity,

    ROUND(SUM(total_sales_inr), 2) AS total_revenue,

    ROUND(AVG(total_sales_inr), 2) AS avg_order_value,

    ROUND(AVG(review_rating), 2) AS average_rating

FROM amazon_sales

GROUP BY delivery_status

ORDER BY total_revenue DESC;


-- Business Insight 10: Overall Business Performance

SELECT

    COUNT(*) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT product_name) AS total_products,

    SUM(quantity) AS total_quantity_sold,

    ROUND(SUM(total_sales_inr), 2) AS total_revenue,

    ROUND(AVG(total_sales_inr), 2) AS average_order_value,

    ROUND(AVG(review_rating), 2) AS average_customer_rating,

    COUNT(DISTINCT state) AS total_states


