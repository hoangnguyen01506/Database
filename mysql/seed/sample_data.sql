USE food_delivery_db;

-- Append demo rows to an existing database; run as a database administrator.
-- Required order: schema, 5,000-row seed, indexes, triggers, and views.
-- This file creates new IDs and can be run again to add another demo order.
SET @demo_password = 'demo123';
SET @demo_suffix = REPLACE(UUID(), '-', '');
SET @demo_base_user_id = (SELECT COALESCE(MAX(user_id), 0) FROM `user`);
SET @demo_hub_id = (SELECT MIN(hub_id) FROM hub);

START TRANSACTION;

INSERT INTO `user` (user_id, name, phone, email, password, role, address) VALUES
(@demo_base_user_id + 1, 'Demo Customer', CONCAT('099', LPAD(@demo_base_user_id + 1, 8, '0')), CONCAT('demo.customer.', @demo_suffix, '@example.test'), @demo_password, 'Customer', '12 Demo Street, Binh Thanh, HCMC'),
(@demo_base_user_id + 2, 'Demo Restaurant', CONCAT('099', LPAD(@demo_base_user_id + 2, 8, '0')), CONCAT('demo.restaurant.', @demo_suffix, '@example.test'), @demo_password, 'Restaurant', '12 Demo Street, Binh Thanh, HCMC'),
(@demo_base_user_id + 3, 'Demo Driver', CONCAT('099', LPAD(@demo_base_user_id + 3, 8, '0')), CONCAT('demo.driver.', @demo_suffix, '@example.test'), @demo_password, 'Driver', '12 Demo Street, Binh Thanh, HCMC');

SET @demo_customer_user_id = @demo_base_user_id + 1;
SET @demo_restaurant_user_id = @demo_base_user_id + 2;
SET @demo_driver_user_id = @demo_base_user_id + 3;

INSERT INTO customer (user_id, loyalty_points, total_orders, preferred_payment)
VALUES (@demo_customer_user_id, 0, 0, 'MOMO');
SET @demo_customer_id = LAST_INSERT_ID();

INSERT INTO restaurant (
    user_id, restaurant_name, business_license, cuisine_type, opening_hours,
    commission_rate, hub_id, is_approved, is_open, min_order_amount
) VALUES (
    @demo_restaurant_user_id, 'Bếp Nhà Demo', CONCAT('DEMO-', @demo_suffix),
    'Vietnamese', '06:00 - 21:00', 15.00, @demo_hub_id, 1, 1, 30000.00
);
SET @demo_restaurant_id = LAST_INSERT_ID();

INSERT INTO driver (
    user_id, driver_license, vehicle_type, plate_number,
    current_location, status, hub_id
) VALUES (
    @demo_driver_user_id, CONCAT('DEMO-', @demo_suffix), 'Motorbike',
    CONCAT('DEMO-', RIGHT(@demo_suffix, 8)), '10.8012, 106.7114',
    'ONLINE', @demo_hub_id
);
SET @demo_driver_id = LAST_INSERT_ID();

INSERT INTO address (
    user_id, label, recipient_name, recipient_phone, address_line,
    ward, district, city, latitude, longitude, is_default
) VALUES (
    @demo_customer_user_id, 'Home', 'Demo Customer',
    CONCAT('099', LPAD(@demo_base_user_id + 1, 8, '0')),
    '12 Demo Street, Binh Thanh, HCMC', 'Ward 1', 'Binh Thanh',
    'HCMC', 10.8012000, 106.7114000, 1
);

INSERT INTO shift (driver_id, start_time, end_time, completed_orders, bonus_earned)
VALUES (@demo_driver_id, CURRENT_TIMESTAMP - INTERVAL 4 HOUR, NULL, 0, 0.00);

INSERT INTO menu_item (restaurant_id, name, description, price, category, is_available) VALUES
(@demo_restaurant_id, 'Grilled Pork Rice', 'Demo menu item', 45000.00, 'Main Dish', 1),
(@demo_restaurant_id, 'Iced Jasmine Tea', 'Demo beverage', 10000.00, 'Beverage', 1);

-- Set the authenticated actor used by the order validation and audit triggers.
SET @app_user_id = @demo_customer_user_id;

INSERT INTO `order` (
    customer_id, restaurant_id, total_amount, delivery_fee,
    payment_method, delivery_address_snapshot
) VALUES (
    @demo_customer_id, @demo_restaurant_id, 0.00, 15000.00, 'MOMO',
    '12 Demo Street, Binh Thanh, HCMC'
);
SET @demo_order_id = LAST_INSERT_ID();

INSERT INTO order_item (order_id, menu_item_id, quantity, price, item_name)
SELECT @demo_order_id, menu_item_id, 2, 0.00, ''
FROM menu_item
WHERE restaurant_id = @demo_restaurant_id AND name = 'Grilled Pork Rice'
LIMIT 1;

INSERT INTO order_item (order_id, menu_item_id, quantity, price, item_name)
SELECT @demo_order_id, menu_item_id, 1, 0.00, ''
FROM menu_item
WHERE restaurant_id = @demo_restaurant_id AND name = 'Iced Jasmine Tea'
LIMIT 1;

SET @app_user_id = @demo_restaurant_user_id;
UPDATE `order` SET status = 'CONFIRMED' WHERE order_id = @demo_order_id;
UPDATE `order` SET status = 'PREPARING' WHERE order_id = @demo_order_id;
UPDATE `order` SET status = 'READY' WHERE order_id = @demo_order_id;

SET @app_user_id = @demo_driver_user_id;
UPDATE `order` SET driver_id = @demo_driver_id WHERE order_id = @demo_order_id;
UPDATE `order` SET status = 'PICKED_UP' WHERE order_id = @demo_order_id;
UPDATE `order` SET status = 'DELIVERING' WHERE order_id = @demo_order_id;
UPDATE `order` SET status = 'COMPLETED' WHERE order_id = @demo_order_id;

INSERT INTO payment (
    order_id, amount, payment_method, status, provider,
    provider_transaction_id, transaction_date, paid_at, failure_reason
) VALUES
(
    @demo_order_id, 115000.00, 'MOMO', 'FAILED', 'DemoGateway',
    CONCAT('DEMO-FAILED-', @demo_suffix), CURRENT_TIMESTAMP - INTERVAL 1 MINUTE,
    NULL, 'Demo declined transaction; customer retried successfully'
),
(
    @demo_order_id, 115000.00, 'MOMO', 'SUCCESS', 'DemoGateway',
    CONCAT('DEMO-SUCCESS-', @demo_suffix), CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP, NULL
);

INSERT INTO review (order_id, reviewer_id, target_type, rating, comment) VALUES
(@demo_order_id, @demo_customer_user_id, 'Restaurant', 5, 'Demo restaurant review'),
(@demo_order_id, @demo_customer_user_id, 'Driver', 5, 'Demo driver review');

INSERT INTO notification (order_id, user_id, type, title, message, is_read) VALUES
(@demo_order_id, @demo_driver_user_id, 'ORDER', 'Delivery completed', 'The demo delivery is complete.', 0);

COMMIT;

SELECT @demo_order_id AS demo_order_id;
