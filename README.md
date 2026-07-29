# Business Problem


FreshMart NZ has transaction, product, customer, store, supplier, and inventory data stored across several raw worksheets. The raw data contains data-quality problems that make accurate reporting difficult.

Examples of the issues include:
- Duplicate sales transactions
- Missing customer IDs
- Missing discounts
- Inconsistent payment-method labels
- Incorrect product-category assignments
- Missing product purchase costs
- Missing supplier delivery times
- Negative or inconsistent inventory values
- Inconsistent customer city and loyalty labels

The business needs a reliable reporting system that can answer questions such as:
- How much revenue and profit is the company generating?
- Which stores, categories, and products perform best?
- How are sales changing over time?
- Which products require inventory attention?
- Which stores have the highest stock shortages?
- Which suppliers are associated with the most inventory issues?

# Project Objectives
The main objectives are:
- Preserve the original raw data.
- Profile the datasets and identify quality issues.
- Clean and standardise the data using Excel Power Query.
- Create reusable cleaning flags for audit purposes.
- Export database-ready CSV files.
- Build a relational PostgreSQL database.
- Validate data integrity using SQL.
- Create reusable analytical PostgreSQL views.
- Build a star-schema-style Power BI model.
- Create an Executive Overview dashboard.
- Create an Inventory and Reorder dashboard.

# Tools Used 
- Microsoft Excel: Initial data inspection and output review
- Power Query: Data cleaning, transformation, merging, mapping, and validation
- PostgreSQL: Relational database, constraints, SQL analysis, and analytical views
- pgAdmin / VS Code: PostgreSQL administration and SQL development
- Power BI: Data modelling, DAX measures, validation, and dashboard development
- GitHub: Project documentation and portfolio presentation

# Dataset Overview
<img width="384" height="192" alt="image" src="https://github.com/user-attachments/assets/5cb8d570-ae16-4381-b5ac-f1f8b4382342" />

## Data Source and Generation
The raw dataset used in this project is synthetic and was generated with the assistance of ChatGPT.

ChatGPT was used to help design and generate realistic retail raw data for a fictional New Zealand grocery business.
The dataset was created for educational and portfolio purposes. It does not contain real customer, employee, supplier, or company information.

The data-cleaning rules, PostgreSQL database design, SQL analysis, Power BI model, DAX measures, validation checks, dashboards, and business insights were developed and reviewed as part of this project.

<img width="1672" height="941" alt="ChatGPT Image Jul 29, 2026, 01_33_03 PM" src="https://github.com/user-attachments/assets/86c82ebe-c60d-40ae-9673-3b1b653b8055" />

# Repository Structure 
# 1. Excel and Power Query Data Cleaning
## Initial Data Profiling
- Before cleaning, each raw dataset was profiled for:
- Row counts
- Missing values
- Incorrect data types
- Inconsistent text labels
- Invalid numerical values
- Foreign-key problems
- Business-rule violations

# Sales profiling findings
<img width="171" height="143" alt="image" src="https://github.com/user-attachments/assets/70abb59d-4de2-447b-8c10-1e96ad60792e" />

After duplicate removal, the final Sales table contains:
12,000 unique transactions
Image placement: raw Sales data
Take a screenshot of the Sales_Raw worksheet showing the column headings and several raw rows.
Place it here:

# Power Query Cleaning Approach
Separate Power Query queries were created for each dataset:
- qSalesClean
- qProductsClean
- qCustomersClean
- qStoresClean
- qSuppliersClean
- qInventoryClean

Supporting mapping queries were loaded as Connection Only, including:
- mapPaymentMethod
- mapCustomerCity
- mapLoyaltyStatus
- mapProductCategory
- qAverageCostBySubcategory
## Main cleaning actions
### Sales
- Removed duplicate transaction IDs
- Replaced missing customer IDs with CUS00000
- Replaced missing discounts with 0
- Standardised payment methods
- Compared transaction prices with expected product prices
- Corrected identified price outliers
- Added data-quality flags
- Validated Store, Product, and Customer IDs
### Products
- Removed invalid total rows
- Trimmed and cleaned text
- Standardised Product and Supplier IDs
- Corrected Product categories using Subcategory mappings
- Estimated missing purchase costs using Subcategory averages
- Added cost_imputed_flag
- Validated Supplier IDs
### Customers
- Standardised loyalty labels using mapLoyaltyStatus
- Added an Unknown Customer record
- Standardised Customer IDs and dates
### Suppliers
- Standardised text values
- Calculated an average delivery time from valid Supplier records
- Replaced missing delivery times
- Added delivery_days_imputed_flag
### Inventory
- Replaced missing stock-received values using the inventory equation
- Recalculated inconsistent closing stock
- Corrected negative closing-stock values
- Added inventory-cleaning flags
- Validated Product and Store relationships
# Data-Quality Flags
The following audit columns were created to preserve evidence of the original problems:

