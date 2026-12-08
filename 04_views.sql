-- WAREHOUSE MANAGEMENT SYSTEM
-- 04_VIEWS

-- 1. Қоймалар бойынша жалпы ақпарат
CREATE OR REPLACE VIEW warehouse_summary AS
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    COUNT(ws.product_id) AS product_types,
    COALESCE(SUM(ws.quantity), 0) AS total_products,
    COALESCE(SUM(ws.reserved_quantity), 0) AS reserved_products,
    COALESCE(
        SUM(ws.quantity - ws.reserved_quantity), 0
    ) AS available_products
FROM warehouses w
LEFT JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.city;


-- 2. Жеткізушілердің тапсырыстары бойынша ақпарат
CREATE OR REPLACE VIEW supplier_orders_summary AS
SELECT
    s.supplier_id,
    s.supplier_name,
    s.city,
    COUNT(po.purchase_order_id) AS total_orders,
    COALESCE(SUM(po.total_amount), 0) AS total_amount,
    COALESCE(AVG(po.total_amount), 0) AS average_amount
FROM suppliers s
LEFT JOIN purchase_orders po
    ON s.supplier_id = po.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name,
    s.city;