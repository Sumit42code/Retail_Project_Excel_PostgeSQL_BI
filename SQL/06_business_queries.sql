/*
-- PURPOSE:
-- Analyse sales, profitability, products, stores, customers,
-- inventory and suppliers using the cleaned PostgreSQL database.
--
-- MAIN TABLES:
-- retail.sales
-- retail.products
-- retail.customers
-- retail.stores
-- retail.suppliers
-- retail.inventory
*/

/*
Business question:
What period does the Sales dataset cover?

Purpose:
Confirm the earliest and latest transaction dates and verify how many
Sales records were imported.

Why this matters:
Before analysing trends, we need to know the exact period represented
by the dataset. This also helps confirm that the Sales import succeeded.
*/

SELECT MIN(transaction_date) AS first_sales_date,
    MAX(transaction_date) AS last_sales_date,
    COUNT(*) AS sales_records
FROM retail.sales;

/*
Business question:
Can Sales records be successfully connected to Stores, Customers
and Products?

Purpose:
Test the database relationships and produce an understandable sample
of joined Sales data.

INNER JOIN is appropriate because:
Foreign-key validation should ensure that every Sales record has a
matching store, customer and product.

Expected result:
The query should return 20 complete Sales records.
*/

SELECT s.transaction_id,
    s.transaction_date,
    st.store_name,
    c.customer_name,
    c.loyalty_member,
    p.product_name,
    p.category,
    s.quantity,
    s.unit_price,
    s.discount
FROM retail.sales AS s
    INNER JOIN retail.stores AS st ON s.store_id = st.store_id
    INNER JOIN retail.customers AS c ON s.customer_id = c.customer_id
    INNER JOIN retail.products AS p ON s.product_id = p.product_id
ORDER BY s.transaction_date
LIMIT 20;

/*
Business question:
What are the company's overall sales and profitability results?

KPIs calculated:
1. Total transactions
2. Total units sold
3. Total revenue
4. Total cost
5. Total profit
6. Profit margin percentage
7. Average transaction value

Revenue formula:
quantity × unit_price × (1 - discount)

Cost formula:
quantity × purchase_cost

Profit formula:
revenue - cost

Why use a CTE?
The sales_metrics CTE calculates revenue, cost and profit once for
each transaction. The final query then summarises those calculations.

Why use NULLIF?
NULLIF prevents a division-by-zero error if total revenue or the
transaction count is zero.
*/
WITH sales_metrics AS (
    SELECT transaction_id,
        quantity,
        quantity * unit_price * (1 - discount) AS revenue,
        quantity * p.purchase_cost AS cost,
        quantity * (
            unit_price * (1 - discount) - p.purchase_cost
        ) AS profit
    FROM retail.sales AS s
        INNER JOIN retail.products AS p ON s.product_id = p.product_id
)
SELECT COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(cost), 2) AS total_cost,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        SUM(profit) / NULLIF(SUM(revenue), 0) * 100,
        2
    ) AS profit_margin_percentage,
    ROUND(
        SUM(revenue) / NULLIF(COUNT(DISTINCT transaction_id), 0),
        2
    ) AS average_transaction_value
FROM sales_metrics;

/*
Business question:
How do revenue, profit, transactions and units sold change each month?

Purpose:
Identify strong and weak sales months and observe seasonal patterns.
*/

SELECT 
    DATE_TRUNC( 'month', s.transaction_date)::DATE AS sales_month,
    COUNT(DISTINCT s.transaction_id) AS transactions,
    SUM(s.quantity) AS units_sold,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)),
        2
    ) AS revenue,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)) - SUM(s.quantity * p.purchase_cost),
        2
    ) AS profit
FROM retail.sales AS s
    INNER JOIN retail.products AS p ON s.product_id = p.product_id
GROUP BY  DATE_TRUNC(
        'month',
        s.transaction_date
    )
ORDER BY sales_month;


