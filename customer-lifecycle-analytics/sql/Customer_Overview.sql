--Quy ước chung
USE EcommerceDB;
GO
CREATE OR ALTER VIEW dbo.vw_valid_orders AS
SELECT order_id, customer_id, order_date, total_amount
FROM   dbo.Orders
WHERE  order_status IN ('Completed', 'Shipped', 'Processing');
GO


--Overview 
SELECT
    COUNT(DISTINCT customer_id)                                              AS total_customers,
    COUNT(DISTINCT order_id)                                                 AS total_orders,
    SUM(total_amount)                                                        AS total_revenue,
    SUM(total_amount) * 1.0 / COUNT(DISTINCT order_id)                       AS aov,
    COUNT(DISTINCT order_id) * 1.0 / COUNT(DISTINCT customer_id)             AS purchase_frequency,
    SUM(total_amount) * 1.0 / COUNT(DISTINCT customer_id)                    AS revenue_per_customer
FROM dbo.vw_valid_orders;


-- Monthly Performance
SELECT
    DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)       AS order_month,
    SUM(total_amount)                                           AS monthly_revenue,
    COUNT(DISTINCT order_id)                                    AS monthly_orders,
    COUNT(DISTINCT customer_id)                                 AS monthly_active_customers,
    SUM(total_amount) * 1.0 / COUNT(DISTINCT order_id)          AS monthly_aov
FROM dbo.vw_valid_orders
GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
ORDER BY order_month;