<img width="356" height="200" alt="image" src="https://github.com/user-attachments/assets/f5faa86c-015e-4d85-93ce-708d3e2bd470" />

These flags provide an audit trail and make the cleaning process transparent.

<img width="862" height="404" alt="image" src="https://github.com/user-attachments/assets/b7dbe54e-2f41-4a32-bb15-902e25ac566c" />

# Data-Quality Summary
A Data_Quality_Summary worksheet records:
- Dataset name
- Quality issue
- Number of affected rows
- Cleaning action
- Validation result
- Final status

A separate Cleaning_Log worksheet records each transformation and the reason it was applied.

<img width="674" height="482" alt="image" src="https://github.com/user-attachments/assets/c0a348eb-0293-45c2-adf2-bd337e9014a3" />

# 2. PostgreSQL Database
## Database Design
The PostgreSQL database uses a relational structure with six core tables:
- retail.suppliers
- retail.stores
- retail.customers
- retail.products
- retail.sales
- retail.inventory
  
## Main relationships 
<img width="137" height="80" alt="image" src="https://github.com/user-attachments/assets/774d41a0-7516-4d08-8967-8a78b957780f" />

Primary keys and foreign keys were used to protect data integrity. 
Image placement: PostgreSQL schema
Create a database relationship diagram in pgAdmin or another diagram tool.
Place it here:

## Import Order
Because of foreign-key dependencies, the clean CSV files are imported in this order:
1. Suppliers
2. Stores
3. Customers
4. Products
5. Sales
6. Inventory

## SQL Files

The PostgreSQL scripts used in this project are stored in the [`sql`](sql/) folder.

Key files include:

- [`03_create_tables.sql`](sql/03_create_tables.sql) — creates the main retail tables and constraints
- [`05_validate_import.sql`](sql/05_validate_import.sql) — checks row counts and data quality
- [`06_business_queries.sql`](sql/06_business_queries.sql) — answers the main business questions
- [`07_create_views.sql`](sql/07_create_views.sql) — creates analytical views for Power BI
- [`08_validate_views.sql`](sql/08_validate_views.sql) — validates the analytical views

## SQL Validation
The import validation script checks:
- Row counts
- Cleaning-flag counts
- Duplicate primary keys
- Missing required values
- Invalid discounts
- Invalid quantities and prices
- Negative inventory values
- Inventory balance errors
- Invalid foreign-key relationships
Image placement: SQL validation
Run the validation queries in pgAdmin or VS Code and take a screenshot showing the row-count results.
Place it here:
## SQL Business Questions
- The SQL analysis answers questions such as:
- What is the monthly revenue and profit trend?
- Which Products generate the most revenue?
- Which Products generate the most profit?
- Which Stores perform best?
- Which Categories generate the most revenue and profit?
- Which Customers generate the most revenue?
- Which Suppliers are associated with the strongest Product performance?
- Which Inventory records require immediate attention?
- Which Stores have below-average Sales performance?
- How is Revenue changing month over month?
## PostgreSQL Analytical Views
Reusable views were created to simplify Power BI reporting:
- retail.vw_sales_fact
- retail.vw_monthly_performance
- retail.vw_store_performance
- retail.vw_product_performance
- retail.vw_customer_performance
- retail.vw_latest_inventory
- retail.vw_supplier_performance
The views centralise repeated calculations and provide consistent reporting logic.
# 4. DAX Measures
The project includes DAX measures for:
## Sales and profitability
- Total Revenue
- Gross Revenue
- Total Discount
- Total Cost
- Total Profit
- Profit Margin %
- Transactions
- Total Transactions
- Units Sold
- Average Transaction Value
- Average Units per Transaction
## Customers
- Unique Customers
- Loyalty Revenue
- Repeat Customers
- Repeat Customer Rate
- Revenue per Customer
## Inventory
- Current Closing Stock
- Products Requiring Attention
- Out of Stock
- Reorder Required
- Stock Shortfall
- Inventory Attention %
## Time intelligence
- Revenue YTD
- Previous Month Revenue
- Revenue MoM Change
- Revenue MoM Growth %
- Previous Year Revenue
- Revenue YoY Growth %
## Data quality
- Corrected records
- Missing customers
- Price outliers
- Corrected inventory records