/*
Business question:
Which stores generate the most revenue and profit?

Purpose:
Compare store performance using transactions, units sold, revenue,
profit and profit margin.

Important interpretation:
The store with the highest revenue may not have the highest profit
margin. Management should consider both sales volume and profitability.
*/
SELECT st.store_id,
    st.store_name,
    st.city,
    st.region,
    st.store_size,
    COUNT(DISTINCT s.transaction_id) AS transactions,
    SUM(s.quantity) AS units_sold,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount)),2) AS revenue,
    ROUND(
        SUM(
            s.quantity * (
                s.unit_price * (1 - s.discount) - p.purchase_cost
            )
        ),
        2
    ) AS profit,
    ROUND(
        SUM(
            s.quantity * (
                s.unit_price * (1 - s.discount) - p.purchase_cost
            )
        ) / NULLIF(
            SUM(s.quantity * s.unit_price * (1 - s.discount)),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM retail.sales AS s
    INNER JOIN retail.stores AS st ON s.store_id = st.store_id
    INNER JOIN retail.products AS p ON s.product_id = p.product_id
GROUP BY st.store_id,
    st.store_name,
    st.city,
    st.region,
    st.store_size
ORDER BY revenue DESC;

/*
Business question:
Which products generate the highest total revenue?

Purpose:
Identify products that make the largest contribution to company sales.

Why group by product_id?
Product IDs are unique. Product names may theoretically be repeated,
so grouping by the ID prevents unrelated products from being combined.

To rank products by profit instead:
Change ORDER BY revenue DESC to ORDER BY profit DESC.
*/

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    SUM(s.quantity) AS units_sold,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)),
        2
    ) AS revenue,
    ROUND(
        SUM(
            s.quantity *
            (
                s.unit_price * (1 - s.discount)
                - p.purchase_cost
            )
        ),
        2
    ) AS profit
FROM retail.sales AS s
INNER JOIN retail.products AS p
    ON s.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory
ORDER BY profit  DESC
LIMIT 10;

/*
Business question:
Which product categories generate the most revenue and profit?

Purpose:
Compare categories using:
- Number of products
- Units sold
- Revenue
- Profit
- Profit margin

Why calculate multiple metrics?
A category may sell many units but have a low margin. Another category
may sell fewer units but generate stronger profitability.
*/

SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS number_of_products,
    SUM(s.quantity) AS units_sold,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)),
        2
    ) AS revenue,
    ROUND(
        SUM(
            s.quantity *
            (
                s.unit_price * (1 - s.discount)
                - p.purchase_cost
            )
        ),
        2
    ) AS profit,
    ROUND(
        SUM(
            s.quantity *
            (
                s.unit_price * (1 - s.discount)
                - p.purchase_cost
            )
        )
        /
        NULLIF(
            SUM(s.quantity * s.unit_price * (1 - s.discount)),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM retail.sales AS s
INNER JOIN retail.products AS p
    ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;

/*
Business question:
Do loyalty members provide more value than non-loyalty customers?

Purpose:
Compare loyalty groups using:
- Unique customers
- Transactions
- Units sold
- Revenue
- Average transaction value

Why exclude CUS00000?
CUS00000 represents transactions where the original customer ID was
missing. It should remain in overall sales analysis, but excluding it
from customer analysis prevents it from distorting customer counts.
*/

SELECT
    c.loyalty_member,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    COUNT(DISTINCT s.transaction_id) AS transactions,
    SUM(s.quantity) AS units_sold,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)),
        2
    ) AS revenue,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount))
        /
        NULLIF(COUNT(DISTINCT s.transaction_id), 0),
        2
    ) AS average_transaction_value
FROM retail.sales AS s
INNER JOIN retail.customers AS c
    ON s.customer_id = c.customer_id
WHERE c.customer_id <> 'CUS00000'
GROUP BY c.loyalty_member
ORDER BY revenue DESC;

/*
Business question:
Which payment methods are used most frequently?

Purpose:
Show transaction volume, revenue and percentage of transactions for
each payment method.

Window function:
SUM(COUNT(*)) OVER () calculates the total transaction count across all
payment methods after the rows have been grouped.

The percentage calculation is:
payment-method transactions ÷ total transactions × 100.
*/
SELECT
    payment_method,
    COUNT(DISTINCT transaction_id) AS transactions,
    ROUND(
        SUM(quantity * unit_price * (1 - discount)),
        2
    ) AS revenue,
    ROUND(
        COUNT(DISTINCT transaction_id) * 100.0
        /
        SUM(COUNT(DISTINCT transaction_id)) OVER (),
        2
    ) AS transaction_percentage
FROM retail.sales
GROUP BY payment_method
ORDER BY transactions DESC;

