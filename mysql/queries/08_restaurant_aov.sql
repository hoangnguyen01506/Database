USE food_delivery_db;

-- Query 8: Restaurants with an average completed-order value above the platform average.
SELECT r.restaurant_id, u.name AS restaurant_name,
       ROUND(AVG(o.total_amount), 2) AS average_order_value
FROM restaurant r
JOIN `user` u  ON u.user_id = r.user_id
JOIN `order` o ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'COMPLETED'
GROUP BY r.restaurant_id, u.name
HAVING AVG(o.total_amount) > (
    SELECT AVG(total_amount)
    FROM `order`
    WHERE status = 'COMPLETED'
);
