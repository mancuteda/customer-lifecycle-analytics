--Quy ước chung
USE EcommerceDB;
GO
CREATE OR ALTER VIEW dbo.vw_valid_orders AS
SELECT order_id, customer_id, order_date, total_amount
FROM   dbo.Orders
WHERE  order_status IN ('Completed', 'Shipped', 'Processing');
GO


DECLARE @ref_date DATE = DATEADD(DAY, 1, (SELECT MAX(order_date) FROM dbo.vw_valid_orders));

WITH base AS (
    SELECT customer_id,
           DATEDIFF(DAY, MAX(order_date), @ref_date) AS recency,
           COUNT(DISTINCT order_id)                  AS frequency,
           SUM(total_amount)                         AS monetary
    FROM   dbo.vw_valid_orders
    GROUP  BY customer_id
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency   DESC, customer_id)             AS r_score,
           NTILE(5) OVER (ORDER BY frequency ASC, monetary ASC, customer_id) AS f_score,
           NTILE(5) OVER (ORDER BY monetary  ASC, customer_id)              AS m_score
    FROM base
)
SELECT customer_id, recency, frequency, monetary,
       r_score, f_score, m_score,
       CONCAT(r_score, f_score, m_score) AS rfm_score,
       CASE
           WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
           WHEN r_score >= 3 AND f_score >= 4                  THEN 'Loyal Customers'
           WHEN r_score >= 4 AND f_score >= 2                  THEN 'Potential Loyalists'
           WHEN r_score >= 4                                   THEN 'New Customers'
           WHEN r_score  = 3                                   THEN 'Need Attention'
           WHEN f_score >= 3                                   THEN 'At Risk'
           ELSE                                                     'Hibernating'
       END AS segment
FROM scored
ORDER BY monetary DESC;