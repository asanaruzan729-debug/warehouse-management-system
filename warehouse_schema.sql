--
-- PostgreSQL database dump
--

\restrict LQBLeEZm3Th8OYumT5ZRd8kppexEDC95MjLhlHzwErHJRcz8bZnZkUVhZJFeODb

-- Dumped from database version 15.19
-- Dumped by pg_dump version 15.19

-- Started on 2026-12-07 23:34:51

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 252 (class 1255 OID 17036)
-- Name: check_stock_difference(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_stock_difference(p_warehouse_id integer, p_product_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    stock_difference INTEGER;
BEGIN
    SELECT COALESCE(quantity - reserved_quantity, 0)
    INTO stock_difference
    FROM warehouse_stock
    WHERE warehouse_id = p_warehouse_id
      AND product_id = p_product_id;

    RETURN COALESCE(stock_difference, 0);
END;
$$;


ALTER FUNCTION public.check_stock_difference(p_warehouse_id integer, p_product_id integer) OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 17033)
-- Name: get_available_stock(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_available_stock(p_warehouse_id integer, p_product_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    available_qty INTEGER;
BEGIN
    SELECT COALESCE(quantity - reserved_quantity, 0)
    INTO available_qty
    FROM warehouse_stock
    WHERE warehouse_id = p_warehouse_id
      AND product_id = p_product_id;

    RETURN COALESCE(available_qty, 0);
END;
$$;


ALTER FUNCTION public.get_available_stock(p_warehouse_id integer, p_product_id integer) OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 17035)
-- Name: get_order_total(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_order_total(p_order_id integer) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
DECLARE
    order_total NUMERIC;
BEGIN
    SELECT COALESCE(total_amount, 0)
    INTO order_total
    FROM purchase_orders
    WHERE purchase_order_id = p_order_id;

    RETURN COALESCE(order_total, 0);
END;
$$;


ALTER FUNCTION public.get_order_total(p_order_id integer) OWNER TO postgres;

--
-- TOC entry 250 (class 1255 OID 17034)
-- Name: get_total_stock(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_total_stock(p_product_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    total_qty INTEGER;
BEGIN
    SELECT COALESCE(SUM(quantity), 0)
    INTO total_qty
    FROM warehouse_stock
    WHERE product_id = p_product_id;

    RETURN total_qty;
END;
$$;


ALTER FUNCTION public.get_total_stock(p_product_id integer) OWNER TO postgres;

--
-- TOC entry 253 (class 1255 OID 17045)
-- Name: log_stock_changes(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_stock_changes() RETURNS trigger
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


ALTER FUNCTION public.log_stock_changes() OWNER TO postgres;

--
-- TOC entry 265 (class 1255 OID 17374)
-- Name: transfer_stock(integer, integer, integer, integer); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.transfer_stock(IN p_source_id integer, IN p_destination_id integer, IN p_product_id integer, IN p_quantity integer)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_source_quantity INTEGER;
BEGIN
    IF p_quantity <= 0 THEN
        RAISE EXCEPTION 'Тауар саны нөлден үлкен болуы керек';
    END IF;

    IF p_source_id = p_destination_id THEN
        RAISE EXCEPTION 'Бастапқы және қабылдаушы қойма бірдей болмауы керек';
    END IF;

    SELECT quantity
    INTO v_source_quantity
    FROM warehouse_stock
    WHERE warehouse_id = p_source_id
      AND product_id = p_product_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Бастапқы қоймада бұл тауар табылмады';
    END IF;

    IF v_source_quantity < p_quantity THEN
        RAISE EXCEPTION 'Қоймада тауар жеткіліксіз';
    END IF;

    PERFORM 1
    FROM warehouse_stock
    WHERE warehouse_id = p_destination_id
      AND product_id = p_product_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Қабылдаушы қоймада тауар жазбасы табылмады';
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


ALTER PROCEDURE public.transfer_stock(IN p_source_id integer, IN p_destination_id integer, IN p_product_id integer, IN p_quantity integer) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 215 (class 1259 OID 16612)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    category_name character varying(100) NOT NULL,
    description text,
    parent_category_id integer,
    created_at date DEFAULT CURRENT_DATE
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 214 (class 1259 OID 16611)
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categories_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.categories_category_id_seq OWNER TO postgres;

--
-- TOC entry 3534 (class 0 OID 0)
-- Dependencies: 214
-- Name: categories_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categories_category_id_seq OWNED BY public.categories.category_id;


--
-- TOC entry 225 (class 1259 OID 16782)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id integer NOT NULL,
    warehouse_id integer,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    "position" character varying(60) NOT NULL,
    phone character varying(20),
    salary numeric(12,2),
    hire_date date DEFAULT CURRENT_DATE,
    employee_status character varying(20) DEFAULT 'Active'::character varying
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16781)
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employees_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employees_employee_id_seq OWNER TO postgres;

--
-- TOC entry 3536 (class 0 OID 0)
-- Dependencies: 224
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employees_employee_id_seq OWNED BY public.employees.employee_id;


--
-- TOC entry 235 (class 1259 OID 16889)
-- Name: goods_receipt_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goods_receipt_items (
    receipt_item_id integer NOT NULL,
    receipt_id integer NOT NULL,
    product_id integer NOT NULL,
    location_id integer,
    quantity_received integer NOT NULL,
    damaged_quantity integer DEFAULT 0
);


ALTER TABLE public.goods_receipt_items OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16888)
-- Name: goods_receipt_items_receipt_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.goods_receipt_items_receipt_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.goods_receipt_items_receipt_item_id_seq OWNER TO postgres;

--
-- TOC entry 3538 (class 0 OID 0)
-- Dependencies: 234
-- Name: goods_receipt_items_receipt_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.goods_receipt_items_receipt_item_id_seq OWNED BY public.goods_receipt_items.receipt_item_id;


--
-- TOC entry 233 (class 1259 OID 16863)
-- Name: goods_receipts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goods_receipts (
    receipt_id integer NOT NULL,
    purchase_order_id integer,
    warehouse_id integer NOT NULL,
    employee_id integer,
    receipt_date date DEFAULT CURRENT_DATE,
    receipt_status character varying(30) DEFAULT 'Received'::character varying,
    document_number character varying(50)
);


ALTER TABLE public.goods_receipts OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16862)
-- Name: goods_receipts_receipt_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.goods_receipts_receipt_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.goods_receipts_receipt_id_seq OWNER TO postgres;

--
-- TOC entry 3540 (class 0 OID 0)
-- Dependencies: 232
-- Name: goods_receipts_receipt_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.goods_receipts_receipt_id_seq OWNED BY public.goods_receipts.receipt_id;


--
-- TOC entry 227 (class 1259 OID 16796)
-- Name: inventory_checks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory_checks (
    check_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    product_id integer NOT NULL,
    employee_id integer,
    system_quantity integer NOT NULL,
    actual_quantity integer NOT NULL,
    difference integer,
    check_date date DEFAULT CURRENT_DATE,
    notes text
);


ALTER TABLE public.inventory_checks OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16795)
-- Name: inventory_checks_check_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inventory_checks_check_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.inventory_checks_check_id_seq OWNER TO postgres;

--
-- TOC entry 3542 (class 0 OID 0)
-- Dependencies: 226
-- Name: inventory_checks_check_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inventory_checks_check_id_seq OWNED BY public.inventory_checks.check_id;


--
-- TOC entry 219 (class 1259 OID 16637)
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    product_id integer NOT NULL,
    category_id integer,
    product_name character varying(150) NOT NULL,
    sku character varying(50) NOT NULL,
    unit character varying(20) DEFAULT 'piece'::character varying,
    purchase_price numeric(12,2) NOT NULL,
    selling_price numeric(12,2) NOT NULL,
    minimum_stock integer DEFAULT 5,
    is_active boolean DEFAULT true
);


ALTER TABLE public.products OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 16636)
-- Name: products_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.products_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.products_product_id_seq OWNER TO postgres;

