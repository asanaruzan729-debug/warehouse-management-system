-- WAREHOUSE MANAGEMENT SYSTEM
-- 08_TRIGGERS

-- Тауар саны өзгерген кезде өзгерістерді тіркеу

CREATE TABLE IF NOT EXISTS stock_change_log (
    log_id SERIAL PRIMARY KEY,
    warehouse_id INTEGER,
    product_id INTEGER,
    old_quantity INTEGER,
    new_quantity INTEGER,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger функциясы
CREATE OR REPLACE FUNCTION log_stock_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.quantity IS DISTINCT FROM NEW.quantity THEN
        INSERT INTO stock_change_log (
            warehouse_id,
            product_id,
            old_quantity,
            new_quantity
        )
        VALUES (
            NEW.warehouse_id,
            NEW.product_id,
            OLD.quantity,
            NEW.quantity
        );
    END IF;

    RETURN NEW;
END;
$$;

-- Trigger құру
DROP TRIGGER IF EXISTS trg_stock_changes ON warehouse_stock;

CREATE TRIGGER trg_stock_changes
AFTER UPDATE OF quantity ON warehouse_stock
FOR EACH ROW
EXECUTE FUNCTION log_stock_changes();