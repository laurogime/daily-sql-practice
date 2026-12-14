-- Daily SQL Practice: synthetic Philippine retail banking data.
-- PostgreSQL 12+; run with psql in the finance_practice database.
-- Default: fail if the schema exists. Pass -v reset_dataset=on to replace it.
-- All 4 tables are populated in one transaction (50,000 rows each).
BEGIN;

DO $$
BEGIN
    IF current_database() <> 'finance_practice' THEN
        RAISE EXCEPTION 'Connect to finance_practice before running setup.sql';
    END IF;
END $$;

\if :{?reset_dataset}
    \if :reset_dataset
        DROP TABLE IF EXISTS finance.transactions, finance.loans, finance.accounts, finance.customers;
        DROP SCHEMA IF EXISTS finance;
    \endif
\endif

CREATE SCHEMA finance;
SELECT setseed(0.42);

CREATE TABLE finance.customers (
    customer_id       integer PRIMARY KEY,
    customer_name     text NOT NULL,
    birth_date        date NOT NULL,
    region            text NOT NULL,
    employment_status text NOT NULL,
    monthly_income    numeric(12,2),
    joined_date       date NOT NULL
);

CREATE TABLE finance.accounts (
    account_id   integer PRIMARY KEY,
    customer_id  integer NOT NULL REFERENCES finance.customers(customer_id),
    account_type text NOT NULL,
    opened_date  date NOT NULL,
    status       text NOT NULL
);

CREATE TABLE finance.transactions (
    transaction_id   integer PRIMARY KEY,
    account_id       integer NOT NULL REFERENCES finance.accounts(account_id),
    transaction_date timestamp NOT NULL,
    transaction_type text NOT NULL,
    amount           numeric(12,2) NOT NULL,
    channel          text NOT NULL,
    status           text NOT NULL
);

CREATE TABLE finance.loans (
    loan_id               integer PRIMARY KEY,
    customer_id           integer NOT NULL REFERENCES finance.customers(customer_id),
    loan_type             text NOT NULL,
    origination_date      date NOT NULL,
    term_months           integer NOT NULL,
    principal             numeric(12,2) NOT NULL,
    annual_interest_rate  numeric(5,2) NOT NULL,
    outstanding_principal numeric(12,2) NOT NULL,
    status                text NOT NULL
);

-- Customers: all names are placeholders; no real customer data.
WITH draws AS MATERIALIZED (
    SELECT i, random() AS age_r, random() AS region_r,
           random() AS employment_r, random() AS income_r,
           random() AS missing_r, random() AS joined_r
    FROM generate_series(1, 50000) AS g(i)
), attributes AS (
    SELECT *, CASE WHEN employment_r < 0.55 THEN 'employed'
                   WHEN employment_r < 0.75 THEN 'self_employed'
                   WHEN employment_r < 0.85 THEN 'unemployed'
                   WHEN employment_r < 0.93 THEN 'student'
                   ELSE 'retired' END AS employment
    FROM draws
)
INSERT INTO finance.customers
    (customer_id, customer_name, birth_date, region, employment_status, monthly_income, joined_date)
SELECT i, 'Customer ' || lpad(i::text, 7, '0'),
       DATE '1950-01-01' + floor(age_r * (DATE '2001-01-01' - DATE '1950-01-01'))::int,
       CASE WHEN region_r < 0.25 THEN 'NCR'
            WHEN region_r < 0.48 THEN 'CALABARZON'
            WHEN region_r < 0.62 THEN 'Central Luzon'
            WHEN region_r < 0.73 THEN 'Central Visayas'
            WHEN region_r < 0.82 THEN 'Western Visayas'
            WHEN region_r < 0.90 THEN 'Davao Region'
            WHEN region_r < 0.96 THEN 'Bicol Region'
            ELSE 'Other' END,
       employment,
       CASE WHEN missing_r < 0.05 THEN NULL
            WHEN employment = 'unemployed' THEN 0
            WHEN employment = 'student' THEN round((income_r * 15000)::numeric, 2)
            WHEN employment = 'retired' THEN round((5000 + income_r * 45000)::numeric, 2)
            ELSE round((12000 + power(income_r, 2) * 138000)::numeric, 2) END,
       DATE '2015-01-01' + floor(joined_r * (DATE '2020-01-01' - DATE '2015-01-01'))::int
FROM attributes;

-- 35,000 customers have at least one account; 15,000 have none.
-- Additional accounts are assigned to the first 35,000 customers.
WITH draws AS MATERIALIZED (
    SELECT i, random() AS customer_r, random() AS type_r,
           random() AS opened_r, random() AS status_r
    FROM generate_series(1, 50000) AS g(i)
)
INSERT INTO finance.accounts (account_id, customer_id, account_type, opened_date, status)
SELECT i,
       CASE WHEN i <= 35000 THEN i ELSE 1 + floor(customer_r * 35000)::int END,
       CASE WHEN type_r < 0.65 THEN 'savings'
            WHEN type_r < 0.85 THEN 'checking'
            ELSE 'time_deposit' END,
       DATE '2020-01-01' + floor(opened_r * (DATE '2023-01-01' - DATE '2020-01-01'))::int,
       CASE WHEN status_r < 0.85 THEN 'active'
            WHEN status_r < 0.95 THEN 'dormant'
            ELSE 'closed' END
FROM draws;

