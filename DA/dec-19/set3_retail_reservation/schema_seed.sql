drop database if exists retail_db;
create database retail_db;
use retail_db;

create table products (
  product_id int primary key,
  pname varchar(50),
  category varchar(30),
  price decimal(10,2),
  stock int not null,
  check (stock >= 0)
);

create table orders (
  order_id int auto_increment primary key,
  customer varchar(50),
  order_date date,
  status varchar(15) default 'PLACED'
);

create table order_lines (
  line_id int auto_increment primary key,
  order_id int,
  product_id int,
  qty int,
  unit_price decimal(10,2),
  foreign key (order_id) references orders(order_id),
  foreign key (product_id) references products(product_id)
);

insert into products values
(1, 'Laptop', 'Electronics', 50000, 10),
(2, 'Phone', 'Electronics', 20000, 25),
(3, 'Headset', 'Electronics', 2000, 40),
(4, 'Tablet', 'Electronics', 30000, 5),
(5, 'Monitor', 'Electronics', 12000, 15),
(6, 'Desk', 'Furniture', 8000, 8),
(7, 'Chair', 'Furniture', 3000, 20),
(8, 'Shelf', 'Furniture', 2500, 12);

-- old orders for the reports (jan to mar 2026)
insert into orders (customer, order_date) values
('Arun', '2026-01-10'),
('Meena', '2026-01-15'),
('Ravi', '2026-02-05'),
('Divya', '2026-02-20'),
('Kiran', '2026-03-08'),
('Sana', '2026-03-25');

insert into order_lines (order_id, product_id, qty, unit_price) values
(1, 1, 2, 50000), (1, 2, 3, 20000),
(2, 3, 10, 2000), (2, 6, 1, 8000),
(3, 1, 1, 50000), (3, 2, 5, 20000), (3, 4, 2, 30000),
(4, 3, 8, 2000), (4, 7, 4, 3000), (4, 6, 2, 8000),
(5, 1, 3, 50000), (5, 2, 2, 20000), (5, 5, 4, 12000), (5, 8, 3, 2500),
(6, 3, 5, 2000), (6, 4, 1, 30000), (6, 7, 2, 3000), (6, 6, 1, 8000);
