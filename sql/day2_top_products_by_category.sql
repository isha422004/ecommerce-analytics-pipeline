WITH product_revenue AS (
  SELECT 
    p.category,
    p.name AS product_name,
    ROUND(SUM(oi.sale_price), 2) AS total_revenue,
    COUNT(oi.id) AS units_sold
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
    ON oi.product_id = p.id
  WHERE oi.status = 'Complete'
  GROUP BY 1, 2
),
ranked_products AS (
  SELECT 
    category,
    product_name,
    total_revenue,
    units_sold,
    DENSE_RANK() OVER (
      PARTITION BY category 
      ORDER BY total_revenue DESC
    ) AS category_rank
  FROM product_revenue
)
SELECT 
  category,
  category_rank,
  product_name,
  total_revenue,
  units_sold
FROM ranked_products
WHERE category_rank <= 3
ORDER BY category ASC, category_rank ASC
LIMIT 30;
