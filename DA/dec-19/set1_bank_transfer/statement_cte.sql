use bank_db;

-- monthly statement for account 101, january 2026
-- cte gets the month rows, row_number gives the order, lag gives previous balance
with month_txn as (
  select txn_id, acc_id, txn_date, txn_type, amount,
         case when txn_type = 'CREDIT' then amount else -amount end as signed_amt
  from transactions
  where acc_id = 101
    and txn_date >= '2026-01-01' and txn_date < '2026-02-01'
),
running as (
  select *,
         row_number() over (order by txn_date, txn_id) as rn,
         sum(signed_amt) over (order by txn_date, txn_id) as balance_after
  from month_txn
)
select rn, txn_date, txn_type, amount, balance_after,
       lag(balance_after, 1, 0) over (order by rn) as prev_balance
from running
order by rn;
