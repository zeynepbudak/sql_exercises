# FLO Customer Analysis with SQL

SQL queries (Microsoft SQL Server) that answer business questions about the customers of FLO, an omnichannel shoe retailer.

## Data

About 20,000 customers who made their last purchase in 2020–2021 and shopped both online and offline. Each row is one customer.

| Column | Description |
|---|---|
| `master_id` | Unique customer ID |
| `order_channel` | Channel used for shopping (Android, iOS, Desktop, Mobile, Offline) |
| `last_order_channel` | Channel of the most recent purchase |
| `first_order_date` / `last_order_date` | Dates of the first and the most recent purchase |
| `last_order_date_online` / `last_order_date_offline` | Most recent online / offline purchase date |
| `order_num_total_ever_online` / `_offline` | Total number of online / offline purchases |
| `customer_value_total_ever_online` / `_offline` | Total online / offline spend |
| `interested_in_categories_12` | Categories bought in the last 12 months, e.g. `[KADIN, ERKEK]` (women, men) |
| `store_type` | Companies the customer bought from, e.g. `A,B` |

> The dataset is private and is not included in this repository.

## Questions answered

| # | Question | SQL features |
|---|---|---|
| 1 | Create the database and table | `CREATE DATABASE`, `CREATE TABLE` |
| 2–4 | Number of customers, total orders and revenue, revenue per order | `COUNT(DISTINCT)`, `SUM`, `ROUND` |
| 5–8 | Revenue and orders by channel, store type and year of first purchase | `GROUP BY`, `YEAR` |
| 9–10 | Most popular categories and store type | `STRING_SPLIT`, `CROSS APPLY`, `TRIM`, `TOP`, `ROW_NUMBER` |
| 11 | Most popular category in each channel | `CROSS APPLY` with `TOP 1` |
| 12–14 | Top customers by spend, their revenue per order and days between orders | `TOP`, `DATEDIFF` |
| 15 | Top customer in each channel | `ROW_NUMBER() OVER (PARTITION BY ...)` |
| 16 | Customers with the most recent purchase | subquery with `MAX` |

The bonus queries split the list columns (`store_type`, `interested_in_categories_12`) into single values, to count each store and category separately.

## How to run

1. Create the table with the first query in `flo_customer_analysis.sql`.
2. Import the CSV file into the `FLO` table (for example with the SQL Server Import Wizard).
3. Run the other queries one at a time.

Requires SQL Server 2017 or later (`STRING_SPLIT` and `TRIM`).