-- Transactions are intentionally concentrated in a subset of accounts.
-- Amount is signed: positive = inflow, negative = outflow.
-- Only completed transactions count toward settled cash flow.
WITH draws AS MATERIALIZED (
    SELECT i, random() AS skew_r, random() AS account_r,
           random() AS date_r, random() AS type_r,
           random() AS amount_r, random() AS channel_r, random() AS status_r
    FROM generate_series(1, 50000) AS g(i)
), attributes AS (
    SELECT *, CASE WHEN type_r < 0.25 THEN 'deposit'
                   WHEN type_r < 0.43 THEN 'withdrawal'
                   WHEN type_r < 0.57 THEN 'transfer_in'
                   WHEN type_r < 0.71 THEN 'transfer_out'
                   WHEN type_r < 0.87 THEN 'card_payment'
                   WHEN type_r < 0.97 THEN 'bill_payment'
                   ELSE 'interest_credit' END AS txn_type
    FROM draws
)
INSERT INTO finance.transactions
    (transaction_id, account_id, transaction_date, transaction_type, amount, channel, status)
SELECT i,
       1 + floor(account_r * CASE WHEN skew_r < 0.80 THEN 5000 ELSE 50000 END)::int,
       TIMESTAMP '2023-01-01 00:00:00'
           + floor(date_r * extract(epoch FROM (TIMESTAMP '2026-01-01' - TIMESTAMP '2023-01-01'))) * INTERVAL '1 second',
       txn_type,
       (CASE WHEN txn_type IN ('withdrawal','transfer_out','card_payment','bill_payment') THEN -1 ELSE 1 END)
           * round((CASE WHEN txn_type = 'interest_credit' THEN 1 + amount_r * 500
                         ELSE 50 + power(amount_r, 3) * 99950 END)::numeric, 2),
       CASE WHEN txn_type = 'interest_credit' THEN 'system'
            WHEN txn_type = 'card_payment' THEN 'card'
            WHEN txn_type = 'withdrawal' THEN CASE WHEN channel_r < 0.8 THEN 'atm' ELSE 'branch' END
            WHEN txn_type = 'deposit' THEN CASE WHEN channel_r < 0.6 THEN 'branch' ELSE 'atm' END
            WHEN channel_r < 0.75 THEN 'mobile'
            WHEN channel_r < 0.95 THEN 'web'
            ELSE 'branch' END,
       CASE WHEN txn_type = 'interest_credit' OR status_r < 0.94 THEN 'completed'
            WHEN status_r < 0.97 THEN 'failed'
            WHEN status_r < 0.99 THEN 'pending'
            ELSE 'reversed' END
FROM attributes;

-- Loans: outstanding principal is a synthetic snapshot at 2025-12-31.
-- Interest rate is expressed as a percentage (e.g. 8.50 means 8.5%).
WITH draws AS MATERIALIZED (
    SELECT i, random() AS customer_r, random() AS type_r,
           random() AS date_r, random() AS term_r, random() AS principal_r,
           random() AS rate_r, random() AS status_r, random() AS remaining_r
    FROM generate_series(1, 50000) AS g(i)
), attributes AS (
    SELECT *, CASE WHEN type_r < 0.50 THEN 'personal'
                   WHEN type_r < 0.72 THEN 'auto'
                   WHEN type_r < 0.88 THEN 'home'
                   ELSE 'business' END AS kind,
              CASE WHEN status_r < 0.62 THEN 'active'
                   WHEN status_r < 0.90 THEN 'paid'
                   WHEN status_r < 0.97 THEN 'overdue'
                   ELSE 'defaulted' END AS loan_status
    FROM draws
), terms AS (
    SELECT *,
           round((CASE kind
                    WHEN 'personal' THEN 10000 + principal_r * 490000
                    WHEN 'auto' THEN 150000 + principal_r * 1350000
                    WHEN 'home' THEN 500000 + principal_r * 4500000
                    ELSE 50000 + principal_r * 1950000 END)::numeric, 2) AS principal_amount
    FROM attributes
)
INSERT INTO finance.loans
    (loan_id, customer_id, loan_type, origination_date, term_months, principal,
     annual_interest_rate, outstanding_principal, status)
SELECT i, 1 + floor(customer_r * 42500)::int, kind,
       DATE '2021-01-01' + floor(date_r * (DATE '2026-01-01' - DATE '2021-01-01'))::int,
       CASE kind WHEN 'home' THEN 60 + 12 * floor(term_r * 16)::int
                 WHEN 'auto' THEN 12 + 12 * floor(term_r * 5)::int
                 ELSE 6 + 6 * floor(term_r * 10)::int END,
       principal_amount,
       round((CASE kind WHEN 'home' THEN 5 + rate_r * 5
                        WHEN 'auto' THEN 6 + rate_r * 8
                        WHEN 'business' THEN 7 + rate_r * 13
                        ELSE 8 + rate_r * 16 END)::numeric, 2),
       CASE WHEN loan_status = 'paid' THEN 0
            ELSE round(principal_amount * (0.05 + remaining_r::numeric * 0.95), 2) END,
       loan_status
FROM terms;

COMMIT;

ANALYZE finance.customers;
ANALYZE finance.accounts;
ANALYZE finance.transactions;
ANALYZE finance.loans;

-- Expected: exactly 50,000 rows for each table.
SELECT 'customers' AS table_name, count(*) AS row_count FROM finance.customers
UNION ALL SELECT 'accounts', count(*) FROM finance.accounts
UNION ALL SELECT 'transactions', count(*) FROM finance.transactions
UNION ALL SELECT 'loans', count(*) FROM finance.loans;