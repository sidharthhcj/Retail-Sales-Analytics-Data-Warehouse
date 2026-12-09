

# Retail Sales Analytics & Data Warehouse

## Project Overview
This project focuses on building a Retail Sales Data Warehouse and an interactive Business Intelligence dashboard using SQL Server and Power BI.

The project uses retail transaction data containing 541,909 records to analyze sales performance and generate meaningful business insights.

## Project Screenshots

### Power BI Dashboard
![Retail Sales Dashboard](dashboard.png)

### Star Schema Diagram
![Retail Star Schema](star.png)

## Technologies Used
- SQL Server 2025 Express
- SQL Server Management Studio (SSMS)
- Power BI Desktop
- DAX
- CSV Dataset

## Project Implementation

### 1. Data Loading
- Imported the retail CSV dataset into SQL Server.
- Created a staging table for raw data.

### 2. SQL Business Analysis
- Total records and unique customers.
- Total and monthly revenue.
- Country-wise revenue analysis.
- Top 10 selling products.
- Top customers by revenue.
- Monthly and yearly sales trends.
- Customer ranking and repeat customer analysis.
- Window functions, CTEs and aggregations.

### 3. Data Warehouse Design
Designed a Star Schema consisting of:
- FactSales
- DimCustomer
- DimProduct
- DimDate
- DimCountry

The FactSales table stores sales transactions, while dimension tables provide descriptive business information.

### 4. Power BI Dashboard
Created an interactive Retail Sales Analytics dashboard featuring:
- Total Revenue KPI Card
- Monthly Revenue Trend
- Country-wise Revenue Analysis
- Year Slicer
- Dark Theme Dashboard Design

## Key Results
- Source Records: 541,909
- Unique Customers: 4,372
- Countries: 38
- FactSales Records: 541,909

## Project Objective
To understand the complete data analytics workflow, from raw data ingestion and SQL transformations to dimensional data modelling and interactive Power BI reporting.

