-- BANKING TRANSACTIONS INVESTIGATION
-- 01: Data Exploration
--
-- Objective:
-- Understand the transaction data structure and validate the reliability of transaction records.
--------------------------------------------------------


-- =====================================================
-- SECTION 1: TRANSACTION DATA STRUCTURE
-- =====================================================


-- 1. Does each transaction have a unique identifier?

select count(*) as total_rows,
count (transaction_id) AS non_null_ids,
count (distinct transaction_id) AS unique_ids
from transactions;

--Yes, both unique transaction id and total rows have same number of rows: 320.000


-- 2. Which transaction types make up the largest share of all transactions?

select transaction_type, 
count(*) as transaction_volume_per_type,
sum(count(*))over() as transaction_volume_overall,
round(count(*)*100.0/nullif(sum(count(*)) over(),0),2) as percentage_share
from transactions
group by transaction_type
order by percentage_share desc;

-- Card payments are the most common transaction type, accounting for 46.24% of all transactions.
-- Direct debits are the second most common type (11.92%).
-- Each remaining transaction type represents less than 10% of total volume.


-- 3. Does each transaction type correspond to a single transaction direction?

select transaction_type,
count(distinct direction) as direction_count
from transactions
group by transaction_type;

-- Each transaction type has only one direction (debit or credit). No differences were found.


-- =====================================================
-- SECTION 2: TRANSACTION VALUE ANALYSIS
-- =====================================================


-- 4. Which transaction types have the highest total transaction value?

select transaction_type,
t.direction,
a.currency,
count(t.transaction_id) as transaction_volume,
sum(t.amount) as transaction_value,
round(avg(t.amount),2) as avg_per_transaction
from transactions t
join accounts a on t.account_id = a.account_id
group by transaction_type, direction, a.currency
order by a.currency, transaction_value desc;

-- Salary transactions have the highest total transaction value and average transaction value in each currency.
-- Card payments have the highest transaction volume, but their average transaction value is much lower.
-- Transaction values are analysed separately by currency because no currency conversion has been applied.


-- 5. What are the total recorded credit and debit amounts?

select a.currency,
t.direction,
sum(t.amount) as total_amount
from transactions t
join accounts a on t.account_id = a.account_id
group by a.currency, t.direction
order by a.currency, t.direction;


-- =====================================================
-- SECTION 3: CURRENCY DISTRIBUTION
-- =====================================================


-- 6. How are transactions distributed across currencies?

select currency,
count(transaction_id) as transaction_volume, 
sum(amount) as transaction_value,
round(avg(amount),2) as avg_transaction_value,
sum(count(transaction_id)) over() as overall_transaction_volume,
round(count(transaction_id)*100.0/nullif(sum(count(transaction_id)) over(),0),2) as percentage_share
from transactions t
join accounts a on t.account_id=a.account_id
group by currency;

-- Transactions are recorded in 3 currencies: EUR, GBP, USD. GBP accounts for the largest share of transaction volume (63,72%).
-- Transaction values should be analysed separately by currency, as no currency conversion has been applied.


-- =====================================================
-- SECTION 4: ACCOUNT RELATIONSHIP VALIDATION
-- =====================================================


-- 7. Are there transactions without a matching account?

select *
from transactions t
left join accounts a on t.account_id=a.account_id
where a.account_id is null;
 
-- No unmatched transactions were found.

select *
from transactions t
left join accounts a on t.account_id=a.account_id
where a.currency is null;

-- No missing currency values were found.


-- =====================================================
-- SECTION 5: TRANSACTION PERIOD AND MONTHLY ACTIVITY
-- =====================================================


-- 8. What period does the dataset cover?

select min(posted_at) as first_transaction,
max(posted_at) as last_transaction
from transactions t;

-- dataset coverage : 2 years of data (from 1 January 2024 to 31 December 2025)


-- 9. How many transactions were recorded each month?

select to_char(posted_at, 'YYYY-MM') as year_month,
count(transaction_id) as transaction_volume
from transactions t
group by to_char(posted_at, 'YYYY-MM')
order by year_month asc;

--Transaction volume remains relatively stable during most months, generally around 12,000–13,000 transactions.
-- A noticeable increase occurs towards the end of each observed year,
-- with the highest monthly volumes recorded in December.


-- 10. Does the increase in transaction volume during November and December occur across all currencies?

select to_char(posted_at, 'YYYY-MM') as year_month,
currency,
count(transaction_id) as transaction_volume,
sum(amount) as transaction_value
from transactions t
join accounts a on t.account_id=a.account_id
group by to_char(posted_at, 'YYYY-MM'), currency
order by year_month, currency asc;

-- The increase in transaction volume during November and December
-- is visible across all three currencies (EUR, GBP and USD).
-- This indicates that the increase is not limited to transactions
-- denominated in a single currency.


