# Daily SQL Practice

A simple daily PostgreSQL practice journal using synthetic financial data. The goal is consistent SQL practice, not production engineering.

## Setup (once)

1. Create a new PostgreSQL database named `finance_practice` (separate from other projects).
2. Connect to that database in VS Code or psql. Run the entire `dataset/setup.sql` file once, using PostgreSQL 12 or newer. The script creates a new `finance` schema, inserts four million rows and reports the table counts. It does not drop any objects. Do not run it again against an existing `finance` schema.
3. Confirm each of the four tables has 1,000,000 rows. Keep the database on your computer; GitHub only needs the SQL files.

For psql users, from the repository root (adjust the role/port if your local installation differs):

```bash
psql -U postgres -d postgres -c 'CREATE DATABASE finance_practice;'
psql -U postgres -d finance_practice -v ON_ERROR_STOP=1 -f dataset/setup.sql
```

Use your existing local PostgreSQL credentials. Do not put passwords in Git or SQL files. The generator uses PostgreSQL's built-in `generate_series()` and seeded random numbers; it needs no CSV downloads or external libraries. Exact synthetic values may differ across PostgreSQL versions. Allow several minutes and sufficient free disk space (a few GB of headroom is sensible). This generator is not a production banking model.

## Dataset

All amounts are Philippine pesos (PHP). All data is fictional. Snapshot date: 2025-12-31; transaction history: 2023–2025.

| Table | Grain | Rows |
|---|---|---:|
| `finance.customers` | One row per customer | 1,000,000 |
| `finance.accounts` | One row per account | 1,000,000 |
| `finance.transactions` | One row per transaction | 1,000,000 |
| `finance.loans` | One row per loan | 1,000,000 |

Relationships: customers → accounts → transactions; customers → loans. Each relationship is one-to-many; some parents have no children. Many transactions are concentrated in a subset of accounts. Customer income can be NULL (unknown), or zero (known zero). Account and loan status are snapshot attributes, not a status history. Transaction amount is signed; only `completed` transactions represent settled movement. Transfers are not modeled as paired ledger entries, so this is not a double-entry accounting system. Loan outstanding principal is a synthetic snapshot, not calculated from repayment history. Annual interest rate is in percent (8.50 = 8.5%). No currency conversion is needed.

## Daily workflow

1. Create the next file in `practice/`, such as `day_002.sql`.
2. Add the question as a comment, write your solution, run it, and inspect the result.
3. Optionally add a short note on mistakes or lessons learned.
4. Commit and push after practice (once GitHub is connected):

```bash
git add practice/
git commit -m "Day 002 - SQL practice"
git push
```

No issues, pull requests, branches or elaborate documentation are required. Practice files should contain queries, not actual database exports or credentials.
