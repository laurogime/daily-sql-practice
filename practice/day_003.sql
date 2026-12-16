-- DAY 003
-- Difficulty: Medium

-- TASK 1
-- Retrieve the total number of customers in each region.
-- Sort from highest to lowest customer count.

SELECT 
    region,
    COUNT(*) AS total_customers
FROM finance.customers
GROUP BY region
ORDER BY total_customers DESC;

-- TASK 2
-- Retrieve the average, minimum and maximum monthly
-- income for each employment status.
-- Round the average income to 2 decimal places.

SELECT
    employment_status,
    ROUND(AVG(monthly_income), 2) AS avg_monthly_income,
    MAX(monthly_income) AS max_monthly_income,
    MIN(monthly_income) AS min_monthly_income
FROM finance.customers
GROUP BY employment_status