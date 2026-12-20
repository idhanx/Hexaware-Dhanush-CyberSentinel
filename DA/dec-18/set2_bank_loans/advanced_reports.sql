use bankloans;

-- note: "today" is taken as 2026-06-30 in all queries so the results do not change
-- instalments due = months since start date, max the tenure

-- query 1: loans overdue by more than 3 instalments (left join to repayments)
select l.loan_id, l.customer_id,
  least(l.tenure, timestampdiff(month, l.start_date, '2026-06-30')) as due,
  count(r.repay_id) as paid,
  least(l.tenure, timestampdiff(month, l.start_date, '2026-06-30')) - count(r.repay_id) as overdue
from loans l
left join repayments r on r.loan_id = l.loan_id
group by l.loan_id, l.customer_id, l.tenure, l.start_date
having overdue > 3;

-- query 2: customers with loans in more than one branch (inner join, group)
select c.cust_name, count(distinct l.branch_id) as branches
from customers c
inner join loans l on l.customer_id = c.customer_id
group by c.customer_id, c.cust_name
having count(distinct l.branch_id) > 1;

-- query 3: guarantors who are also borrowers (self join on customers)
select distinct g.cust_name as guarantor
from guarantors gr
inner join customers g on g.customer_id = gr.customer_id
inner join loans l on l.customer_id = g.customer_id
order by g.cust_name;

-- query 4: branches with no loans (left join, null check)
select b.branch_id, b.branch_name
from branches b
left join loans l on l.branch_id = b.branch_id
where l.loan_id is null;

-- query 5: every loan with borrower and branch name (inner join)
select l.loan_id, c.cust_name, b.branch_name, l.amount
from loans l
inner join customers c on c.customer_id = l.customer_id
inner join branches b on b.branch_id = l.branch_id
order by l.loan_id;

-- query 6: customers with no loans (left join, null check)
select c.cust_name
from customers c
left join loans l on l.customer_id = c.customer_id
where l.loan_id is null;

-- query 7: repayments count and total paid per loan (left join)
select l.loan_id, count(r.repay_id) as payments, coalesce(sum(r.amount),0) as total_paid
from loans l
left join repayments r on r.loan_id = l.loan_id
group by l.loan_id
order by l.loan_id;

-- query 8: loans with no guarantor (left join, null check)
select l.loan_id, l.amount
from loans l
left join guarantors g on g.loan_id = l.loan_id
where g.guarantor_id is null;

-- query 9: borrower and guarantor name per loan (customers joined twice)
select l.loan_id, c.cust_name as borrower, g.cust_name as guarantor
from loans l
inner join customers c on c.customer_id = l.customer_id
left join guarantors gr on gr.loan_id = l.loan_id
left join customers g on g.customer_id = gr.customer_id
order by l.loan_id;

-- query 10: loan count and total amount per branch, all branches shown (left join)
select b.branch_name, count(l.loan_id) as loans, coalesce(sum(l.amount),0) as total_amount
from branches b
left join loans l on l.branch_id = b.branch_id
group by b.branch_id, b.branch_name
order by b.branch_id;

-- task 2: exposure above the average

-- query 11: uncorrelated, customers whose total exposure is above the bank wide average loan
select c.cust_name, sum(l.amount) as exposure
from customers c
inner join loans l on l.customer_id = c.customer_id
group by c.customer_id, c.cust_name
having sum(l.amount) > (select avg(amount) from loans);

-- query 12: correlated, exposure in a branch above that branch's average loan
select c.cust_name, l.branch_id, sum(l.amount) as exposure
from loans l
inner join customers c on c.customer_id = l.customer_id
group by c.customer_id, c.cust_name, l.branch_id
having sum(l.amount) > (select avg(x.amount) from loans x where x.branch_id = l.branch_id);

-- task 3: no repayment in last 60 days (cutoff 2026-05-01)

-- query 13: customers with a loan but no repayment in last 60 days, on any of their loans
select c.cust_name
from customers c
where exists (select 1 from loans l where l.customer_id = c.customer_id)
  and not exists (
    select 1 from loans l
    inner join repayments r on r.loan_id = l.loan_id
    where l.customer_id = c.customer_id
      and r.paid_date >= date_sub('2026-06-30', interval 60 day)
  );

-- query 14: same but per loan (loans with no payment in last 60 days)
select l.loan_id, l.customer_id
from loans l
where not exists (
  select 1 from repayments r
  where r.loan_id = l.loan_id and r.paid_date >= date_sub('2026-06-30', interval 60 day)
);

-- task 4: nested subquery

-- query 15: branches whose highest loan is above the average of the branch maximums
select b.branch_name, max(l.amount) as highest
from branches b
inner join loans l on l.branch_id = b.branch_id
group by b.branch_id, b.branch_name
having max(l.amount) > (
  select avg(m.max_amt) from (
    select max(amount) as max_amt from loans group by branch_id
  ) m
);

-- query 16: the average used in query 15 (to check by hand)
select avg(m.max_amt) as avg_of_max
from (select max(amount) as max_amt from loans group by branch_id) m;
