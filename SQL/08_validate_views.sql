-- Display all views inside the retail schema.

SELECT
    table_schema,
    table_name
FROM information_schema.views
WHERE table_schema = 'retail'
ORDER BY table_name;

--Validate row counts
SELECT
    'vw_sales_fact' AS view_name,
    COUNT(*) AS row_count
FROM retail.vw_sales_fact

UNION ALL

SELECT
    'vw_monthly_performance',
    COUNT(*)
FROM retail.vw_monthly_performance

UNION ALL

SELECT
    'vw_store_performance',
    COUNT(*)
FROM retail.vw_store_performance

UNION ALL

SELECT
    'vw_product_performance',
    COUNT(*)
FROM retail.vw_product_performance

UNION ALL

SELECT
    'vw_customer_performance',
    COUNT(*)
FROM retail.vw_customer_performance

UNION ALL

SELECT
    'vw_latest_inventory',
    COUNT(*)
FROM retail.vw_latest_inventory

UNION ALL

SELECT
    'vw_supplier_performance',
    COUNT(*)
FROM retail.vw_supplier_performance

ORDER BY view_name;

--Validate that view totals match SQL analysis
SELECT
    ROUND(
        SUM(net_revenue),
        2
    ) AS revenue_from_sales_view
FROM retail.vw_sales_fact;

SELECT
    ROUND(
        SUM(net_revenue),
        2
    ) AS revenue_from_store_view
FROM retail.vw_store_performance;

--Compare Profit:
SELECT
    ROUND(
        SUM(profit),
        2
    ) AS profit_from_sales_view
FROM retail.vw_sales_fact;

SELECT
    ROUND(
        SUM(profit),
        2
    ) AS profit_from_store_view
FROM retail.vw_store_performance;



--Compare Power BI results with PostgreSQL.

    SELECT
    ROUND(SUM(net_revenue), 2) AS total_revenue
FROM retail.vw_sales_fact;

SELECT
    ROUND(SUM(total_cost), 2) AS total_cost
FROM retail.vw_sales_fact;

SELECT
    ROUND(SUM(profit), 2) AS total_profit
FROM retail.vw_sales_fact;

SELECT
    COUNT(DISTINCT transaction_id) AS transactions
FROM retail.vw_sales_fact;

SELECT
    SUM(quantity) AS units_sold
FROM retail.vw_sales_fact;