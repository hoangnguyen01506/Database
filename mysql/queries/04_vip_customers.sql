USE food_delivery_db;

-- Query 4: Customers whose lifetime spending exceeds the platform average.
SELECT c.customer_id, u.name,
       SUM(o.total_amount) AS lifetime_spending
FROM customer c
JOIN `user` u  ON u.user_id = c.user_id
JOIN `order` o ON o.customer_id = c.customer_id
WHERE o.status = 'COMPLETED'
GROUP BY c.customer_id, u.name
HAVING SUM(o.total_amount) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(total_amount) AS customer_total
        FROM `order`
        WHERE status = 'COMPLETED'
        GROUP BY customer_id
    ) AS customer_totals
)
ORDER BY lifetime_spending DESC;
