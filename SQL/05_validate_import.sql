/*
Purpose:
Validate that the cleaned CSV files were imported correctly
into the PostgreSQL retail tables.
*/


/* 1. CHECK ROW COUNTS */

SELECT
    'suppliers' AS table_name,
    COUNT(*) AS row_count
FROM retail.suppliers

UNION ALL

SELECT
    'stores',
    COUNT(*)
FROM retail.stores

UNION ALL

SELECT
    'customers',
    COUNT(*)
FROM retail.customers

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM retail.products

UNION ALL

SELECT
    'sales',
    COUNT(*)
FROM retail.sales

UNION ALL

SELECT
    'inventory',
    COUNT(*)
FROM retail.inventory

ORDER BY table_name;


/* 2. CHECK IMPORTED CLEANING FLAGS

   These queries confirm that records corrected during
   Excel or Power Query cleaning were preserved after import. */


/* Product purchase costs that were estimated */
SELECT
    COUNT(*) AS imputed_product_costs
FROM retail.products
WHERE cost_imputed_flag = TRUE;


/* Supplier delivery times that were estimated */
SELECT
    COUNT(*) AS imputed_delivery_times
FROM retail.suppliers
WHERE delivery_days_imputed_flag = TRUE;


/* Sales records that originally had missing customers */
SELECT
    COUNT(*) AS missing_customer_records
FROM retail.sales
WHERE customer_missing_flag = TRUE;


/* Sales records with corrected price outliers */
SELECT
    COUNT(*) AS corrected_price_records
FROM retail.sales
WHERE price_outlier_flag = TRUE;


/* Inventory records with corrected closing stock */
SELECT
    COUNT(*) AS corrected_inventory_records
FROM retail.inventory
WHERE closing_stock_corrected_flag = TRUE;