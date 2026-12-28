-- DAY 004
-- Topic: Common Table Expressions (CTEs)
-- Difficulty: Easy

-- TASK 1
-- Using a CTE, identify customers earning above
-- 50000 per month.
--
-- Return:
--   customer_id
--   customer_name
--   monthly_income
--
-- Sort by monthly_income in descending order.

WITH earning_threshold AS (
    SELECT
        customer_id,
        customer_name,
        monthly_income
    FROM finance.customers
    WHERE monthly_income > 50000
)

SELECT * FROM earning_threshold
ORDER BY monthly_income DESC;


-- TASK 2
-- Using a CTE, calculate the total number of
-- customers in each region.
--
-- From the CTE, retrieve only regions with
-- more than 100 customers.
--
-- Return:
--   region
--   total_customers
--
-- Sort by total_customers in descending order.

WITH regions_with_more_than_100_customers AS (
    SELECT 
        region,
        COUNT(*) AS total_customers
    FROM finance.customers
    GROUP BY region
)

SELECT * 
FROM regions_with_more_than_100_customers
WHERE total_customers > 100
ORDER BY total_customers DESC;


-- TASK 3
-- Using two CTEs, identify customers earning
-- above the overall average monthly income.
--
-- Return:
--   customer_id
--   customer_name
--   monthly_income
--
-- Sort by monthly_income in descending order.

WITH overall_avg_monthly_income AS (
    SELECT 
        AVG(monthly_income) AS average
    FROM finance.customers

),
above_avg_monthly_income AS (
    SELECT 
        customer_id,
        customer_name,
        monthly_income
    FROM finance.customers
    WHERE monthly_income > (SELECT average FROM overall_avg_monthly_income)
)

SELECT * FROM above_avg_monthly_income
ORDER BY monthly_income DESC;