--
-- TOC entry 3544 (class 0 OID 0)
-- Dependencies: 218
-- Name: products_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.products_product_id_seq OWNED BY public.products.product_id;


--
-- TOC entry 231 (class 1259 OID 16846)
-- Name: purchase_order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_order_items (
    order_item_id integer NOT NULL,
    purchase_order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    subtotal numeric(14,2) NOT NULL
);


ALTER TABLE public.purchase_order_items OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16845)
-- Name: purchase_order_items_order_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchase_order_items_order_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.purchase_order_items_order_item_id_seq OWNER TO postgres;

--
-- TOC entry 3546 (class 0 OID 0)
-- Dependencies: 230
-- Name: purchase_order_items_order_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchase_order_items_order_item_id_seq OWNED BY public.purchase_order_items.order_item_id;


--
-- TOC entry 229 (class 1259 OID 16821)
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_orders (
    purchase_order_id integer NOT NULL,
    supplier_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    employee_id integer,
    order_date date DEFAULT CURRENT_DATE,
    expected_date date,
    order_status character varying(30) DEFAULT 'Pending'::character varying,
    total_amount numeric(14,2) DEFAULT 0
);


ALTER TABLE public.purchase_orders OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16820)
-- Name: purchase_orders_purchase_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchase_orders_purchase_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.purchase_orders_purchase_order_id_seq OWNER TO postgres;

