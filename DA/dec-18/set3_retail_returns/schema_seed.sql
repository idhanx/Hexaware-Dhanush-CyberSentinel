drop database if exists retailreturns;
create database retailreturns;
use retailreturns;

create table stores (
  store_id int primary key,
  store_name varchar(30),
  region varchar(20)
);

create table employees (
  emp_id int primary key,
  emp_name varchar(30),
  manager_id int null,
  store_id int,
  foreign key (manager_id) references employees(emp_id),
  foreign key (store_id) references stores(store_id)
);

create table customers (
  customer_id int primary key,
  cust_name varchar(30)
);

create table products (
  product_id int primary key,
  product_name varchar(30)
);

create table sales (
  sale_id int primary key,
  product_id int,
  customer_id int,
  store_id int,
  qty int,
  foreign key (product_id) references products(product_id),
  foreign key (customer_id) references customers(customer_id),
  foreign key (store_id) references stores(store_id)
);

create table returns (
  return_id int primary key,
  sale_id int,
  product_id int,
  customer_id int,
  store_id int,
  qty int,
  reason varchar(20),
  foreign key (sale_id) references sales(sale_id)
);

-- return_id is null for a goodwill refund that is not linked to any return
create table refunds (
  refund_id int primary key,
  return_id int null,
  amount decimal(8,2),
  foreign key (return_id) references returns(return_id)
);

create table returns_feedback (
  fb_id int primary key,
  return_id int,
  rating int,
  comment varchar(60),
  foreign key (return_id) references returns(return_id)
);

insert into stores values (1,'Central','North'),(2,'Hilltop','North'),(3,'Harbour','South'),(4,'Lakeside','South'),(5,'Desert Point','West');
insert into employees values (1,'Gita',null,1),(2,'Hari',1,1),(3,'Indu',1,2),(4,'Jai',3,2),(5,'Kavi',3,3),(6,'Lata',2,4);
insert into customers values (1,'Mohan'),(2,'Nisha'),(3,'Omar'),(4,'Priya'),(5,'Quinn'),(6,'Rhea');
insert into products values (1,'Laptop'),(2,'Phone'),(3,'Headset'),(4,'Cable'),(5,'Bag');

insert into sales values
(1,1,1,1,10),(2,1,2,2,10),(3,2,1,1,20),(4,2,3,3,30),(5,3,2,2,15),
(6,3,4,4,15),(7,4,3,3,60),(8,4,5,1,40),(9,5,4,4,10);

insert into returns values
(1,1,1,1,1,3,'defect'),(2,2,1,2,2,1,'defect'),(3,3,2,1,1,2,'changed mind'),(4,4,2,3,3,2,'defect'),
(5,5,3,2,2,4,'wrong item'),(6,6,3,4,4,2,'defect'),(7,7,4,3,3,5,'changed mind'),(8,8,4,5,1,4,'wrong item');

insert into refunds values
(1,1,1500),(2,2,500),(3,3,400),(4,4,400),(5,5,600),(6,7,100),(7,null,100);

insert into returns_feedback values
(1,1,2,'screen flickers'),(2,2,3,'ok replacement'),(3,5,1,'wrong colour sent'),(4,6,2,'no refund yet');

-- refund total per store, used by the any / all queries
create view store_refunds as
select s.store_id, s.store_name, s.region, coalesce(sum(f.amount),0) as total_refund
from stores s
left join returns r on r.store_id = s.store_id
left join refunds f on f.return_id = r.return_id
group by s.store_id, s.store_name, s.region;