/*
Business question:
Which products currently need to be reordered at each store?

Purpose:
Use the latest inventory snapshot for every store and product, then
compare closing stock with the product's reorder level.

Why use ROW_NUMBER?
Inventory contains several monthly records for the same product and
store. ROW_NUMBER ranks the records from newest to oldest.

PARTITION BY store_id, product_id:
Creates a separate ranking for every store-product combination.

row_number = 1:
Keeps only the newest inventory record.

Inventory status rules:
- Closing stock = 0: Out of Stock
- Closing stock <= reorder level: Reorder Now
- Otherwise: Sufficient Stock
*/


WITH ranked_inventory AS (
    SELECT
        i.*,
        ROW_NUMBER() OVER (
            PARTITION BY i.store_id, i.product_id
            ORDER BY i.inventory_date DESC
        ) AS row_number
    FROM retail.inventory AS i
),
latest_inventory AS (
    SELECT *
    FROM ranked_inventory
    WHERE row_number = 1
)
SELECT
    li.inventory_date,
    st.store_name,
    p.product_id,
    p.product_name,
    p.category,
    li.closing_stock,
    p.reorder_level,
    p.reorder_level - li.closing_stock AS stock_shortfall,
    CASE
        WHEN li.closing_stock = 0
            THEN 'Out of Stock'
        WHEN li.closing_stock <= p.reorder_level
            THEN 'Reorder Now'
        ELSE 'Sufficient Stock'
    END AS inventory_status
FROM latest_inventory AS li
INNER JOIN retail.products AS p
    ON li.product_id = p.product_id
INNER JOIN retail.stores AS st
    ON li.store_id = st.store_id
WHERE li.closing_stock <= p.reorder_level
ORDER BY
    stock_shortfall DESC,
    st.store_name,
    p.product_name;

/*
Business question:
Which suppliers have the longest delivery times, and how many products
does each supplier provide?

Purpose:
Compare supplier delivery speed, product coverage and average product
purchase cost.

Why use LEFT JOIN?
A LEFT JOIN preserves every supplier, including suppliers that currently
have no matching products.

COUNT(p.product_id):
Returns zero for suppliers that have no products.
*/
SELECT
    s.supplier_id,
    s.supplier_name,
    s.supplier_country,
    s.average_delivery_days,
    COUNT(p.product_id) AS products_supplied,
    ROUND(AVG(p.purchase_cost), 2) AS average_product_cost
FROM retail.suppliers AS s
LEFT JOIN retail.products AS p
    ON s.supplier_id = p.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name,
    s.supplier_country,
    s.average_delivery_days
ORDER BY
    s.average_delivery_days DESC,
    products_supplied DESC;

/*
Business question:
Which three products generate the most revenue in each store?

Purpose:
Help store managers identify the products that make the strongest
contribution to their individual store.

First CTE:
Calculates total units and revenue for every store-product combination.

Second CTE:
Ranks products separately inside each store.

PARTITION BY store_id:
Restarts the ranking for every store.

DENSE_RANK:
Products with equal revenue receive the same rank without leaving
unnecessary gaps in the ranking.
*/
WITH store_product_sales AS (
    SELECT
        st.store_id,
        st.store_name,
        p.product_id,
        p.product_name,
        SUM(s.quantity) AS units_sold,
        ROUND(
            SUM(s.quantity * s.unit_price * (1 - s.discount)),
            2
        ) AS revenue
    FROM retail.sales AS s
    INNER JOIN retail.stores AS st
        ON s.store_id = st.store_id
    INNER JOIN retail.products AS p
        ON s.product_id = p.product_id
    GROUP BY
        st.store_id,
        st.store_name,
        p.product_id,
        p.product_name
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY store_id
            ORDER BY revenue DESC
        ) AS product_rank
    FROM store_product_sales
)
SELECT
    store_name,
    product_name,
    units_sold,
    revenue,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY
    store_name,
    product_rank;

/*
Business question:
Which stores generate less revenue than the average store?

Purpose:
Identify underperforming stores that may require further investigation.

Possible causes may include:
- Lower customer demand
- Inventory shortages
- Product mix
- Store location
- Marketing performance
- Store size

First CTE:
Calculates revenue for each store.

Second CTE:
Calculates the average revenue across all stores.

CROSS JOIN:
Adds the single company-average value to every store row so each store
can be compared with the same benchmark.
*/
WITH store_revenue AS (
    SELECT
        st.store_id,
        st.store_name,
        ROUND(
            SUM(s.quantity * s.unit_price * (1 - s.discount)),
            2
        ) AS revenue
    FROM retail.sales AS s
    INNER JOIN retail.stores AS st
        ON s.store_id = st.store_id
    GROUP BY
        st.store_id,
        st.store_name
),
company_average AS (
    SELECT
        AVG(revenue) AS average_store_revenue
    FROM store_revenue
)
SELECT
    sr.store_id,
    sr.store_name,
    sr.revenue,
    ROUND(ca.average_store_revenue, 2) AS company_average,
    ROUND(sr.revenue - ca.average_store_revenue, 2)
        AS difference_from_average,
    ROUND(
        (sr.revenue - ca.average_store_revenue)
        / NULLIF(ca.average_store_revenue, 0) * 100,
        2
    ) AS percentage_from_average