--
-- TOC entry 3548 (class 0 OID 0)
-- Dependencies: 228
-- Name: purchase_orders_purchase_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchase_orders_purchase_order_id_seq OWNED BY public.purchase_orders.purchase_order_id;


--
-- TOC entry 248 (class 1259 OID 17038)
-- Name: stock_change_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_change_log (
    log_id integer NOT NULL,
    warehouse_id integer,
    product_id integer,
    old_quantity integer,
    new_quantity integer,
    changed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.stock_change_log OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 17037)
-- Name: stock_change_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_change_log_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.stock_change_log_log_id_seq OWNER TO postgres;

--
-- TOC entry 3550 (class 0 OID 0)
-- Dependencies: 247
-- Name: stock_change_log_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_change_log_log_id_seq OWNED BY public.stock_change_log.log_id;


--
-- TOC entry 239 (class 1259 OID 16939)
-- Name: stock_movements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_movements (
    movement_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    product_id integer NOT NULL,
    employee_id integer,
    movement_type character varying(30) NOT NULL,
    quantity integer NOT NULL,
    movement_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    description text
);


ALTER TABLE public.stock_movements OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16938)
-- Name: stock_movements_movement_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_movements_movement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.stock_movements_movement_id_seq OWNER TO postgres;

--
-- TOC entry 3552 (class 0 OID 0)
-- Dependencies: 238
-- Name: stock_movements_movement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_movements_movement_id_seq OWNED BY public.stock_movements.movement_id;


--
-- TOC entry 243 (class 1259 OID 16990)
-- Name: stock_transfer_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_transfer_items (
    transfer_item_id integer NOT NULL,
    transfer_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    received_quantity integer DEFAULT 0,
    item_status character varying(30) DEFAULT 'Pending'::character varying
);


ALTER TABLE public.stock_transfer_items OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16989)
-- Name: stock_transfer_items_transfer_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_transfer_items_transfer_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.stock_transfer_items_transfer_item_id_seq OWNER TO postgres;

--
-- TOC entry 3554 (class 0 OID 0)
-- Dependencies: 242
-- Name: stock_transfer_items_transfer_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_transfer_items_transfer_item_id_seq OWNED BY public.stock_transfer_items.transfer_item_id;


--
-- TOC entry 241 (class 1259 OID 16964)
-- Name: stock_transfers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_transfers (
    transfer_id integer NOT NULL,
    source_warehouse_id integer NOT NULL,
    destination_warehouse_id integer NOT NULL,
    employee_id integer,
    transfer_date date DEFAULT CURRENT_DATE,
    transfer_status character varying(30) DEFAULT 'Pending'::character varying,
    notes text
);


ALTER TABLE public.stock_transfers OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16963)
-- Name: stock_transfers_transfer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_transfers_transfer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.stock_transfers_transfer_id_seq OWNER TO postgres;

--
-- TOC entry 3556 (class 0 OID 0)
-- Dependencies: 240
-- Name: stock_transfers_transfer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_transfers_transfer_id_seq OWNED BY public.stock_transfers.transfer_id;


