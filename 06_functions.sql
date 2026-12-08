-- WAREHOUSE MANAGEMENT SYSTEM
-- 06_FUNCTIONS

-- 1. Қоймадағы қолжетімді тауар санын есептеу
CREATE OR REPLACE FUNCTION get_available_stock(
    p_warehouse_id INTEGER,
    p_product_id INTEGER
)
RETURNS INTEGER
LANGUAGE SQL
AS $$
    SELECT quantity - reserved_quantity
    FROM warehouse_stock
    WHERE warehouse_id = p_warehouse_id
      AND product_id = p_product_id;
$$;


-- 2. Барлық қоймалардағы тауар санын есептеу
CREATE OR REPLACE FUNCTION get_total_stock(
    p_product_id INTEGER
)
RETURNS BIGINT
LANGUAGE SQL
AS $$
    SELECT COALESCE(SUM(quantity), 0)
    FROM warehouse_stock
    WHERE product_id = p_product_id;
$$;


-- 3. Тапсырыстың жалпы сомасын алу
CREATE OR REPLACE FUNCTION get_order_total(
    p_order_id INTEGER
)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT total_amount
    FROM purchase_orders
    WHERE purchase_order_id = p_order_id;
$$;