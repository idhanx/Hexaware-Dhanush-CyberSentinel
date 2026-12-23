drop database if exists bank_db;
create database bank_db;
use bank_db;

create table accounts (
  acc_id int primary key,
  holder varchar(50),
  balance decimal(10,2) not null,
  status varchar(10) not null,
  check (balance >= 0)
);

create table transactions (
  txn_id int auto_increment primary key,
  acc_id int,
  txn_date date,
  txn_type varchar(10),
  amount decimal(10,2),
  foreign key (acc_id) references accounts(acc_id)
);

insert into accounts values
(101, 'Arun', 5000.00, 'ACTIVE'),
(102, 'Meena', 2000.00, 'ACTIVE'),
(103, 'Ravi', 1500.00, 'FROZEN');

-- january transactions for account 101
insert into transactions (acc_id, txn_date, txn_type, amount) values
(101, '2026-01-02', 'CREDIT', 3000.00),
(101, '2026-01-05', 'DEBIT', 500.00),
(101, '2026-01-10', 'CREDIT', 1500.00),
(101, '2026-01-20', 'DEBIT', 1000.00),
(102, '2026-01-03', 'CREDIT', 2000.00);
