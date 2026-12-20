use bank_db;

insert into branch (branch_name, city) values
('Anna Nagar', 'Chennai'), ('T Nagar', 'Chennai'), ('Indiranagar', 'Bangalore'), ('Koramangala', 'Bangalore');

insert into manager (manager_name, branch_id) values
('Suresh Kumar', 1), ('Lakshmi Iyer', 2), ('Rohit Shetty', 3), ('Divya Rao', 4);

insert into customer (customer_name, address, phone) values
('Arun Prakash', '12 Gandhi St, Chennai', '9000000001'),
('Bhavna Shah', '45 Lake Rd, Chennai', '9000000002'),
('Charan Reddy', '7 MG Road, Bangalore', '9000000003'),
('Deepa Nair', '88 Park Ave, Bangalore', '9000000004'),
('Eshwar Rao', '3 Temple St, Chennai', '9000000005'),
('Farah Khan', '19 Hill View, Bangalore', '9000000006'),
('Gopal Das', '56 Main Rd, Chennai', '9000000007'),
('Hema Latha', '23 Beach Rd, Chennai', '9000000008'),
('Imran Ali', '101 Brigade Rd, Bangalore', '9000000009'),
('Jaya Menon', '14 Garden St, Chennai', '9000000010');

-- opened_on is relative to today so the "last quarter" query always works
insert into account (account_number, customer_id, manager_id, account_type, balance, opened_on) values
('ACC100001', 1, 1, 'SAVINGS', 15000.00, date_sub(curdate(), interval 400 day)),
('ACC100002', 2, 2, 'SAVINGS', 82000.00, date_sub(curdate(), interval 30 day)),
('ACC100003', 3, 3, 'CURRENT', 120000.00, date_sub(curdate(), interval 60 day)),
('ACC100004', 4, 4, 'SAVINGS', 4500.00, date_sub(curdate(), interval 20 day)),
('ACC100005', 5, 1, 'CURRENT', -2000.00, date_sub(curdate(), interval 200 day)),
('ACC100006', 6, 3, 'SAVINGS', 56000.00, date_sub(curdate(), interval 85 day)),
('ACC100007', 7, 2, 'SAVINGS', 31000.00, date_sub(curdate(), interval 120 day)),
('ACC100008', 8, 1, 'SAVINGS', 99000.00, date_sub(curdate(), interval 10 day)),
('ACC100009', 9, 4, 'CURRENT', 250000.00, date_sub(curdate(), interval 5 day)),
('ACC100010', 10, 2, 'SAVINGS', 700.00, date_sub(curdate(), interval 700 day));

insert into bank_txn (account_id, txn_type, amount, txn_date) values
(1, 'DEPOSIT', 5000.00, '2026-10-01 10:00:00'),
(2, 'DEPOSIT', 40000.00, '2026-10-03 11:30:00'),
(3, 'WITHDRAW', 10000.00, '2026-10-05 14:15:00'),
(4, 'DEPOSIT', 1500.00, '2026-10-06 09:45:00'),
(5, 'WITHDRAW', 2000.00, '2026-10-07 16:20:00'),
(6, 'TRANSFER', 6000.00, '2026-10-09 12:00:00'),
(7, 'DEPOSIT', 8000.00, '2026-10-10 10:10:00'),
(8, 'DEPOSIT', 50000.00, '2026-10-11 13:40:00'),
(9, 'WITHDRAW', 25000.00, '2026-10-12 15:55:00'),
(10, 'DEPOSIT', 300.00, '2026-10-13 17:05:00');
