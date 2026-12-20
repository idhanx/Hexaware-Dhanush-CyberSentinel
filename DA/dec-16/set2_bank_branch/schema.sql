-- set 2 bank branch (mysql 8)
drop database if exists bank_db;
create database bank_db;
use bank_db;

create table branch (
    branch_id int auto_increment primary key,
    branch_name varchar(50) not null unique,
    city varchar(50) not null
);

create table manager (
    manager_id int auto_increment primary key,
    manager_name varchar(60) not null,
    branch_id int not null,
    constraint fk_mgr_branch foreign key (branch_id) references branch(branch_id)
        on delete restrict on update cascade
);

create table customer (
    customer_id int auto_increment primary key,
    customer_name varchar(60) not null,
    address varchar(120) not null,
    phone varchar(15) not null unique
);

create table account (
    account_id int auto_increment primary key,
    account_number varchar(12) not null unique,
    customer_id int not null,
    manager_id int not null,
    account_type varchar(10) not null,
    balance decimal(12,2) not null default 0,
    opened_on date not null,
    constraint chk_type check (account_type in ('SAVINGS', 'CURRENT')),
    -- savings cannot go below 0, current accounts can overdraw
    constraint chk_savings_bal check (account_type <> 'SAVINGS' or balance >= 0),
    -- no delete of a customer / manager who still has accounts
    constraint fk_acc_cust foreign key (customer_id) references customer(customer_id)
        on delete restrict on update cascade,
    constraint fk_acc_mgr foreign key (manager_id) references manager(manager_id)
        on delete restrict on update cascade
);

create table bank_txn (
    txn_id int auto_increment primary key,
    account_id int not null,
    txn_type varchar(10) not null,
    amount decimal(12,2) not null,
    txn_date datetime not null default current_timestamp,
    constraint chk_txn_type check (txn_type in ('DEPOSIT', 'WITHDRAW', 'TRANSFER')),
    constraint chk_amount check (amount > 0),
    -- history must stay, so restrict
    constraint fk_txn_acc foreign key (account_id) references account(account_id)
        on delete restrict on update cascade
);