--
-- TOC entry 217 (class 1259 OID 16629)
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    supplier_name character varying(150) NOT NULL,
    contact_person character varying(100),
    phone character varying(20),
    email character varying(100),
    city character varying(50),
    supplier_status character varying(20) DEFAULT 'Active'::character varying
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 17019)
-- Name: supplier_orders_summary; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.supplier_orders_summary AS
 SELECT s.supplier_id,
    s.supplier_name,
    s.city,
    count(po.purchase_order_id) AS total_orders,
    COALESCE(sum(po.total_amount), (0)::numeric) AS total_amount,
    COALESCE(avg(po.total_amount), (0)::numeric) AS average_amount
   FROM (public.suppliers s
     LEFT JOIN public.purchase_orders po ON ((s.supplier_id = po.supplier_id)))
  GROUP BY s.supplier_id, s.supplier_name, s.city;


ALTER TABLE public.supplier_orders_summary OWNER TO postgres;

--
-- TOC entry 216 (class 1259 OID 16628)
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.suppliers_supplier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.suppliers_supplier_id_seq OWNER TO postgres;

--
-- TOC entry 3559 (class 0 OID 0)
-- Dependencies: 216
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.suppliers_supplier_id_seq OWNED BY public.suppliers.supplier_id;


--
-- TOC entry 223 (class 1259 OID 16702)
-- Name: warehouse_locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.warehouse_locations (
    location_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    zone character varying(30) NOT NULL,
    shelf_number character varying(20) NOT NULL,
    capacity integer NOT NULL,
    location_status character varying(20) DEFAULT 'Available'::character varying
);


ALTER TABLE public.warehouse_locations OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16701)
-- Name: warehouse_locations_location_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.warehouse_locations_location_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.warehouse_locations_location_id_seq OWNER TO postgres;

--
-- TOC entry 3561 (class 0 OID 0)
-- Dependencies: 222
-- Name: warehouse_locations_location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.warehouse_locations_location_id_seq OWNED BY public.warehouse_locations.location_id;


--
-- TOC entry 221 (class 1259 OID 16693)
-- Name: warehouses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.warehouses (
    warehouse_id integer NOT NULL,
    warehouse_name character varying(100) NOT NULL,
    city character varying(50) NOT NULL,
    address character varying(200),
    phone character varying(20),
    warehouse_type character varying(30) DEFAULT 'Standard'::character varying,
    created_at date DEFAULT CURRENT_DATE
);


ALTER TABLE public.warehouses OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 17024)
-- Name: warehouse_movement_summary; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.warehouse_movement_summary AS
 SELECT w.warehouse_id,
    w.warehouse_name,
    count(sm.movement_id) AS total_movements,
    count(*) FILTER (WHERE ((sm.movement_type)::text = 'IN'::text)) AS incoming_movements,
    count(*) FILTER (WHERE ((sm.movement_type)::text = 'OUT'::text)) AS outgoing_movements,
    count(*) FILTER (WHERE ((sm.movement_type)::text = 'TRANSFER'::text)) AS transfer_movements,
    COALESCE(sum(sm.quantity), (0)::bigint) AS total_quantity
   FROM (public.warehouses w
     LEFT JOIN public.stock_movements sm ON ((w.warehouse_id = sm.warehouse_id)))
  GROUP BY w.warehouse_id, w.warehouse_name;


ALTER TABLE public.warehouse_movement_summary OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16912)
-- Name: warehouse_stock; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.warehouse_stock (
    stock_id integer NOT NULL,
    warehouse_id integer NOT NULL,
    product_id integer NOT NULL,
    location_id integer,
    quantity integer DEFAULT 0,
    reserved_quantity integer DEFAULT 0,
    last_updated timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.warehouse_stock OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 16911)
-- Name: warehouse_stock_stock_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.warehouse_stock_stock_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.warehouse_stock_stock_id_seq OWNER TO postgres;

--
-- TOC entry 3566 (class 0 OID 0)
-- Dependencies: 236
-- Name: warehouse_stock_stock_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.warehouse_stock_stock_id_seq OWNED BY public.warehouse_stock.stock_id;


