/*
Project: Retail Sales and Inventory Analytics
File: 02_create_tables.sql
Purpose: Create dimension and fact tables
Database: retail_analytics
*/
CREATE TABLE retail.suppliers (
    supplier_id VARCHAR(10) PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    supplier_country VARCHAR(50) NOT NULL,
    average_delivery_days INTEGER NOT NULL,
    delivery_days_imputed_flag BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT chk_supplier_delivery_days
        CHECK (average_delivery_days > 0)
);

CREATE TABLE retail.stores (
    store_id VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    region VARCHAR(100) NOT NULL,
    store_size VARCHAR(10) NOT NULL,

    CONSTRAINT chk_store_size
        CHECK (store_size IN ('Small', 'Medium', 'Large'))
);

CREATE TABLE retail.customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    age_group VARCHAR(20) NOT NULL,
    city VARCHAR(50) NOT NULL,
    loyalty_member BOOLEAN NOT NULL,
    registration_date DATE,

    CONSTRAINT chk_customer_age_group
        CHECK (
            age_group IN (
                '18-24',
                '25-34',
                '35-44',
                '45-54',
                '55-64',
                '65+',
                'Unknown'
            )
        )
);

CREATE TABLE retail.products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    subcategory VARCHAR(50) NOT NULL,
    supplier_id VARCHAR(10) NOT NULL,
    purchase_cost NUMERIC(12, 2) NOT NULL,
    selling_price NUMERIC(12, 2) NOT NULL,
    reorder_level INTEGER NOT NULL,
    cost_imputed_flag BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES retail.suppliers (supplier_id),

    CONSTRAINT chk_product_category
        CHECK (
            category IN (
                'Fruit & Vegetables',
                'Dairy',
                'Bakery',
                'Meat',
                'Beverages',
                'Pantry',
                'Snacks',
                'Household'
            )
        ),

    CONSTRAINT chk_product_purchase_cost
        CHECK (purchase_cost >= 0),

    CONSTRAINT chk_product_selling_price
        CHECK (selling_price > 0),

    CONSTRAINT chk_product_reorder_level
        CHECK (reorder_level >= 0)
);

CREATE TABLE retail.sales (
    transaction_id VARCHAR(20) PRIMARY KEY,
    transaction_date DATE NOT NULL,
    store_id VARCHAR(10) NOT NULL,
    customer_id VARCHAR(10) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL,
    discount NUMERIC(5, 4) NOT NULL DEFAULT 0,
    payment_method VARCHAR(20) NOT NULL,
    customer_missing_flag BOOLEAN NOT NULL DEFAULT FALSE,
    discount_missing_flag BOOLEAN NOT NULL DEFAULT FALSE,
    price_outlier_flag BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_sales_store
        FOREIGN KEY (store_id)
        REFERENCES retail.stores (store_id),

    CONSTRAINT fk_sales_customer
        FOREIGN KEY (customer_id)
        REFERENCES retail.customers (customer_id),

    CONSTRAINT fk_sales_product
        FOREIGN KEY (product_id)
        REFERENCES retail.products (product_id),

    CONSTRAINT chk_sales_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_sales_unit_price
        CHECK (unit_price > 0),

    CONSTRAINT chk_sales_discount
        CHECK (discount BETWEEN 0 AND 1),

    CONSTRAINT chk_sales_payment_method
        CHECK (
            payment_method IN (
                'EFTPOS',
                'Credit Card',
                'Cash',
                'Mobile Pay'
            )
        )
);

CREATE TABLE retail.inventory (
    inventory_id VARCHAR(20) PRIMARY KEY,
    inventory_date DATE NOT NULL,
    store_id VARCHAR(10) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    opening_stock INTEGER NOT NULL,
    stock_received INTEGER NOT NULL,
    units_sold INTEGER NOT NULL,
    closing_stock INTEGER NOT NULL,
    stock_received_imputed_flag BOOLEAN NOT NULL DEFAULT FALSE,
    closing_stock_corrected_flag BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_inventory_store
        FOREIGN KEY (store_id)
        REFERENCES retail.stores (store_id),

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id)
        REFERENCES retail.products (product_id),

    CONSTRAINT chk_inventory_opening_stock
        CHECK (opening_stock >= 0),

    CONSTRAINT chk_inventory_stock_received
        CHECK (stock_received >= 0),

    CONSTRAINT chk_inventory_units_sold
        CHECK (units_sold >= 0),

    CONSTRAINT chk_inventory_closing_stock
        CHECK (closing_stock >= 0),

    CONSTRAINT chk_inventory_available_stock
        CHECK (units_sold <= opening_stock + stock_received),

    CONSTRAINT chk_inventory_balance
        CHECK (
            closing_stock =
            opening_stock + stock_received - units_sold
        ),

    CONSTRAINT uq_inventory_snapshot
        UNIQUE (inventory_date, store_id, product_id)
        /*
        This ensures that the database cannot contain two inventory snapshots for the same:
        Date
        Store
        Product
        */
);

