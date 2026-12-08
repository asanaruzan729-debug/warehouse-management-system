# Warehouse Management System

## Жоба туралы

**Warehouse Management System** — қоймадағы тауарларды, қорларды, жеткізушілерді, қызметкерлерді және тауар қозғалысын басқаруға арналған деректер базасы жобасы.

Жобаның негізгі мақсаты — қойма жұмысын жүйелеу, тауарлардың санын бақылау және қоймалар арасындағы тауар қозғалысын басқару.

## Қолданылған технологиялар

- PostgreSQL
- SQL
- pgAdmin 4
- Git және GitHub

## Негізгі мүмкіндіктері

- Қоймалар туралы ақпаратты сақтау
- Тауарлар мен санаттарды басқару
- Жеткізушілер туралы мәліметтерді сақтау
- Қызметкерлерді есепке алу
- Тауар қорын бақылау
- Тауарларды қабылдау және жөнелту
- Қоймалар арасында тауар тасымалдау
- Қоймадағы тауар санын тексеру
- SQL сұраныстары арқылы есептер алу

## Деректер базасының құрылымы

Жоба деректер базасында келесі негізгі кестелер қолданылады:

- warehouses
- warehouse_locations
- categories
- suppliers
- products
- employees
- purchase_orders
- purchase_order_items
- goods_receipts
- goods_receipt_items
- warehouse_stock
- stock_movements
- stock_transfers
- stock_transfer_items
- inventory_checks
- stock_change_log

## SQL мүмкіндіктері

Жобада келесі SQL құралдары пайдаланылды:

- SELECT, WHERE, ORDER BY
- GROUP BY және агрегаттық функциялар
- JOIN сұраныстары
- CASE операторы
- VIEW — көріністер
- INDEX — индекстер
- FUNCTION — функциялар
- PROCEDURE — сақталатын процедуралар
- TRIGGER — триггерлер
- ROLE және GRANT — пайдаланушы құқықтарын басқару

## Жоба папкалары

```text
warehouse-management-system/
│
├── database/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   ├── 03_constraints.sql
│   ├── 04_views.sql
│   ├── 05_indexes.sql
│   ├── 06_functions.sql
│   ├── 07_procedures.sql
│   └── 08_triggers.sql
│
├── docs/
├── presentation/
├── queries/
│   ├── 01_basic_queries.sql
│   ├── 02_filtering.sql
│   ├── 03_aggregation.sql
│   ├── 04_joins.sql
│   ├── 05_case_update_delete.sql
│   └── 06_business_analysis.sql
│
├── results/
└── README.md
```

## Орындау ортасы

Жоба PostgreSQL деректер базасын басқару жүйесінде жасалды. Деректер базасымен жұмыс істеу үшін pgAdmin 4 қолданылды.

## Қорытынды

Бұл жоба қойма логистикасын басқаруға арналған деректер базасын құруға және SQL тілінің негізгі әрі кеңейтілген мүмкіндіктерін тәжірибе жүзінде қолдануға мүмкіндік береді.