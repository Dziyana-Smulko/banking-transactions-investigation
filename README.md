# Banking Transactions Investigation

## 1. Project Overview

This project focuses on analysing banking transactions and checking the reliability of transaction data.

The analysis was completed using SQL, Excel and Power BI. The main goal was to understand transaction activity, identify patterns and find data quality issues that could affect reporting.

## 2. Business Context

A Banking Operations Manager requested an investigation into transaction reporting reliability.

The initial business scenario included a possible 3% difference between reports. The project investigates transaction data to identify potential issues, but it does not confirm this difference or prove that an actual reporting error occurred.

## 3. Dataset Overview

The project uses a synthetic banking dataset with five tables:

- Transactions – 320,000 records.
- Accounts – 14,000 records.
- Customers – 9,000 records.
- Merchants – 800 records.
- Branches – 40 records.

The dataset covers the period from January 2024 to December 2025.

Transactions include different types, such as card payments, transfers, direct debits, ATM withdrawals, salaries, fees and refunds.

The dataset contains three currencies: GBP, EUR and USD. Transaction amounts in different currencies are analysed separately because they cannot be directly added together.

## 4. Tools & Technologies

- **PostgreSQL** – data exploration, SQL queries, transaction analysis and data quality checks.
- **Excel** – additional analysis, calculations and data preparation.
- **Power BI** – interactive dashboard and data visualisation.

## 5. Analysis Process

The project was completed in several stages:

1. Data exploration – checking table structures, record counts and unique identifiers.
2. Transaction analysis – analysing transaction types, monthly activity, values and currencies.
3. Relationship analysis – checking relationships between transactions, accounts, customers and merchants.
4. Data quality checks – identifying transactions dated before account opening or after account closure.
5. Excel analysis – preparing additional tables and comparing transaction results with external economic data.
6. Power BI – creating a dashboard to present the main findings.

## 6. Key Findings

- Transaction activity was generally stable during the analysed period.
- December had the highest number of transactions in both years.
- November also showed an increase in transaction activity.
- Card payments represented the largest share of all transactions.
- Transaction amounts and activity differed across currencies and countries.
- Joining merchant data reduced the number of available transaction records because not all transactions had a matching merchant record.

## 7. Data Quality Findings

The analysis identified two main data quality issues:

- **Transactions before account opening:** 158,889 transactions (49.7%) were dated before the related account opening date. These records affected 12,703 accounts.
- **Transactions after account closure:** 5,027 transactions were dated after the related account closure date. These records affected 683 accounts.
- **Both issues:** 589 accounts were affected by both conditions.

These findings indicate inconsistencies in the synthetic dataset. Their causes are not known, and they should not be treated as confirmed errors in a real banking system.

## 8. Power BI Dashboard

The Power BI report contains three pages:

- **Transaction Overview** – transaction activity, types, values and currencies.
- **Data Quality** – transactions before account opening and after account closure.
- **Executive Summary** – the main results and key indicators of the investigation.

## 9. Project Structure

The project is organised into five folders:

- `01_sql` – SQL queries used in the analysis.
- `02_data_for_excel` – CSV files with query results.
- `03_reports` – Excel analysis and investigation summary.
- `04_power-bi` – Power BI dashboard.
- `05_screenshots` – screenshots of the dashboard.

## 10. Limitations

- The dataset is synthetic and does not represent real customer or bank transactions.
- The analysis cannot confirm the initial 3% reporting difference.
- The reasons for the identified data quality issues are unknown.
- Transaction amounts in different currencies cannot be directly compared without currency conversion.
- The findings are based on the available dataset and its structure.

## 11. Dataset Source

The dataset was obtained from SQL Shed:

[Banking Transactions SQL Practice Dataset](https://sqlshed.com/practice-datasets/banking-transactions/)

The dataset is synthetic and contains no real customer or banking information.

The CSV files in this repository contain selected query results used for additional analysis. The original database files are not included in the repository.
