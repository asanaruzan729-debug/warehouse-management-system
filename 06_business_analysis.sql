-- WAREHOUSE MANAGEMENT SYSTEM
-- 06_BUSINESS_ANALYSIS

-- 1. Әр қоймадағы тауарлардың жалпы саны
SELECT
    w.warehouse_name,
    w.city,
    SUM(ws.quantity) AS total_products
FROM warehouses w
JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name, w.city
ORDER BY total_products DESC;


-- 2. Ең көп тауар сақталған қоймалар
SELECT
    w.warehouse_name,
    SUM(ws.quantity) AS total_quantity
FROM warehouses w
JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY total_quantity DESC
LIMIT 10;


-- 3. Әр жеткізушінің тапсырыстарының саны
SELECT
    s.supplier_name,
    COUNT(po.purchase_order_id) AS total_orders
FROM suppliers s
LEFT JOIN purchase_orders po
    ON s.supplier_id = po.supplier_id
GROUP BY s.supplier_id, s.supplier_name
ORDER BY total_orders DESC;


-- 4. Қоймалардағы қолжетімді тауар саны
SELECT
    w.warehouse_name,
    SUM(ws.quantity - ws.reserved_quantity)
        AS available_quantity
FROM warehouses w
JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY available_quantity DESC;


-- 5. Әр санаттағы тауарлар саны
SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p
    ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY total_products DESC;