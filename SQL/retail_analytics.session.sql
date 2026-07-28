SELECT COUNT(*) AS supplier_count
FROM retail.suppliers;

SELECT *
FROM retail.suppliers
ORDER BY supplier_id
LIMIT 10;

--Check missing or invalid delivery days:
SELECT *
FROM retail.suppliers
WHERE average_delivery_days IS NULL
   OR average_delivery_days <= 0;

--valiate stores 
SELECT COUNT(*) AS store_count
FROM retail.stores;

--Check the permitted store sizes:
SELECT DISTINCT store_size
FROM retail.stores
ORDER BY store_size;

--validate customer table
SELECT COUNT(*) AS customer_count
FROM retail.customers;

--Confirm the Unknown Customer exists:
SELECT *
FROM retail.customers
WHERE customer_id = 'CUS00000';

--Check loyalty values:
SELECT
    loyalty_member,
    COUNT(*) AS customer_count
FROM retail.customers
GROUP BY loyalty_member;


--Validate product table
SELECT COUNT(*) AS product_count
FROM retail.products;

--Checking missing costs
SELECT *
FROM retail.products
WHERE purchase_cost IS NULL;

--Check product categories 
SELECT
    category,
    COUNT(*) AS product_count
FROM retail.products
GROUP BY category;
ORDER BY category;

--Validate Sales table
SELECT COUNT(*) AS sales_count
FROM retail.sales;

SELECT *
FROM retail.sales
ORDER BY transaction_date, transaction_id
LIMIT 20;

--Check payment methods:
SELECT
    payment_method,
    COUNT(*) AS transaction_count
FROM retail.sales
GROUP BY payment_method
ORDER BY payment_method;

--Check invalid values
SELECT *
FROM retail.sales
WHERE quantity <= 0
   OR unit_price <= 0
   OR discount < 0
   OR discount > 1;

--validate the inventory table
SELECT COUNT(*) AS inventory_count
FROM retail.inventory;

--check invalid balances
SELECT *
FROM retail.inventory
WHERE closing_stock <>
      opening_stock + stock_received - units_sold;

--Check negative values:
SELECT *
FROM retail.inventory
WHERE opening_stock < 0
   OR stock_received < 0
   OR units_sold < 0
   OR closing_stock < 0;