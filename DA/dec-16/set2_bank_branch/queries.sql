use bank_db;

-- insert a new customer + account
insert into customer (customer_name, address, phone) values ('Kavya Raj', '9 Rose St, Chennai', '9000000011');
insert into account (account_number, customer_id, manager_id, account_type, balance, opened_on)
values ('ACC100011', 11, 1, 'SAVINGS', 2500.00, curdate());

-- update: add interest to one account
select account_number, balance from account where account_number = 'ACC100004';
update account set balance = balance + 100 where account_number = 'ACC100004';
select account_number, balance from account where account_number = 'ACC100004';

-- delete: new account has no txns so it can go
delete from account where account_number = 'ACC100011';
select count(*) as accounts_now from account;

-- delete of an account with txns should fail (restrict)
delete from account where account_number = 'ACC100001';

-- query 1: opened in last quarter (90 days) and balance above 50000
select account_number, account_type, balance, opened_on
from account
where opened_on between date_sub(curdate(), interval 90 day) and curdate()
  and balance > 50000;

-- query 2: IN and OR
select account_number, account_type, balance from account
where manager_id in (1, 2) and (account_type = 'CURRENT' or balance < 1000);

-- query 3: balance between
select account_number, balance from account where balance between 10000 and 60000 order by balance;
