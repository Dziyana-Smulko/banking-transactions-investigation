# Banking Transactions Investigation

## 1. Business Context

A Banking Operations Manager requested an investigation into transaction reporting reliability.

The objective was to analyse transaction activity, identify changes in monthly transaction volumes and values, and investigate potential data quality issues that could affect reporting accuracy.

The initial business scenario involved a hypothetical discrepancy: one report showed approximately 3% more transactions than another.

The investigation focused on:
- Understanding transaction data and its structure.
- Analysing transaction volumes and values.
- Validating relationships between database tables.
- Identifying inconsistencies in transaction and account dates.
- Assessing how data quality issues could affect reporting.


## 2. Dataset Overview

The analysis was conducted using a synthetic banking dataset stored in PostgreSQL.

### Database structure

| Table | Number of records | Description |
|---|---:|---|
| transactions | 320,000 | Transaction records |
| accounts | 14,000 | Customer bank accounts |
| customers | 9,000 | Customer information |
| merchants | 800 | Merchant information |
| branches | 40 | Bank branches |

### Dataset characteristics

- **Period:** 1 January 2024 – 31 December 2025
- **Transaction types:** 9
- **Currencies:** EUR, GBP and USD
- **Transaction directions:** Credit and debit

### Currency distribution

| Currency | Transactions | Share |
|---|---:|---:|
| GBP | 203,899 | 63.72% |
| USD | 74,744 | 23.36% |
| EUR | 41,357 | 12.92% |
| **Total** | **320,000** | **100%** |

Transaction values are recorded in their original currencies. No currency conversion was applied during the analysis.

## 3. Transaction Analysis

### Transaction Types and Directions

- Card payments represent the largest share of transaction volume (46.24%).
- Each transaction type has only one direction: credit or debit.
- Within each currency, salary transactions have the highest total amount and average transaction value among all transaction types.
- Transaction values must be analysed separately by currency.

### Currency Distribution

- GBP accounts for 63.72% of all transactions.
- USD accounts for 23.36%.
- EUR accounts for 12.92%.
- No currency conversion was applied.

### Monthly Transaction Activity

- Transaction volume remains relatively stable during most months.
- November and December show increased activity in both 2024 and 2025.
- December has the highest monthly transaction volume in both years.
- The increase is visible across all three currencies in both observed years.

### Data Relationships

- All 320,000 transactions have a matching account record.
- No missing account currency values were found.
- Joining transactions with merchants using INNER JOIN excludes 124,545 records (38.9%) because these transactions have no merchant ID.
- Joining transactions with accounts and customers preserves all 320,000 transaction records without observed row multiplication.

## 4. Data Quality Findings

### JOIN Validation

- INNER JOIN with merchants reduces the transaction count from 320,000 to 195,455.
- The remaining 124,545 transactions have no merchant ID and are excluded from the join.
- LEFT JOIN preserves all transaction records.
- No transaction loss or row multiplication was observed when joining transactions with accounts and customers.

### Transactions Before Account Opening

- 158,889 transactions (49.7% of all records) were posted before their corresponding account opening dates.
- The issue affects 12,703 accounts (90.7% of all accounts).
- The maximum date discrepancy is 729 days.
- Affected accounts appear across all 24 account-opening months.

### Transactions After Account Closure

- 5,027 transactions were posted after their corresponding account closure dates.
- The issue affects 683 accounts.
- The maximum date discrepancy is 687 days.
- All nine transaction types appear in the results.
- Refunds have the highest rate within their transaction type (1.82%). Other categories range from 1.50% to 1.60%.

### Overlap Between Both Issues

- 589 accounts have both types of date inconsistencies: transactions before opening and transactions after closure.


## 5. Key Findings

1. Card payments represent the largest share of transaction volume (46.24%).
2. GBP accounts for the largest share of transaction activity (63.72%).
3. Transaction volume increases in November and December in both observed years.
4. Transactions dated before account opening represent the most widespread date inconsistency, affecting 90.7% of accounts.
5. Transactions dated after account closure affect 683 accounts.
6. There is substantial overlap between the two affected account populations (589 accounts).

## 6. Limitations

- The dataset is synthetic and does not represent actual banking operations.
- The 3% reporting discrepancy is a hypothetical business scenario. No actual Report A and Report B datasets were provided for comparison.
- The cause of the identified date inconsistencies has not been established.
- Transaction values are recorded in EUR, GBP and USD. No currency conversion was applied.
- Two years of data are insufficient to establish a long-term seasonal trend.
- The analysis identifies potential data quality issues but does not confirm their operational or financial impact.


## EXCEL

### Monthly Transaction Activity

- Monthly transaction volume remained relatively stable from January to October, generally ranging between 11,600 and 13,100 transactions.
- Transaction activity increased in November in both years.
- December recorded the highest monthly volume: 18,296 transactions in 2024 and 18,305 in 2025.
- The similar pattern across both years may indicate recurring seasonal activity, although a longer observation period would be needed to confirm this.

### Transaction Volume by Currency

- GBP accounts for the largest share of transaction activity (63.72%), followed by USD (23.36%) and EUR (12.92%).
- All three currencies show increased transaction volumes in November and December.
- Monthly activity follows a similar pattern across all three currencies, with a recurring increase towards the end of the year.

