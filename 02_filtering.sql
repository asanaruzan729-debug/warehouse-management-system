-- WAREHOUSE MANAGEMENT SYSTEM
-- 02_FILTERING

-- 1. Алматы қаласындағы қоймалар
SELECT *
FROM warehouses
WHERE city = 'Almaty';

-- 2. Белгілі бір қойма түріндегі қоймалар
SELECT *
FROM warehouses
WHERE warehouse_type = 'Standard';

-- 3. Қоймадағы саны 100-ден көп тауарлар
SELECT *
FROM warehouse_stock
WHERE quantity > 100;

-- 4. Қоймадағы саны 50-ден аз тауарлар
SELECT *
FROM warehouse_stock
WHERE quantity < 50;

-- 5. Атауы бойынша тауарларды іздеу
SELECT *
FROM products
WHERE product_name ILIKE '%computer%';

-- 6. Белгілі бір күннен кейінгі тапсырыстар
SELECT *
FROM purchase_orders
WHERE order_date >= DATE '2026-01-01';