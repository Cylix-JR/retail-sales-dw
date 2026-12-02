# RetailSalesDW

A star schema data warehouse for Nigerian retail sales, built with SQL Server and SSIS and reported in a five-page Power BI dashboard.

## Business question
Which regions, stores, products and customer segments drive revenue, and how did sales change over the first half of 2024?

## Dataset
5,000 retail transactions from January to June 2024 across 5 stores, 8 customers and 8 products in Nigeria. Source: Provided as a learning assignment. The data's origin is not verified, so treat the figures as illustrative.

## Data model
A star schema with one fact table and four dimensions. Scripts are in `RetailSales.sql`.

| Table | Type | Purpose |
|---|---|---|
| FactSales | Fact | One row per transaction: units sold and sales amount |
| DimCustomer | Dimension | Customer details, including gender and age group |
| DimProduct | Dimension | Product, category and brand |
| DimStore | Dimension | Store, city and region |
| DimDate | Dimension | Day, month, quarter and year |

## ETL (SSIS)
1. Source data is loaded into staging.
2. The four dimensions are loaded first.
3. FactSales is loaded last, with lookups to the dimension keys.

Screenshots: `ssis-control-flow.png`, `ssis-dim-customer-dataflow.png`, `ssis-fact-sales-dataflow.png`

## Key findings
- Total revenue was about ₦27M from 5,000 transactions and about 53K units over six months.
- The SW region earned the most revenue, followed by NC and NW. SW also has 3 of the 5 stores.
- Sales peaked in March and fell towards June, so Q1 outperformed Q2.
- Electronics was the top category by revenue, and Laptop Pro 15 was the best-selling product of the 8.
- GadgetHub Kano had the most orders (988). Revenue was similar across all 5 stores.
- Lagos was the highest-earning city, followed by Abuja and Kano.
- The 25-34 age group spent the most, and female customers slightly outspent male customers.

## Dashboard
Pages: Sales, Product, Customer, Store and Key Insights.

![Dashboard](dashboard.png)

## Tools
SQL Server (SSMS), SSIS (Visual Studio), Power BI Desktop, DAX

## Limitations
- The data was supplied as an assignment and may be synthetic, so the findings demonstrate the analysis method, not real business performance.
- The dataset covers six months, so the decline after March can't be confirmed as seasonality.
- It has only 8 customers and 8 products, so customer and product findings are illustrative.
- Regional results partly reflect store count, since SW has 3 of the 5 stores.
