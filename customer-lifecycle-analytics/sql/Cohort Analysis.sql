--Quy ước chung
USE EcommerceDB;
GO
CREATE OR ALTER VIEW dbo.vw_valid_orders AS
SELECT order_id, customer_id, order_date, total_amount
FROM   dbo.Orders
WHERE  order_status IN ('Completed', 'Shipped', 'Processing');
GO

CREATE OR ALTER VIEW dbo.vw_cohort_activity AS
WITH first_purchase AS (
    SELECT customer_id,
           DATEFROMPARTS(YEAR(MIN(order_date)), MONTH(MIN(order_date)), 1) AS cohort_month
    FROM   dbo.vw_valid_orders
    GROUP  BY customer_id
)
SELECT o.customer_id,
       f.cohort_month,
       DATEFROMPARTS(YEAR(o.order_date), MONTH(o.order_date), 1)           AS order_month,
       DATEDIFF(MONTH, f.cohort_month, o.order_date)                       AS cohort_index,
       o.order_id,
       o.total_amount
FROM   dbo.vw_valid_orders o
JOIN   first_purchase f ON f.customer_id = o.customer_id;
GO



--Table
SELECT a.cohort_month,
       a.cohort_index,
       cs.cohort_size,
       COUNT(DISTINCT a.customer_id)                                 AS active_customers,
       COUNT(DISTINCT a.customer_id) * 1.0 / cs.cohort_size          AS retention_rate,
       SUM(a.total_amount)                                           AS cohort_revenue,
       SUM(a.total_amount) * 1.0 / cs.cohort_size                    AS revenue_per_customer
FROM dbo.vw_cohort_activity a
JOIN (SELECT cohort_month, COUNT(DISTINCT customer_id) AS cohort_size
      FROM dbo.vw_cohort_activity
      WHERE cohort_index = 0
      GROUP BY cohort_month) cs ON cs.cohort_month = a.cohort_month
GROUP BY a.cohort_month, a.cohort_index, cs.cohort_size
ORDER BY a.cohort_month, a.cohort_index;

--Pivot
WITH long_tbl AS (
    SELECT a.cohort_month, a.cohort_index, cs.cohort_size,
           COUNT(DISTINCT a.customer_id) * 1.0 / cs.cohort_size AS retention_rate
    FROM dbo.vw_cohort_activity a
    JOIN (SELECT cohort_month, COUNT(DISTINCT customer_id) AS cohort_size
          FROM dbo.vw_cohort_activity WHERE cohort_index = 0
          GROUP BY cohort_month) cs ON cs.cohort_month = a.cohort_month
    GROUP BY a.cohort_month, a.cohort_index, cs.cohort_size
)
SELECT cohort_month, cohort_size,
       [0],[1],[2],[3],[4],[5],[6],[7],[8],[9],[10],[11],[12]
FROM (SELECT cohort_month, cohort_size, cohort_index, retention_rate FROM long_tbl) s
PIVOT (MAX(retention_rate) FOR cohort_index IN
       ([0],[1],[2],[3],[4],[5],[6],[7],[8],[9],[10],[11],[12])) p
ORDER BY cohort_month;