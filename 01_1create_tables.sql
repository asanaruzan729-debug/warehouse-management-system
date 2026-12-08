SELECT * FROM public.purchase_orders;
SELECT * FROM public.warehouses;

CREATE TABLE public.employees (
    employee_id SERIAL PRIMARY KEY,
    warehouse_id INT REFERENCES public.warehouses(warehouse_id),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(60) NOT NULL,
    phone VARCHAR(20),
    salary NUMERIC(12,2),
    hire_date DATE DEFAULT CURRENT_DATE,
    employee_status VARCHAR(20) DEFAULT 'Active'
);

--0--

CREATE TABLE public.purchase_orders (
    purchase_order_id SERIAL PRIMARY KEY,
    supplier_id INT NOT NULL
        REFERENCES public.suppliers(supplier_id),
    warehouse_id INT NOT NULL
        REFERENCES public.warehouses(warehouse_id),
    employee_id INT
        REFERENCES public.employees(employee_id),
    order_date DATE DEFAULT CURRENT_DATE,
    expected_date DATE,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount NUMERIC(14,2) DEFAULT 0
);

-1--
CREATE TABLE public.warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(200),
    phone VARCHAR(20),
    warehouse_type VARCHAR(30) DEFAULT 'Standard',
    created_at DATE DEFAULT CURRENT_DATE
);

-- 2. Warehouse locations
CREATE TABLE warehouse_locations (
    location_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    zone VARCHAR(30) NOT NULL,
    shelf_number VARCHAR(20) NOT NULL,
    capacity INT NOT NULL,
    location_status VARCHAR(20) DEFAULT 'Available'
);

-- 3. Categories
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    parent_category_id INT REFERENCES categories(category_id),
    created_at DATE DEFAULT CURRENT_DATE
);

-- 4. Suppliers
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    city VARCHAR(50),
    supplier_status VARCHAR(20) DEFAULT 'Active'
);

-- 5. Products
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    category_id INT REFERENCES categories(category_id),
    product_name VARCHAR(150) NOT NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    unit VARCHAR(20) DEFAULT 'piece',
    purchase_price NUMERIC(12,2) NOT NULL,
    selling_price NUMERIC(12,2) NOT NULL,
    minimum_stock INT DEFAULT 5,
    is_active BOOLEAN DEFAULT TRUE
);

-- 6. Employees
CREATE TABLE public.employees (
    employee_id SERIAL PRIMARY KEY,
    warehouse_id INT REFERENCES public.warehouses(warehouse_id),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(60) NOT NULL,
    phone VARCHAR(20),
    salary NUMERIC(12,2),
    hire_date DATE DEFAULT CURRENT_DATE,
    employee_status VARCHAR(20) DEFAULT 'Active'
);

