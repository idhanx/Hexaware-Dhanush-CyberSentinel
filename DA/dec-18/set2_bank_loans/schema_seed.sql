drop database if exists bankloans;
create database bankloans;
use bankloans;

create table branches (
  branch_id int primary key,
  branch_name varchar(30)
);

create table customers (
  customer_id int primary key,
  cust_name varchar(30)
);

create table loans (
  loan_id int primary key,
  customer_id int,
  branch_id int,
  amount decimal(10,2),
  emi decimal(8,2),
  start_date date,
  tenure int,
  foreign key (customer_id) references customers(customer_id),
  foreign key (branch_id) references branches(branch_id)
);

create table repayments (
  repay_id int primary key auto_increment,
  loan_id int,
  paid_date date,
  amount decimal(8,2),
  foreign key (loan_id) references loans(loan_id)
);

create table guarantors (
  guarantor_id int primary key auto_increment,
  loan_id int,
  customer_id int,
  foreign key (loan_id) references loans(loan_id),
  foreign key (customer_id) references customers(customer_id)
);

insert into branches values (1,'Anna Nagar'),(2,'T Nagar'),(3,'Adyar'),(4,'Velachery');
insert into customers values (1,'Arun'),(2,'Bala'),(3,'Chitra'),(4,'Divya'),(5,'Elan'),(6,'Farah');

insert into loans values
(1,1,1,100000,9000,'2025-12-01',12),
(2,1,2,50000,4500,'2026-01-01',12),
(3,2,1,200000,9000,'2025-10-01',24),
(4,3,1,80000,7000,'2026-03-01',12),
(5,4,2,120000,10500,'2026-02-01',12),
(6,5,3,300000,9500,'2025-11-01',36),
(7,2,3,60000,5300,'2026-04-01',12);

insert into repayments (loan_id, paid_date, amount) values
(1,'2025-12-05',9000),(1,'2026-01-05',9000),(1,'2026-02-05',9000),(1,'2026-03-05',9000),(1,'2026-04-05',9000),(1,'2026-06-05',9000),
(2,'2026-01-10',4500),
(3,'2025-10-10',9000),(3,'2025-11-10',9000),(3,'2025-12-10',9000),
(4,'2026-03-05',7000),(4,'2026-04-05',7000),(4,'2026-05-20',7000),
(5,'2026-02-05',10500),(5,'2026-03-05',10500),
(6,'2025-11-05',9500),(6,'2025-12-05',9500),(6,'2026-01-05',9500),(6,'2026-02-05',9500),(6,'2026-03-05',9500),(6,'2026-04-05',9500),(6,'2026-06-01',9500),
(7,'2026-04-10',5300),(7,'2026-04-25',5300);

insert into guarantors (loan_id, customer_id) values (1,3),(3,6),(5,1),(6,3);
