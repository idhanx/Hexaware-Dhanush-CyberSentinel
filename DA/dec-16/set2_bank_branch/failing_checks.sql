use bank_db;
-- savings with negative balance, should fail
insert into account (account_number, customer_id, manager_id, account_type, balance, opened_on)
values ('ACC100099', 1, 1, 'SAVINGS', -50, curdate());
-- duplicate account number, should fail
insert into account (account_number, customer_id, manager_id, account_type, balance, opened_on)
values ('ACC100001', 2, 1, 'SAVINGS', 100, curdate());
