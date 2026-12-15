--Quy ước chung
USE EcommerceDB;
GO
CREATE OR ALTER VIEW dbo.vw_valid_orders AS
SELECT order_id, customer_id, order_date, total_amount
FROM   dbo.Orders
WHERE  order_status IN ('Completed', 'Shipped', 'Processing');
GO

-- Overall Retention
DECLARE @as_of        DATE = (SELECT MAX(order_date) FROM dbo.vw_valid_orders);
DECLARE @inactive_days INT = 90;

WITH cust AS (
    SELECT customer_id,
           COUNT(DISTINCT order_id) AS order_cnt,
           MIN(order_date)          AS first_dt,
           MAX(order_date)          AS last_dt
    FROM   dbo.vw_valid_orders
    GROUP  BY customer_id
),
agg AS (
    SELECT COUNT(*)                                                   AS total_customers,
           SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END)            AS repeat_customers,
           SUM(CASE WHEN order_cnt = 1  THEN 1 ELSE 0 END)            AS one_time_customers,
           SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, @as_of)
                    THEN 1 ELSE 0 END)                                AS eligible_customers,
           SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, @as_of)
                     AND DATEDIFF(DAY, last_dt, @as_of) > @inactive_days
                    THEN 1 ELSE 0 END)                                AS churned_customers
    FROM cust
)
SELECT *,
       repeat_customers   * 1.0 / total_customers    AS repeat_rate,
       one_time_customers * 1.0 / total_customers    AS one_time_rate,
       churned_customers  * 1.0 / eligible_customers AS churn_rate
FROM agg;


-- Retention theo tháng
WITH months AS (
    SELECT DISTINCT EOMONTH(order_date) AS month_end
    FROM   dbo.vw_valid_orders
),
snap AS (
    SELECT m.month_end,
           o.customer_id,
           COUNT(DISTINCT o.order_id) AS order_cnt,
           MIN(o.order_date)          AS first_dt,
           MAX(o.order_date)          AS last_dt
    FROM   months m
    JOIN   dbo.vw_valid_orders o ON o.order_date <= m.month_end
    GROUP  BY m.month_end, o.customer_id
)
SELECT month_end,
       COUNT(*)                                                         AS total_customers,
       SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END)                  AS repeat_customers,
       SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) * 1.0 / COUNT(*) AS repeat_rate,
       SUM(CASE WHEN order_cnt = 1  THEN 1 ELSE 0 END)                  AS one_time_customers,
       SUM(CASE WHEN order_cnt = 1  THEN 1 ELSE 0 END) * 1.0 / COUNT(*) AS one_time_rate,
       SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, month_end)
                THEN 1 ELSE 0 END)                                      AS eligible_customers,
       SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, month_end)
                 AND DATEDIFF(DAY, last_dt, month_end) > @inactive_days
                THEN 1 ELSE 0 END)                                      AS churned_customers,
       SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, month_end)
                 AND DATEDIFF(DAY, last_dt, month_end) > @inactive_days
                THEN 1.0 ELSE 0 END)
         / NULLIF(SUM(CASE WHEN first_dt <= DATEADD(DAY, -@inactive_days, month_end)
                           THEN 1 ELSE 0 END), 0)                       AS churn_rate
FROM snap
GROUP BY month_end
ORDER BY month_end;

-- Repeat Rate theo Acquisition Channel
WITH cust AS (
    SELECT customer_id,
           COUNT(DISTINCT order_id) AS order_cnt,
           MIN(order_date)          AS first_dt,
           MAX(order_date)          AS last_dt
    FROM   dbo.vw_valid_orders
    GROUP  BY customer_id
)
SELECT c.acquisition_channel,
       COUNT(*)                                                   AS total_customers,
       SUM(CASE WHEN x.order_cnt >= 2 THEN 1 ELSE 0 END)          AS repeat_customers,
       SUM(CASE WHEN x.order_cnt >= 2 THEN 1 ELSE 0 END) * 1.0 / COUNT(*) AS repeat_rate,
       AVG(x.order_cnt * 1.0)                                     AS avg_orders_per_customer
FROM cust x
JOIN dbo.Customers c ON c.customer_id = x.customer_id
GROUP BY c.acquisition_channel
ORDER BY repeat_rate DESC;