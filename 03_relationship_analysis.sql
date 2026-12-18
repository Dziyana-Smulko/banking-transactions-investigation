-- 03: RELATIONSHIP ANALYSIS

-- 1. Hypothesis : Some transaction types do not require a merchant_id 
-- because they represent internal banking operations or transactions that do not involve a merchant.

select t.transaction_type,
count(*) as total_transactions,
count(t.merchant_id) as transactions_with_merchant,
count(*) - count(t.merchant_id) as transactions_without_merchant,
round(count(t.merchant_id) * 100.0 / count(*),2) as percentage_with_merchant
from transactions t
group by t.transaction_type
order by transactions_without_merchant DESC;

-- Merchant ID availability is fully determined by transaction type. 
-- Six transaction categories have no merchant ID, while card payments, direct debits and refunds consistently contain merchant references. 
-- This pattern suggests that merchant information is not applicable to all transaction types rather than indicating random missing data.


--2. Are there any transactions with the specified merchant_id for which there is no corresponding record in the merchants table?

select count(*) as invalid_merchant_references
from transactions t
left join merchants m on t.merchant_id = m.merchant_id
where t.merchant_id is not null and m.merchant_id is null;

-- The absence of merchant_id doesn’t look like a random error, it depends entirely on the transaction type. 
-- At the same time, all populated references are correct.