-- 02: TRANSACTION ANALYSIS


-- =====================================================
-- SECTION 1: JOIN VALIDATION
-- =====================================================


-- 1. Can joining transactions with related tables change the number of transaction records?

select count(*) as joined_rows
from transactions t
join merchants m on t.merchant_id=m.merchant_id;

-- JOIN with merchants ruduces the transaction count from 320.000 to 195.455.
-- Transactions without a merchant_id are excluded. 
-- This represent 38,9% of all transactions.


-- 2. Can joining transactions with accounts and customers change the transaction count?

select count(*) as joined_rows
from customers c
join accounts a on c.customer_id=a.customer_id
join transactions t on a.account_id=t.account_id;

-- Joining customers, accounts and transactions returns the original 320.000 transaction records. 
-- No transaction loss or row multiplication was observed.


-- =====================================================
-- SECTION 2: TRANSACTIONS BEFORE ACCOUNT OPENING
-- =====================================================


-- 3. Can we find examples of transactions recorded before their corresponding account opening dates?

select t.transaction_id, a.account_id, t.posted_at, a.opened_on
from accounts a
join transactions t on a.account_id=t.account_id
where t.posted_at < a.opened_on
order by t.posted_at
limit 10;

-- The first 10 records show transactions posted on 1 January 2024, while their corresponding accounts were opened between 2024 and 2025.
-- These examples show transactions dated before the recorded account opening dates.


-- 4. How many distinct accounts have transactions dated before their recorded opening date?

select count(distinct a.account_id)
from accounts a
join transactions t on a.account_id=t.account_id
where t.posted_at < a.opened_on

-- 12,703 accounts (90.7% of all accounts) have transactions dated before their recorded opening date.
-- The pattern affects most accounts in the dataset, rather than only a small number of isolated accounts.


-- 5. What is the date range of account openings?

select min(opened_on) as earliest_opening,
max(opened_on) as latest_opening
from accounts;

-- Account opening dates range from 1 January 2024 to 31 December 2025.


-- 6. How many accounts with transactions before their opening date are associated with each account opening month?

select count(distinct a.account_id), to_char(opened_on, 'YYYY-MM') as year_month
from transactions t 
join accounts a on t.account_id=a.account_id
where t.posted_at < a.opened_on
group by  to_char(opened_on, 'YYYY-MM')
order by year_month

-- Affected accounts appear across all 24 account-opening months.
-- The issue is not limited to a specific month or period.


-- 7. How many days before the recorded account opening date was each transaction posted?

select max(a.opened_on::date - t.posted_at::date) as difference
from transactions t 
join accounts a on t.account_id=a.account_id
where t.posted_at < a.opened_on

-- At least one transaction was recorded 729 days before its corresponding account's recorded opening date.


-- 8. The accounts and transactions responsible for the 729-day difference (opened_on)

select t.transaction_id,
a.account_id,
t.posted_at,
a.opened_on,
a.opened_on::date - t.posted_at::date as difference
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on
order by difference DESC
limit 10;

-- The results show transactions with the largest differences
-- between posted_at and the recorded account opening date.


-- =====================================================
-- SECTION 3: TRANSACTIONS AFTER ACCOUNT CLOSURE
-- =====================================================


-- 9. Are there transactions recorded after the corresponding account closure date?

select count(transaction_id) as transactions_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null;


-- 10. How many accounts are affected?

select count(distinct a.account_id)
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null;

--5,027 transactions were posted after their corresponding account closure dates.
-- These transactions affected 683 distinct accounts.


-- 11. What is the maximum number of days between an account's closure date and a transaction posted after that date?

select max(t.posted_at::date - a.closed_on::date) as max_days_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null;

-- The maximum difference between the transaction date and the account closure date was 687 days.


-- 12. The accounts and transactions responsible for the 687-day difference (closed_on)