# 5. Executive Overview Dashboard
The Executive Overview dashboard provides a high-level summary of company performance.
## Dashboard content
### Slicers
- Year
- Store
- Category
### KPI cards
- Total Revenue
- Total Profit
- Profit Margin %
- Total Transactions
- Units Sold
- Average Transaction Value
### Visuals
- Monthly Revenue and Profit trend
- Revenue by Store
- Revenue and Profit by Category
- Top 10 Products by Revenue
Image placement: Executive Overview
Take a full-page screenshot with all slicers cleared.
Place it here:

# 6. Inventory and Reorder Dashboard
The Inventory and Reorder dashboard identifies products and stores requiring stock attention.
## Dashboard content
### Slicers
- Store
- Category
- Supplier
- Inventory Status
### KPI cards
- Current Closing Stock
- Inventory Attention Records
- Out of Stock Records
- Stock Shortfall
- Inventory Attention %
- Unique Products Requiring Attention
### Visuals
- Inventory Status distribution
- Inventory Attention by Store
- Stock Shortfall by Category
- Top Suppliers by Inventory Attention
- Detailed Reorder List
Image placement: Inventory dashboard
Take a full-page screenshot with all filters cleared.
Place it here:
# 7. Validated Project Results
The following results were calculated from the cleaned data and validated between PostgreSQL and Power BI.
## Sales performance
<img width="242" height="202" alt="image" src="https://github.com/user-attachments/assets/33d3a080-33f2-4e7a-a0a8-1fc6317c687b" />

# Latest inventory position 
![Uploading image.png…]()

Image placement: validation page
Take a screenshot of the Power BI validation page showing key measures or a validation Matrix.
Place it here:
# 8. Key Findings 
### The main validated findings include:
- FreshMart NZ generated NZ$402,858.70 in Revenue from 12,000 transactions.
- The business generated NZ$97,510.61 in Profit, representing a 24.20% Profit Margin.
- Customers purchased 32,085 units during the reporting period.
- The latest Inventory dataset contains 205 Store-Product records requiring attention.
- There are 5 Out-of-Stock records.
- The total Stock Shortfall is 3,253 units.
- Inventory attention affects 90 unique Products.
- Inventory results are based on the latest available snapshot dated 25 June 2026

# 9. Data Validation Approach
The project was validated at several stages.
### Excel and Power Query
- Checked row counts before and after transformations
- Reviewed missing-value counts
- Confirmed duplicate removal
- Checked mapping-table matches
- Confirmed final clean column structures
- Verified final query row counts
### PostgreSQL
- Checked imported row counts
- Checked primary-key uniqueness
- Checked foreign-key integrity
- Checked numerical constraints
- Checked inventory equations
- Compared cleaning-flag totals
### Power BI
- Compared DAX results with PostgreSQL calculations
- Tested slicer behaviour
- Tested model relationships
- Validated time-intelligence calculations
- Confirmed dashboard totals against SQL
# 10. Future Improvements
Possible future improvements include:
- Automating CSV ingestion
- Moving more cleaning logic into SQL staging tables
- Adding incremental data refresh
- Adding forecast measures
- Adding Customer segmentation
- Adding supplier lead-time risk analysis
- Adding stock-cover and days-of-inventory measures
- Publishing the Power BI report to Power BI Service
- Adding automated data-quality tests
- Adding a dedicated SQL-cleaning version for comparison with Power Query( this part is done)
# 11. Skills Demonstrated
This project demonstrates:
- Excel Table management
- Power Query transformations
- Data profiling
- Missing-value handling
- Duplicate removal
- Mapping-table merges
- Data-quality flags
- Relational database design
- Primary and foreign keys
- PostgreSQL SQL
- CTEs and aggregations
- Analytical views
- Data validation
- Power BI modelling
- DAX measures
- Time intelligence
- Dashboard design
- Business communication
- GitHub project documentation

# 12. Portfolio Summary
I developed an end-to-end retail analytics solution for a fictional New Zealand grocery retailer. I profiled and cleaned six raw datasets in Excel Power Query, created data-quality flags, exported database-ready CSV files, designed a relational PostgreSQL database, wrote validation and business-analysis SQL, and created reusable analytical views. I then built a Power BI data model and developed Executive Overview and Inventory and Reorder dashboards. The final solution reports 12,000 transactions, NZ$402,858.70 in Revenue, NZ$97,510.61 in Profit, and 205 latest inventory records requiring attention.




