-- DAY 002
-- Topic: GROUP BY, HAVING, Aggregate Functions
-- Difficulty: Medium

-- TASK 1
-- The Finance team wants to identify regions with
-- a strong concentration of high-income customers.
--
-- Retrieve regions with at least 5 customers
-- earning above 50000 per month.
--
-- Return:
--   region
--   total_customers
--   average_monthly_income
--   highest_monthly_income
--
-- Sort by average_monthly_income from highest to lowest.
-- Break ties by region in ascending order.

SELECT
    region,
    COUNT(*)      AS total_customers,
    AVG(monthly_income)     AS average_monthly_income,
    MAX(monthly_income)     AS highest_monthly_income
FROM finance.customers
WHERE monthly_income > 50000
GROUP BY region
HAVING COUNT(*) >= 5
ORDER BY average_monthly_income DESC, region ASC;