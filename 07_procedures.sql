-- WAREHOUSE MANAGEMENT SYSTEM
-- 07_PROCEDURES

-- Қоймалар арасында тауар тасымалдау процедурасы

CREATE OR REPLACE PROCEDURE transfer_stock(
    p_source_id INTEGER,
    p_destination_id INTEGER,
    p_product_id INTEGER,
    p_quantity INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_source_quantity INTEGER;
BEGIN
    IF p_quantity <= 0 THEN
        RAISE EXCEPTION 'Тауар саны нөлден үлкен болуы керек';
    END IF;

    IF p_source_id = p_destination_id THEN
        RAISE EXCEPTION 'Қоймалар бірдей болмауы керек';
    END IF;

    SELECT quantity
    INTO v_source_quantity
    FROM warehouse_stock
    WHERE warehouse_id = p_source_id
      AND product_id = p_product_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Бастапқы қоймада тауар табылмады';
    END IF;

    IF v_source_quantity < p_quantity THEN
        RAISE EXCEPTION 'Тауар жеткіліксіз';
    END IF;

    PERFORM 1
    FROM warehouse_stock
    WHERE warehouse_id = p_destination_id
      AND product_id = p_product_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Қабылдаушы қоймада тауар жазбасы жоқ';
    END IF;

    UPDATE warehouse_stock
    SET quantity = quantity - p_quantity
    WHERE warehouse_id = p_source_id
      AND product_id = p_product_id;

    UPDATE warehouse_stock
    SET quantity = quantity + p_quantity
    WHERE warehouse_id = p_destination_id
      AND product_id = p_product_id;
END;
$$;