--
-- TOC entry 244 (class 1259 OID 17014)
-- Name: warehouse_summary; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.warehouse_summary AS
 SELECT w.warehouse_id,
    w.warehouse_name,
    w.city,
    count(ws.product_id) AS product_types,
    COALESCE(sum(ws.quantity), (0)::bigint) AS total_products,
    COALESCE(sum(ws.reserved_quantity), (0)::bigint) AS reserved_products,
    COALESCE(sum((ws.quantity - ws.reserved_quantity)), (0)::bigint) AS available_products
   FROM (public.warehouses w
     LEFT JOIN public.warehouse_stock ws ON ((w.warehouse_id = ws.warehouse_id)))
  GROUP BY w.warehouse_id, w.warehouse_name, w.city;


ALTER TABLE public.warehouse_summary OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16692)
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.warehouses_warehouse_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.warehouses_warehouse_id_seq OWNER TO postgres;

--
-- TOC entry 3568 (class 0 OID 0)
-- Dependencies: 220
-- Name: warehouses_warehouse_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.warehouses_warehouse_id_seq OWNED BY public.warehouses.warehouse_id;


--
-- TOC entry 3266 (class 2604 OID 16615)
-- Name: categories category_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories ALTER COLUMN category_id SET DEFAULT nextval('public.categories_category_id_seq'::regclass);


--
-- TOC entry 3279 (class 2604 OID 16785)
-- Name: employees employee_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees ALTER COLUMN employee_id SET DEFAULT nextval('public.employees_employee_id_seq'::regclass);


--
-- TOC entry 3292 (class 2604 OID 16892)
-- Name: goods_receipt_items receipt_item_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items ALTER COLUMN receipt_item_id SET DEFAULT nextval('public.goods_receipt_items_receipt_item_id_seq'::regclass);


--
-- TOC entry 3289 (class 2604 OID 16866)
-- Name: goods_receipts receipt_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts ALTER COLUMN receipt_id SET DEFAULT nextval('public.goods_receipts_receipt_id_seq'::regclass);


--
-- TOC entry 3282 (class 2604 OID 16799)
-- Name: inventory_checks check_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_checks ALTER COLUMN check_id SET DEFAULT nextval('public.inventory_checks_check_id_seq'::regclass);


--
-- TOC entry 3270 (class 2604 OID 16640)
-- Name: products product_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products ALTER COLUMN product_id SET DEFAULT nextval('public.products_product_id_seq'::regclass);


--
-- TOC entry 3288 (class 2604 OID 16849)
-- Name: purchase_order_items order_item_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items ALTER COLUMN order_item_id SET DEFAULT nextval('public.purchase_order_items_order_item_id_seq'::regclass);


--
-- TOC entry 3284 (class 2604 OID 16824)
-- Name: purchase_orders purchase_order_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders ALTER COLUMN purchase_order_id SET DEFAULT nextval('public.purchase_orders_purchase_order_id_seq'::regclass);


--
-- TOC entry 3306 (class 2604 OID 17041)
-- Name: stock_change_log log_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_change_log ALTER COLUMN log_id SET DEFAULT nextval('public.stock_change_log_log_id_seq'::regclass);


--
-- TOC entry 3298 (class 2604 OID 16942)
-- Name: stock_movements movement_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements ALTER COLUMN movement_id SET DEFAULT nextval('public.stock_movements_movement_id_seq'::regclass);


--
-- TOC entry 3303 (class 2604 OID 16993)
-- Name: stock_transfer_items transfer_item_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfer_items ALTER COLUMN transfer_item_id SET DEFAULT nextval('public.stock_transfer_items_transfer_item_id_seq'::regclass);


--
-- TOC entry 3300 (class 2604 OID 16967)
-- Name: stock_transfers transfer_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfers ALTER COLUMN transfer_id SET DEFAULT nextval('public.stock_transfers_transfer_id_seq'::regclass);


--
-- TOC entry 3268 (class 2604 OID 16632)
-- Name: suppliers supplier_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN supplier_id SET DEFAULT nextval('public.suppliers_supplier_id_seq'::regclass);


--
-- TOC entry 3277 (class 2604 OID 16705)
-- Name: warehouse_locations location_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_locations ALTER COLUMN location_id SET DEFAULT nextval('public.warehouse_locations_location_id_seq'::regclass);


