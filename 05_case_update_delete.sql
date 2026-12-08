-- WAREHOUSE MANAGEMENT SYSTEM
-- 05_CASE_UPDATE_DELETE

-- 1. Тауар санын жағдай бойынша бағалау
SELECT
    warehouse_id,
    product_id,
    quantity,
    CASE
        WHEN quantity = 0 THEN 'Тауар жоқ'
        WHEN quantity < 50 THEN 'Тауар аз'
        WHEN quantity <= 100 THEN 'Тауар жеткілікті'
        ELSE 'Тауар көп'
    END AS stock_status
FROM warehouse_stock;

-- 2. Қолжетімді тауар санын есептеу
SELECT
    warehouse_id,
    product_id,
    quantity,
    reserved_quantity,
    quantity - reserved_quantity AS available_quantity
FROM warehouse_stock;

-- 3. UPDATE операторының үлгісі
-- Тауар санын өзгерту үшін қолданылады.
-- Төмендегі кодты қажет болғанда ғана орында:

-- UPDATE warehouse_stock
-- SET quantity = quantity + 10
-- WHERE warehouse_id = 1 AND product_id = 1;

-- 4. DELETE операторының үлгісі
-- Кестеден жазбаны жою үшін қолданылады.
-- Төмендегі кодты қажет болғанда ғана орында:

-- DELETE FROM warehouse_stock
-- WHERE warehouse_id = 1 AND product_id = 1;