select t.transaction_id, 
a.account_id,
t.posted_at,
a.closed_on,
t.posted_at::date - a.closed_on::date as difference
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null
order by difference desc
limit 5;

-- The results show five transactions with the largest date differences
-- after their corresponding recorded account closure dates.


-- 13. Which transaction types account for the 5,027 transactions recorded after account closure?

select transaction_type,
count(t.transaction_id) as transaction_count
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null
group by transaction_type
order by count(t.transaction_id) desc;

-- Card payments account for 2,362 transactions — approximately 47% of all transactions after closure.
-- Direct debits are second, with 586.
-- All 9 transaction types appear in the results.


-- 14. What percentage of transactions of each type occurred after account closure?

with post_closure as
(select t.transaction_type,
count(t.transaction_id) as total_per_type_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null
group by transaction_type),

all_transactions as
(select t.transaction_type,
count(t.transaction_id) as total_per_type
from transactions t
join accounts a on t.account_id = a.account_id
group by t.transaction_type)

select all_transactions.transaction_type,
total_per_type_after_closure,
total_per_type,
round(total_per_type_after_closure*100.0/nullif(total_per_type,0),2) as percentage
from post_closure
join all_transactions on post_closure.transaction_type=all_transactions.transaction_type
order by percentage desc;

-- Post-closure transactions were identified across all nine transaction types. 
-- Refunds had the highest rate (1.82%), while other categories ranged from 1.50% to 1.60%. 
-- The relatively similar rates suggest that the issue is not isolated to one transaction type.


-- =====================================================
-- SECTION 4: OVERLAP BETWEEN DATE INCONSISTENCIES
-- =====================================================


-- 15. How many distinct accounts have both types of inconsistencies?

with after_closure as
(select a.account_id,
count(t.transaction_id) as closed_transac
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null
group by a.account_id),

before_opening as
(select a.account_id,
count(t.transaction_id) as opened_transac
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on
group by a.account_id),

accounts_affected_by_both as 
(select before_opening.account_id, 
opened_transac,
closed_transac
from after_closure
join before_opening on after_closure.account_id=before_opening.account_id)

select count(*)
from accounts_affected_by_both;

-- 589 accounts have both types of date inconsistencies (transactions before opening and transactions after closure)


-- =====================================================
-- SECTION 5: TRANSACTION TYPES IN DATA QUALITY ISSUES
-- =====================================================


-- 16.  Which transaction types account for the transactions recorded before account opening?

select t.transaction_type,
count(*) as transactions_before_opening,
round(count(*) * 100.0 /sum(count(*)) over(),2) as percentage_of_all_violations
from transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on
group by t.transaction_type
order by transactions_before_opening DESC;

-- Card payments account for the largest share (46.11%) of transactions recorded before account opening.
-- All nine transaction types appear in the results.



-- ##Account Lifecycle and Data Quality Findings##

--Join validation:

-- Joining transactions with merchants using INNER JOIN reduces the record count from 320,000 to 195,455.
-- Transactions without a merchant ID are excluded.
-- Joining transactions with accounts and customers preserves all 320,000 transaction records. No row multiplication was observed.

--Transactions before account opening:

-- 158,889 transactions (49.7% of all records) were posted before their corresponding account opening dates.
-- The issue affects 12,703 accounts (90.7% of all accounts).
-- The maximum date discrepancy is 729 days.
-- Affected accounts appear across all 24 account-opening months.

--Transactions after account closure:

-- 5,027 transactions were posted after their corresponding account closure dates, affecting 683 accounts.
-- The maximum date discrepancy is 687 days.
-- All nine transaction types appear in the results.
-- Refunds have the highest rate within their transaction type (1.82%), while other categories range from 1.50% to 1.60%.

--Overlap between both issues:

-- 589 accounts have both types of date inconsistencies.

--Overall observation:

-- Many transactions are dated outside their corresponding recorded account lifecycle dates.
-- Further investigation is needed to understand the reasons for these differences.