--
-- TOC entry 3294 (class 2604 OID 16915)
-- Name: warehouse_stock stock_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock ALTER COLUMN stock_id SET DEFAULT nextval('public.warehouse_stock_stock_id_seq'::regclass);


--
-- TOC entry 3274 (class 2604 OID 16696)
-- Name: warehouses warehouse_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouses ALTER COLUMN warehouse_id SET DEFAULT nextval('public.warehouses_warehouse_id_seq'::regclass);


--
-- TOC entry 3309 (class 2606 OID 16622)
-- Name: categories categories_category_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_category_name_key UNIQUE (category_name);


--
-- TOC entry 3311 (class 2606 OID 16620)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- TOC entry 3323 (class 2606 OID 16789)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- TOC entry 3336 (class 2606 OID 16895)
-- Name: goods_receipt_items goods_receipt_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_pkey PRIMARY KEY (receipt_item_id);


--
-- TOC entry 3332 (class 2606 OID 16872)
-- Name: goods_receipts goods_receipts_document_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_document_number_key UNIQUE (document_number);


--
-- TOC entry 3334 (class 2606 OID 16870)
-- Name: goods_receipts goods_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_pkey PRIMARY KEY (receipt_id);


--
-- TOC entry 3325 (class 2606 OID 16804)
-- Name: inventory_checks inventory_checks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_checks
    ADD CONSTRAINT inventory_checks_pkey PRIMARY KEY (check_id);


--
-- TOC entry 3315 (class 2606 OID 16645)
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- TOC entry 3317 (class 2606 OID 16647)
-- Name: products products_sku_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_key UNIQUE (sku);


--
-- TOC entry 3330 (class 2606 OID 16851)
-- Name: purchase_order_items purchase_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_pkey PRIMARY KEY (order_item_id);


--
-- TOC entry 3328 (class 2606 OID 16829)
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (purchase_order_id);


--
-- TOC entry 3351 (class 2606 OID 17044)
-- Name: stock_change_log stock_change_log_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_change_log
    ADD CONSTRAINT stock_change_log_pkey PRIMARY KEY (log_id);


--
-- TOC entry 3345 (class 2606 OID 16947)
-- Name: stock_movements stock_movements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (movement_id);


--
-- TOC entry 3349 (class 2606 OID 16997)
-- Name: stock_transfer_items stock_transfer_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfer_items
    ADD CONSTRAINT stock_transfer_items_pkey PRIMARY KEY (transfer_item_id);


--
-- TOC entry 3347 (class 2606 OID 16973)
-- Name: stock_transfers stock_transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfers
    ADD CONSTRAINT stock_transfers_pkey PRIMARY KEY (transfer_id);


--
-- TOC entry 3313 (class 2606 OID 16635)
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- TOC entry 3321 (class 2606 OID 16708)
-- Name: warehouse_locations warehouse_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_locations
    ADD CONSTRAINT warehouse_locations_pkey PRIMARY KEY (location_id);


--
-- TOC entry 3340 (class 2606 OID 16920)
-- Name: warehouse_stock warehouse_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock
    ADD CONSTRAINT warehouse_stock_pkey PRIMARY KEY (stock_id);


--
-- TOC entry 3342 (class 2606 OID 16922)
-- Name: warehouse_stock warehouse_stock_warehouse_id_product_id_location_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock
    ADD CONSTRAINT warehouse_stock_warehouse_id_product_id_location_id_key UNIQUE (warehouse_id, product_id, location_id);


--
-- TOC entry 3319 (class 2606 OID 16700)
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (warehouse_id);


--
-- TOC entry 3326 (class 1259 OID 17031)
-- Name: idx_purchase_orders_supplier_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_purchase_orders_supplier_id ON public.purchase_orders USING btree (supplier_id);


--
-- TOC entry 3343 (class 1259 OID 17032)
-- Name: idx_stock_movements_warehouse_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_stock_movements_warehouse_id ON public.stock_movements USING btree (warehouse_id);


--
-- TOC entry 3337 (class 1259 OID 17030)
-- Name: idx_warehouse_stock_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_warehouse_stock_product_id ON public.warehouse_stock USING btree (product_id);


