-- ================================
-- SCHEMA: retail_store (source tables)
-- ================================
CREATE SCHEMA IF NOT EXISTS retail_store;

CREATE TABLE retail_store.regions (
    region_id     INT PRIMARY KEY,
    region_name   VARCHAR(100) NOT NULL
);

CREATE TABLE retail_store.customers (
    customer_id     INT PRIMARY KEY,
    customer_name   VARCHAR(150) NOT NULL,
    region_id       INT REFERENCES retail_store.regions(region_id),
    signup_date     DATE
);

CREATE TABLE retail_store.products (
    product_id     INT PRIMARY KEY,
    product_name   VARCHAR(150) NOT NULL,
    category       VARCHAR(100),
    unit_price     NUMERIC(10,2)
);

CREATE TABLE retail_store.orders (
    order_id       INT PRIMARY KEY,
    customer_id    INT REFERENCES retail_store.customers(customer_id),
    order_ts       TIMESTAMP
);

CREATE TABLE retail_store.order_items (
    order_item_id  INT PRIMARY KEY,
    order_id       INT REFERENCES retail_store.orders(order_id),
    product_id     INT REFERENCES retail_store.products(product_id),
    quantity       INT NOT NULL,
    unit_price     NUMERIC(10,2)
);