FROM store_revenue AS sr
CROSS JOIN company_average AS ca
WHERE sr.revenue < ca.average_store_revenue
ORDER BY sr.revenue;

/*
Business question:
How much did revenue grow or decline compared with the previous month?

Purpose:
Measure monthly performance changes instead of examining only the
absolute revenue value.

First CTE:
Calculates total revenue for each month.

Second CTE:
Uses LAG to retrieve the previous month's revenue.

LAG:
Returns a value from the previous row according to the month order.

The first month will return NULL for previous_month_revenue because
there is no earlier month in the dataset.
*/
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', transaction_date)::DATE AS sales_month,
        ROUND(
            SUM(quantity * unit_price * (1 - discount)),
            2
        ) AS revenue
    FROM retail.sales
    GROUP BY DATE_TRUNC('month', transaction_date)
),
revenue_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    sales_month,
    revenue,
    previous_month_revenue,
    ROUND(
        revenue - previous_month_revenue,
        2
    ) AS revenue_change,
    ROUND(
        (revenue - previous_month_revenue)
        /
        NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS growth_percentage
FROM revenue_comparison
ORDER BY sales_month;

/*
Business question:
Which repeat customers have generated the highest total spending?

Purpose:
Identify valuable customers who may be suitable for:
- Loyalty rewards
- Personalised promotions
- Customer retention campaigns
- Premium membership offers

Why exclude CUS00000?
It represents transactions with missing customer information and is not
a real identifiable customer.

Why use a CTE?
Customer totals must be calculated before filtering customers who have
more than one transaction.
*/
WITH customer_performance AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        c.loyalty_member,
        COUNT(DISTINCT s.transaction_id) AS transactions,
        ROUND(
            SUM(s.quantity * s.unit_price * (1 - s.discount)),
            2
        ) AS total_spending
    FROM retail.customers AS c
    INNER JOIN retail.sales AS s
        ON c.customer_id = s.customer_id
    WHERE c.customer_id <> 'CUS00000'
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.city,
        c.loyalty_member
)
SELECT
    customer_id,
    customer_name,
    city,
    loyalty_member,
    transactions,
    total_spending
FROM customer_performance
WHERE transactions > 1
ORDER BY total_spending DESC
LIMIT 20;

/*
Business question:
Do larger discounts generate enough sales to justify their effect on
profit?

Purpose:
Group Sales transactions into discount bands and compare:
- Transactions
- Units sold
- Revenue
- Profit

Important interpretation:
Higher units sold do not automatically mean a successful discount
strategy. Management must also consider the effect on profit.

CASE:
Creates meaningful discount groups from numeric discount values.

The CASE expression is repeated in GROUP BY because PostgreSQL groups
the source rows before returning the final column alias.
*/
SELECT
    CASE
        WHEN discount = 0
            THEN 'No Discount'
        WHEN discount <= 0.05
            THEN '1%–5%'
        WHEN discount <= 0.10
            THEN '6%–10%'
        WHEN discount <= 0.15
            THEN '11%–15%'
        ELSE '16%–20%'
    END AS discount_band,
    COUNT(DISTINCT s.transaction_id) AS transactions,
    SUM(s.quantity) AS units_sold,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount)),
        2
    ) AS revenue,
    ROUND(
        SUM(
            s.quantity *
            (
                s.unit_price * (1 - s.discount)
                - p.purchase_cost
            )
        ),
        2
    ) AS profit
FROM retail.sales AS s
INNER JOIN retail.products AS p
    ON s.product_id = p.product_id
GROUP BY
    CASE
        WHEN discount = 0
            THEN 'No Discount'
        WHEN discount <= 0.05
            THEN '1%–5%'
        WHEN discount <= 0.10
            THEN '6%–10%'
        WHEN discount <= 0.15
            THEN '11%–15%'
        ELSE '16%–20%'
    END
ORDER BY MIN(discount);