--
-- TOC entry 3338 (class 1259 OID 17029)
-- Name: idx_warehouse_stock_warehouse_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_warehouse_stock_warehouse_id ON public.warehouse_stock USING btree (warehouse_id);


--
-- TOC entry 3381 (class 2620 OID 17046)
-- Name: warehouse_stock trg_stock_changes; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_stock_changes AFTER UPDATE OF quantity ON public.warehouse_stock FOR EACH ROW EXECUTE FUNCTION public.log_stock_changes();


--
-- TOC entry 3352 (class 2606 OID 16623)
-- Name: categories categories_parent_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_category_id_fkey FOREIGN KEY (parent_category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 3355 (class 2606 OID 16790)
-- Name: employees employees_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3367 (class 2606 OID 16906)
-- Name: goods_receipt_items goods_receipt_items_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.warehouse_locations(location_id);


--
-- TOC entry 3368 (class 2606 OID 16901)
-- Name: goods_receipt_items goods_receipt_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3369 (class 2606 OID 16896)
-- Name: goods_receipt_items goods_receipt_items_receipt_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_receipt_id_fkey FOREIGN KEY (receipt_id) REFERENCES public.goods_receipts(receipt_id);


--
-- TOC entry 3364 (class 2606 OID 16883)
-- Name: goods_receipts goods_receipts_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3365 (class 2606 OID 16873)
-- Name: goods_receipts goods_receipts_purchase_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_purchase_order_id_fkey FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(purchase_order_id);


--
-- TOC entry 3366 (class 2606 OID 16878)
-- Name: goods_receipts goods_receipts_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3356 (class 2606 OID 16815)
-- Name: inventory_checks inventory_checks_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_checks
    ADD CONSTRAINT inventory_checks_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3357 (class 2606 OID 16810)
-- Name: inventory_checks inventory_checks_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_checks
    ADD CONSTRAINT inventory_checks_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3358 (class 2606 OID 16805)
-- Name: inventory_checks inventory_checks_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_checks
    ADD CONSTRAINT inventory_checks_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3353 (class 2606 OID 16648)
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 3362 (class 2606 OID 16857)
-- Name: purchase_order_items purchase_order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3363 (class 2606 OID 16852)
-- Name: purchase_order_items purchase_order_items_purchase_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_purchase_order_id_fkey FOREIGN KEY (purchase_order_id) REFERENCES public.purchase_orders(purchase_order_id);


--
-- TOC entry 3359 (class 2606 OID 16840)
-- Name: purchase_orders purchase_orders_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3360 (class 2606 OID 16830)
-- Name: purchase_orders purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id);


--
-- TOC entry 3361 (class 2606 OID 16835)
-- Name: purchase_orders purchase_orders_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3373 (class 2606 OID 16958)
-- Name: stock_movements stock_movements_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3374 (class 2606 OID 16953)
-- Name: stock_movements stock_movements_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3375 (class 2606 OID 16948)
-- Name: stock_movements stock_movements_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3379 (class 2606 OID 17003)
-- Name: stock_transfer_items stock_transfer_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfer_items
    ADD CONSTRAINT stock_transfer_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3380 (class 2606 OID 16998)
-- Name: stock_transfer_items stock_transfer_items_transfer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfer_items
    ADD CONSTRAINT stock_transfer_items_transfer_id_fkey FOREIGN KEY (transfer_id) REFERENCES public.stock_transfers(transfer_id);


