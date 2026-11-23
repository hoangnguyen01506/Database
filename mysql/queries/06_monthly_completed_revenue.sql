USE food_delivery_db;

-- Query 6: Monthly completed-order count and revenue.
SELECT DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
       COUNT(*) AS completed_orders,
       SUM(total_amount) AS revenue
FROM `order`
WHERE status = 'COMPLETED'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;
