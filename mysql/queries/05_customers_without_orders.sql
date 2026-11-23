USE food_delivery_db;

-- Query 5: Registered customers who have never placed an order.
SELECT c.customer_id, u.name, u.phone, u.created_at
FROM customer c
JOIN `user` u       ON u.user_id = c.user_id
LEFT JOIN `order` o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
