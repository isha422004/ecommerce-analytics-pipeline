WITH monthly_sales AS (
  SELECT 
    FORMAT_TIMESTAMP('%Y-%m', created_at) AS sales_month,
    ROUND(SUM(sale_price), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  WHERE status = 'Complete'
  GROUP BY 1
)
SELECT 
  sales_month,
  total_revenue,
  total_orders,
  LAG(total_revenue) OVER (ORDER BY sales_month) AS prev_month_revenue,
  ROUND(
    (total_revenue - LAG(total_revenue) OVER (ORDER BY sales_month)) 
    / LAG(total_revenue) OVER (ORDER BY sales_month) * 100, 2
  ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month DESC
LIMIT 12;
