/* =============================================================================
   FLO Customer Analysis with SQL (Microsoft SQL Server / T-SQL)

   Data: about 20,000 FLO customers who made their last purchase in 2020-2021
   and shopped both online and offline. One row per customer.
   ============================================================================= */


-- Q1. Create a database called CUSTOMERS and a table called FLO with the columns of the dataset.

CREATE DATABASE CUSTOMERS;
GO
USE CUSTOMERS;
GO

CREATE TABLE FLO (
    master_id                          VARCHAR(50),
    order_channel                      VARCHAR(50),
    last_order_channel                 VARCHAR(50),
    first_order_date                   DATE,
    last_order_date                    DATE,
    last_order_date_online             DATE,
    last_order_date_offline            DATE,
    order_num_total_ever_online        INT,
    order_num_total_ever_offline       INT,
    customer_value_total_ever_offline  FLOAT,
    customer_value_total_ever_online   FLOAT,
    interested_in_categories_12        VARCHAR(200),   -- a list such as "[KADIN, ERKEK, AKTIFSPOR]"
    store_type                         VARCHAR(10)
);


-- Q2. How many different customers made a purchase?

SELECT COUNT(DISTINCT master_id) AS customer_count
FROM FLO;


-- Q3. Total number of purchases and total revenue

SELECT
    SUM(order_num_total_ever_online + order_num_total_ever_offline)                   AS total_orders,
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline), 2) AS total_revenue
FROM FLO;


-- Q4. Average revenue per purchase

SELECT
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline)
          / SUM(order_num_total_ever_online + order_num_total_ever_offline), 2) AS revenue_per_order
FROM FLO;


-- Q5. Total revenue and number of purchases by last order channel

SELECT
    last_order_channel,
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline), 2) AS total_revenue,
    SUM(order_num_total_ever_online + order_num_total_ever_offline)                   AS total_orders
FROM FLO
GROUP BY last_order_channel
ORDER BY total_revenue DESC;


-- Q6. Total revenue by store type

SELECT
    store_type,
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline), 2) AS total_revenue
FROM FLO
GROUP BY store_type
ORDER BY total_revenue DESC;

-- Bonus: revenue per single store. A customer of several stores (e.g. "A,B") is split
-- equally between them, because the data do not show how much was spent in each store.

SELECT
    TRIM(s.value)                                 AS store,
    ROUND(SUM(t.total_revenue / t.store_count), 2) AS total_revenue
FROM (
    SELECT
        store_type,
        (SELECT COUNT(*) FROM STRING_SPLIT(store_type, ',')) * 1.0                AS store_count,
        SUM(customer_value_total_ever_online + customer_value_total_ever_offline) AS total_revenue
    FROM FLO
    GROUP BY store_type
) AS t
CROSS APPLY STRING_SPLIT(t.store_type, ',') AS s
GROUP BY TRIM(s.value)
ORDER BY total_revenue DESC;


-- Q7. Number of purchases by year of the customer's first purchase

SELECT
    YEAR(first_order_date)                                          AS first_order_year,
    SUM(order_num_total_ever_online + order_num_total_ever_offline) AS total_orders
FROM FLO
GROUP BY YEAR(first_order_date)
ORDER BY first_order_year;


-- Q8. Average revenue per purchase by last order channel

SELECT
    last_order_channel,
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline), 2) AS total_revenue,
    SUM(order_num_total_ever_online + order_num_total_ever_offline)                   AS total_orders,
    ROUND(SUM(customer_value_total_ever_online + customer_value_total_ever_offline)
          / SUM(order_num_total_ever_online + order_num_total_ever_offline), 2)       AS revenue_per_order
FROM FLO
GROUP BY last_order_channel
ORDER BY revenue_per_order DESC;


-- Q9. Most popular category combination in the last 12 months

SELECT
    interested_in_categories_12,
    COUNT(*) AS customer_count
FROM FLO
GROUP BY interested_in_categories_12
ORDER BY customer_count DESC;

-- Bonus: most popular single category. The list "[KADIN, ERKEK]" is split into its
-- categories; TRIM removes the space after each comma (" ERKEK" -> "ERKEK").

