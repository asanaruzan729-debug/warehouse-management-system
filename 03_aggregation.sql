-- WAREHOUSE MANAGEMENT SYSTEM
-- 03_AGGREGATION

-- 1. Қоймалардың жалпы саны
SELECT COUNT(*) AS total_warehouses
FROM warehouses;

-- 2. Тауарлардың жалпы саны
SELECT COUNT(*) AS total_products
FROM products;

-- 3. Әр қаладағы қоймалар саны
SELECT
    city,
    COUNT(*) AS warehouse_count
FROM warehouses
GROUP BY city;

-- 4. Әр қоймадағы тауарлардың жалпы саны
SELECT
    warehouse_id,
    SUM(quantity) AS total_quantity
FROM warehouse_stock
GROUP BY warehouse_id;

-- 5. Әр тауардың барлық қоймалардағы жалпы саны
SELECT
    product_id,
    SUM(quantity) AS total_quantity
FROM warehouse_stock
GROUP BY product_id;

-- 6. Қоймалардағы тауарлардың орташа саны
SELECT
    AVG(quantity) AS average_quantity
FROM warehouse_stock;

-- 7. Әр қоймадағы резервке алынған тауар саны
SELECT
    warehouse_id,
    SUM(reserved_quantity) AS total_reserved
FROM warehouse_stock
GROUP BY warehouse_id;