--
-- TOC entry 3376 (class 2606 OID 16979)
-- Name: stock_transfers stock_transfers_destination_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfers
    ADD CONSTRAINT stock_transfers_destination_warehouse_id_fkey FOREIGN KEY (destination_warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3377 (class 2606 OID 16984)
-- Name: stock_transfers stock_transfers_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfers
    ADD CONSTRAINT stock_transfers_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3378 (class 2606 OID 16974)
-- Name: stock_transfers stock_transfers_source_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_transfers
    ADD CONSTRAINT stock_transfers_source_warehouse_id_fkey FOREIGN KEY (source_warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3354 (class 2606 OID 16709)
-- Name: warehouse_locations warehouse_locations_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_locations
    ADD CONSTRAINT warehouse_locations_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3370 (class 2606 OID 16933)
-- Name: warehouse_stock warehouse_stock_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock
    ADD CONSTRAINT warehouse_stock_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.warehouse_locations(location_id);


--
-- TOC entry 3371 (class 2606 OID 16928)
-- Name: warehouse_stock warehouse_stock_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock
    ADD CONSTRAINT warehouse_stock_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id);


--
-- TOC entry 3372 (class 2606 OID 16923)
-- Name: warehouse_stock warehouse_stock_warehouse_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouse_stock
    ADD CONSTRAINT warehouse_stock_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES public.warehouses(warehouse_id);


--
-- TOC entry 3532 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT USAGE ON SCHEMA public TO warehouse_employee;


--
-- TOC entry 3533 (class 0 OID 0)
-- Dependencies: 215
-- Name: TABLE categories; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.categories TO warehouse_employee;


--
-- TOC entry 3535 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE employees; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.employees TO warehouse_employee;


--
-- TOC entry 3537 (class 0 OID 0)
-- Dependencies: 235
-- Name: TABLE goods_receipt_items; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.goods_receipt_items TO warehouse_employee;


--
-- TOC entry 3539 (class 0 OID 0)
-- Dependencies: 233
-- Name: TABLE goods_receipts; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.goods_receipts TO warehouse_employee;


--
-- TOC entry 3541 (class 0 OID 0)
-- Dependencies: 227
-- Name: TABLE inventory_checks; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.inventory_checks TO warehouse_employee;


--
-- TOC entry 3543 (class 0 OID 0)
-- Dependencies: 219
-- Name: TABLE products; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.products TO warehouse_employee;


--
-- TOC entry 3545 (class 0 OID 0)
-- Dependencies: 231
-- Name: TABLE purchase_order_items; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.purchase_order_items TO warehouse_employee;


--
-- TOC entry 3547 (class 0 OID 0)
-- Dependencies: 229
-- Name: TABLE purchase_orders; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.purchase_orders TO warehouse_employee;


--
-- TOC entry 3549 (class 0 OID 0)
-- Dependencies: 248
-- Name: TABLE stock_change_log; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.stock_change_log TO warehouse_employee;


--
-- TOC entry 3551 (class 0 OID 0)
-- Dependencies: 239
-- Name: TABLE stock_movements; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.stock_movements TO warehouse_employee;


--
-- TOC entry 3553 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE stock_transfer_items; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.stock_transfer_items TO warehouse_employee;


--
-- TOC entry 3555 (class 0 OID 0)
-- Dependencies: 241
-- Name: TABLE stock_transfers; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.stock_transfers TO warehouse_employee;


--
-- TOC entry 3557 (class 0 OID 0)
-- Dependencies: 217
-- Name: TABLE suppliers; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.suppliers TO warehouse_employee;


--
-- TOC entry 3558 (class 0 OID 0)
-- Dependencies: 245
-- Name: TABLE supplier_orders_summary; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.supplier_orders_summary TO warehouse_employee;


--
-- TOC entry 3560 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE warehouse_locations; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.warehouse_locations TO warehouse_employee;


--
-- TOC entry 3562 (class 0 OID 0)
-- Dependencies: 221
-- Name: TABLE warehouses; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.warehouses TO warehouse_employee;


--
-- TOC entry 3563 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE warehouse_movement_summary; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.warehouse_movement_summary TO warehouse_employee;


--
-- TOC entry 3564 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE warehouse_stock; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT,UPDATE ON TABLE public.warehouse_stock TO warehouse_employee;


--
-- TOC entry 3565 (class 0 OID 0)
-- Dependencies: 237 3564
-- Name: COLUMN warehouse_stock.quantity; Type: ACL; Schema: public; Owner: postgres
--

GRANT UPDATE(quantity) ON TABLE public.warehouse_stock TO warehouse_employee;


--
-- TOC entry 3567 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE warehouse_summary; Type: ACL; Schema: public; Owner: postgres
--

GRANT SELECT ON TABLE public.warehouse_summary TO warehouse_employee;


-- Completed on 2026-12-07 23:34:51

--
-- PostgreSQL database dump complete
--

\unrestrict LQBLeEZm3Th8OYumT5ZRd8kppexEDC95MjLhlHzwErHJRcz8bZnZkUVhZJFeODb