SELECT
    TRIM(c.value) AS category,
    COUNT(*)      AS customer_count
FROM FLO
CROSS APPLY STRING_SPLIT(REPLACE(REPLACE(interested_in_categories_12, '[', ''), ']', ''), ',') AS c
WHERE TRIM(c.value) <> ''
GROUP BY TRIM(c.value)
ORDER BY customer_count DESC;


-- Q10. Most common store type

SELECT TOP 1
    store_type,
    COUNT(*) AS customer_count
FROM FLO
GROUP BY store_type
ORDER BY customer_count DESC;

-- Bonus: the same with ROW_NUMBER

SELECT store_type, customer_count
FROM (
    SELECT
        store_type,
        COUNT(*)                               AS customer_count,
        ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS row_nr
    FROM FLO
    GROUP BY store_type
) AS t
WHERE row_nr = 1;


-- Q11. For each last order channel: the most popular category and its number of purchases

SELECT channels.last_order_channel, top_category.interested_in_categories_12, top_category.total_orders
FROM (SELECT DISTINCT last_order_channel FROM FLO) AS channels
CROSS APPLY (
    SELECT TOP 1
        interested_in_categories_12,
        SUM(order_num_total_ever_online + order_num_total_ever_offline) AS total_orders
    FROM FLO
    WHERE last_order_channel = channels.last_order_channel
    GROUP BY interested_in_categories_12
    ORDER BY total_orders DESC
) AS top_category;


-- Q12. ID of the customer with the highest total spend

SELECT TOP 1
    master_id,
    ROUND(customer_value_total_ever_online + customer_value_total_ever_offline, 2) AS total_revenue
FROM FLO
ORDER BY total_revenue DESC;


-- Q13. Average revenue per purchase and average number of days between purchases
--      of the customer with the highest total spend.
--      "* 1.0" avoids integer division, which would cut off the decimals.

SELECT TOP 1
    master_id,
    ROUND((customer_value_total_ever_online + customer_value_total_ever_offline)
          / (order_num_total_ever_online + order_num_total_ever_offline), 2)            AS revenue_per_order,
    ROUND(DATEDIFF(DAY, first_order_date, last_order_date) * 1.0
          / (order_num_total_ever_online + order_num_total_ever_offline), 1)            AS days_between_orders
FROM FLO
ORDER BY customer_value_total_ever_online + customer_value_total_ever_offline DESC;


-- Q14. The same for the 100 customers with the highest total spend

SELECT TOP 100
    master_id,
    ROUND(customer_value_total_ever_online + customer_value_total_ever_offline, 2)     AS total_revenue,
    order_num_total_ever_online + order_num_total_ever_offline                         AS total_orders,
    ROUND((customer_value_total_ever_online + customer_value_total_ever_offline)
          / (order_num_total_ever_online + order_num_total_ever_offline), 2)            AS revenue_per_order,
    DATEDIFF(DAY, first_order_date, last_order_date)                                   AS days_first_to_last,
    ROUND(DATEDIFF(DAY, first_order_date, last_order_date) * 1.0
          / (order_num_total_ever_online + order_num_total_ever_offline), 1)            AS days_between_orders
FROM FLO
ORDER BY total_revenue DESC;


-- Q15. For each last order channel: the customer with the highest total spend

SELECT last_order_channel, master_id, ROUND(total_revenue, 2) AS total_revenue
FROM (
    SELECT
        last_order_channel,
        master_id,
        customer_value_total_ever_online + customer_value_total_ever_offline AS total_revenue,
        ROW_NUMBER() OVER (PARTITION BY last_order_channel
                           ORDER BY customer_value_total_ever_online + customer_value_total_ever_offline DESC) AS row_nr
    FROM FLO
) AS t
WHERE row_nr = 1;


-- Q16. ID of the customer(s) with the most recent purchase.
--      Several customers bought on the latest date, so all of them are returned.

SELECT master_id, last_order_date
FROM FLO
WHERE last_order_date = (SELECT MAX(last_order_date) FROM FLO);
