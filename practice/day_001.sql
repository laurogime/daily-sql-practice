-- DAY 001
-- Topic: SELECT, WHERE, ORDER BY, LIMIT
-- Difficulty: Easy

-- TASK 1
-- Retrieve all columns from the customers table.

SELECT *
FROM finance.customers;

-- TASK 2
-- Retrieve the customer_id and customer_name of all customers.

SELECT 
    customer_id,
    customer_name
FROM finance.customers;

-- TASK 3
-- Retrieve all customers from NCR.

SELECT
    customer_id,
    customer_name
FROM finance.customers
WHERE region = 'NCR';


-- TASK 4
-- Retrieve customers with a monthly income above 50000.

SELECT
    customer_id,
    customer_name,
    monthly_income
FROM finance.customers
WHERE monthly_income > 50000;

-- TASK 5
-- Retrieve all customers sorted by monthly_income
-- from highest to lowest, with NULL values last.

SELECT
    customer_id,
    customer_name,
    monthly_income
FROM finance.customers
ORDER BY monthly_income DESC NULLS LAST;

-- TASK 6
-- Retrieve the 10 most recently registered customers.

SELECT
    customer_id,
    customer_name,
    joined_date
FROM finance.customers
ORDER BY joined_date DESC
LIMIT 10;