-- 7. Purchase orders
CREATE TABLE public.purchase_orders (
    purchase_order_id SERIAL PRIMARY KEY,
    supplier_id INT NOT NULL
        REFERENCES public.suppliers(supplier_id),
    warehouse_id INT NOT NULL
        REFERENCES public.warehouses(warehouse_id),
    employee_id INT
        REFERENCES public.employees(employee_id),
    order_date DATE DEFAULT CURRENT_DATE,
    expected_date DATE,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount NUMERIC(14,2) DEFAULT 0
);
-- 8. Purchase order items
CREATE TABLE purchase_order_items (
    order_item_id SERIAL PRIMARY KEY,
    purchase_order_id INT NOT NULL
        REFERENCES purchase_orders(purchase_order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity INT NOT NULL,
    unit_price NUMERIC(12,2) NOT NULL,
    subtotal NUMERIC(14,2) NOT NULL
);

-- 9. Goods receipts
CREATE TABLE goods_receipts (
    receipt_id SERIAL PRIMARY KEY,
    purchase_order_id INT REFERENCES purchase_orders(purchase_order_id),
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    employee_id INT REFERENCES employees(employee_id),
    receipt_date DATE DEFAULT CURRENT_DATE,
    receipt_status VARCHAR(30) DEFAULT 'Received',
    document_number VARCHAR(50) UNIQUE
);

-- 10. Goods receipt items
CREATE TABLE goods_receipt_items (
    receipt_item_id SERIAL PRIMARY KEY,
    receipt_id INT NOT NULL REFERENCES goods_receipts(receipt_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    location_id INT REFERENCES warehouse_locations(location_id),
    quantity_received INT NOT NULL,
    damaged_quantity INT DEFAULT 0
);

-- 11. Warehouse stock
CREATE TABLE warehouse_stock (
    stock_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    location_id INT REFERENCES warehouse_locations(location_id),
    quantity INT DEFAULT 0,
    reserved_quantity INT DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (warehouse_id, product_id, location_id)
);

-- 12. Stock movements
CREATE TABLE stock_movements (
    movement_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    employee_id INT REFERENCES employees(employee_id),
    movement_type VARCHAR(30) NOT NULL,
    quantity INT NOT NULL,
    movement_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description TEXT
);

-- 13. Stock transfers
CREATE TABLE stock_transfers (
    transfer_id SERIAL PRIMARY KEY,
    source_warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    destination_warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    employee_id INT REFERENCES employees(employee_id),
    transfer_date DATE DEFAULT CURRENT_DATE,
    transfer_status VARCHAR(30) DEFAULT 'Pending',
    notes TEXT
);

-- 14. Stock transfer items
CREATE TABLE stock_transfer_items (
    transfer_item_id SERIAL PRIMARY KEY,
    transfer_id INT NOT NULL REFERENCES stock_transfers(transfer_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity INT NOT NULL,
    received_quantity INT DEFAULT 0,
    item_status VARCHAR(30) DEFAULT 'Pending'
);

-- 15. Inventory checks
CREATE TABLE inventory_checks (
    check_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    employee_id INT REFERENCES employees(employee_id),
    system_quantity INT NOT NULL,
    actual_quantity INT NOT NULL,
    difference INT,
    check_date DATE DEFAULT CURRENT_DATE,
    notes TEXT
);

SELECT * FROM inventory_checks;
SELECT * FROM purchase_orders;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

INSERT INTO warehouses
(warehouse_name, city, address, phone, warehouse_type)
VALUES
('Негізгі қойма', 'Шымкент', 'Тәуке хан көшесі, 25', '+77011234567', 'Main'),
('Орталық қойма', 'Алматы', 'Абай даңғылы, 45', '+77021234567', 'Standard'),
('Солтүстік қойма', 'Астана', 'Мәңгілік Ел көшесі, 18', '+77031234567', 'Standard'),
('Қосалқы қойма', 'Шымкент', 'Республика көшесі, 10', '+77041234567', 'Storage'),
('Батыс аймақ қоймасы', 'Ақтөбе', 'Әбілқайыр хан даңғылы, 32', '+77051234567', 'Regional'),
('Шығыс аймақ қоймасы', 'Өскемен', 'Қазақстан көшесі, 15', '+77061234567', 'Regional'),
('Оңтүстік қойма', 'Тараз', 'Төле би көшесі, 40', '+77071234567', 'Regional'),
('Батыс логистикалық орталығы', 'Атырау', 'Сәтпаев көшесі, 21', '+77081234567', 'Logistics'),
('Солтүстік логистикалық орталығы', 'Қостанай', 'Абай көшесі, 17', '+77091234567', 'Logistics'),
('Қарағанды қоймасы', 'Қарағанды', 'Бұқар жырау даңғылы, 55', '+77011234568', 'Regional'),
('Павлодар қоймасы', 'Павлодар', 'Естай көшесі, 28', '+77021234568', 'Regional'),
('Қызылорда қоймасы', 'Қызылорда', 'Жібек жолы көшесі, 12', '+77031234568', 'Regional'),
('Көкшетау қоймасы', 'Көкшетау', 'Абай көшесі, 19', '+77041234568', 'Regional'),
('Семей қоймасы', 'Семей', 'Шәкәрім көшесі, 30', '+77051234568', 'Regional'),
('Түркістан қоймасы', 'Түркістан', 'Бекзат Саттарханов көшесі, 8', '+77061234568', 'Regional'),
('Алматы-2 қоймасы', 'Алматы', 'Райымбек даңғылы, 120', '+77071230001', 'Regional'),
('Алматы-3 қоймасы', 'Алматы', 'Сүйінбай көшесі, 85', '+77071230002', 'Standard'),
('Астана-2 қоймасы', 'Астана', 'Қабанбай батыр даңғылы, 45', '+77071230003', 'Regional'),
('Шымкент-2 қоймасы', 'Шымкент', 'Бәйдібек би көшесі, 65', '+77071230004', 'Standard'),
('Ақтау қоймасы', 'Ақтау', '14-шағын аудан, 25', '+77071230005', 'Regional'),
('Жаңаөзен қоймасы', 'Жаңаөзен', 'Самал көшесі, 12', '+77071230006', 'Standard'),
('Атырау-2 қоймасы', 'Атырау', 'Азаттық даңғылы, 70', '+77071230007', 'Regional'),
('Ақтөбе-2 қоймасы', 'Ақтөбе', 'Мәңгілік Ел көшесі, 33', '+77071230008', 'Standard'),
('Қарағанды-2 қоймасы', 'Қарағанды', 'Ерубаев көшесі, 40', '+77071230009', 'Regional'),
('Павлодар-2 қоймасы', 'Павлодар', 'Лермонтов көшесі, 18', '+77071230010', 'Standard'),
('Тараз-2 қоймасы', 'Тараз', 'Жамбыл даңғылы, 55', '+77071230011', 'Regional'),
('Қызылорда-2 қоймасы', 'Қызылорда', 'Астана көшесі, 20', '+77071230012', 'Standard'),
('Өскемен-2 қоймасы', 'Өскемен', 'Независимость даңғылы, 90', '+77071230013', 'Regional'),
('Түркістан-2 қоймасы', 'Түркістан', 'Тәуке хан көшесі, 35', '+77071230014', 'Standard'),
('Көкшетау-2 қоймасы', 'Көкшетау', 'Әуезов көшесі, 16', '+77071230015', 'Regional');

SELECT
    warehouse_id,
    warehouse_name,
    city,
    address,
    phone,
    warehouse_type
FROM warehouses
ORDER BY warehouse_id;

SELECT COUNT(*) AS total_warehouses
FROM warehouses;

SELECT
    warehouse_name,
    city,
    COUNT(*) AS repeat_count
FROM warehouses
GROUP BY warehouse_name, city
HAVING COUNT(*) > 1
ORDER BY repeat_count DESC;
