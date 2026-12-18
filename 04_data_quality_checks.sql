-- 4: Data Quality Summary


-- Purpose: Consolidate transaction date inconsistencies into one summary row for reporting and Excel analysis.

with number_of_affected_transactions as 
(select count(transaction_id) as affected_transactions
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on and a.opened_on is not null),

number_of_distinct_affected_accounts as
(select count(distinct a.account_id) as affected_accounts
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on and a.opened_on is not null),

maximum_date_discrepancy_in_days as
(select max(a.opened_on::date - t.posted_at::date) as max_days
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at < a.opened_on and a.opened_on is not null),


number_of_transactions_posted_after_closure as
(select count(transaction_id) as affected_transactions_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null),

accounts_affected_after_closure as
(select count(distinct a.account_id) as accounts_affected_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null),

maximum_number_of_days_after_closure as
(select max(t.posted_at::date - a.closed_on::date) as max_days_after_closure
from  transactions t
join accounts a on t.account_id = a.account_id
where t.posted_at > a.closed_on and a.closed_on is not null),


after_closure as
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

both_issues as 
(select before_opening.account_id, 
opened_transac,
closed_transac
from after_closure
join before_opening on after_closure.account_id=before_opening.account_id),

accounts_affected_by_both as
(select count(*) accounts_affected_by_both
from both_issues)


SELECT
number_of_affected_transactions.affected_transactions as transactions_before_opening,
number_of_distinct_affected_accounts.affected_accounts as accounts_before_opening,
maximum_date_discrepancy_in_days.max_days as max_days_before_opening,
number_of_transactions_posted_after_closure.affected_transactions_after_closure as transactions_after_closure,
accounts_affected_after_closure.accounts_affected_after_closure as accounts_after_closure,
maximum_number_of_days_after_closure.max_days_after_closure as max_days_after_closure,
accounts_affected_by_both.accounts_affected_by_both as accounts_with_both_issues
from number_of_affected_transactions
cross join number_of_distinct_affected_accounts
cross join maximum_date_discrepancy_in_days
cross join number_of_transactions_posted_after_closure
cross join accounts_affected_after_closure
cross join maximum_number_of_days_after_closure
cross join accounts_affected_by_both;
