USE food_delivery_db;

-- Query 2: Completed orders and gross revenue by restaurant.
SELECT r.restaurant_id, u.name AS restaurant_name,
       COUNT(o.order_id) AS completed_orders,
       SUM(o.total_amount) AS completed_revenue
FROM restaurant r
JOIN `user` u  ON u.user_id = r.user_id
JOIN `order` o ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'COMPLETED'
GROUP BY r.restaurant_id, u.name
ORDER BY completed_revenue DESC;
