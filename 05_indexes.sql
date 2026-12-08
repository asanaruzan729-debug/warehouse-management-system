-- WAREHOUSE MANAGEMENT SYSTEM
-- 05_INDEXES

-- 1. Қойма бойынша іздеуді жылдамдату
CREATE INDEX IF NOT EXISTS idx_warehouse_stock_warehouse_id
ON warehouse_stock (warehouse_id);

-- 2. Тауар бойынша іздеуді жылдамдату
CREATE INDEX IF NOT EXISTS idx_warehouse_stock_product_id
ON warehouse_stock (product_id);

-- 3. Жеткізуші бойынша тапсырыстарды іздеу
CREATE INDEX IF NOT EXISTS idx_purchase_orders_supplier_id
ON purchase_orders (supplier_id);

-- 4. Қойма қозғалыстарын іздеу
CREATE INDEX IF NOT EXISTS idx_stock_movements_warehouse_id
ON stock_movements (warehouse_id);