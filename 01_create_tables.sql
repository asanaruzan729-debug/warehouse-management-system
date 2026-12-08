-- WAREHOUSE MANAGEMENT SYSTEM
-- 01_CREATE_TABLES

CREATE TABLE warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(200),
    phone VARCHAR(20),
    warehouse_type VARCHAR(30) DEFAULT 'Standard',
    created_at DATE DEFAULT CURRENT_DATE
);