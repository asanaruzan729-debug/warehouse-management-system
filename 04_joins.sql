-- WAREHOUSE MANAGEMENT SYSTEM
-- 04_JOINS

-- 1. Қоймалар және олардың қалалары
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city
FROM warehouses w
INNER JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name, w.city;

-- 2. Тауарлар және олардың санаттары
SELECT
    p.product_id,
    p.product_name,
    c.category_name
FROM products p
INNER JOIN categories c
    ON p.category_id = c.category_id;

-- 3. Жеткізушілер және олардың тапсырыстары
SELECT
    s.supplier_name,
    po.purchase_order_id,
    po.order_date,
    po.total_amount
FROM suppliers s
INNER JOIN purchase_orders po
    ON s.supplier_id = po.supplier_id;

-- 4. Қоймалардағы тауарлардың атауы мен саны
SELECT
    w.warehouse_name,
    p.product_name,
    ws.quantity,
    ws.reserved_quantity
FROM warehouse_stock ws
INNER JOIN warehouses w
    ON ws.warehouse_id = w.warehouse_id
INNER JOIN products p
    ON ws.product_id = p.product_id;

-- 5. Тапсырыстар және жеткізушілер
SELECT
    po.purchase_order_id,
    s.supplier_name,
    po.order_date,
    po.total_amount
FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id;

-- 6. Қызметкерлер және олар жұмыс істейтін қоймалар
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    w.warehouse_name
FROM employees e
INNER JOIN warehouses w
    ON e.warehouse_id = w.warehouse_id;