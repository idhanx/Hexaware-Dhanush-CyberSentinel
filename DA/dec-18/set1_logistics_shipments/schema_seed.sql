drop database if exists logistics;
create database logistics;
use logistics;

create table hubs (
  hub_id int primary key,
  hub_name varchar(30),
  city varchar(30)
);

create table carriers (
  carrier_id int primary key,
  carrier_name varchar(30)
);

create table customers (
  customer_id int primary key,
  cust_name varchar(30)
);

create table employees (
  emp_id int primary key,
  emp_name varchar(30),
  supervisor_id int null,
  hub_id int,
  foreign key (supervisor_id) references employees(emp_id),
  foreign key (hub_id) references hubs(hub_id)
);

create table shipments (
  ship_id int primary key,
  customer_id int null,
  carrier_id int,
  origin_hub_id int,
  dest_hub_id int,
  ship_date date,
  promised_date date,
  delivered_date date null,
  cost decimal(8,2),
  foreign key (customer_id) references customers(customer_id),
  foreign key (carrier_id) references carriers(carrier_id),
  foreign key (origin_hub_id) references hubs(hub_id),
  foreign key (dest_hub_id) references hubs(hub_id)
);

create table delivery_events (
  event_id int primary key auto_increment,
  ship_id int,
  event_type varchar(20),
  event_time datetime,
  hub_id int,
  foreign key (ship_id) references shipments(ship_id)
);

insert into hubs values (1,'Chennai Hub','Chennai'),(2,'Mumbai Hub','Mumbai'),(3,'Delhi Hub','Delhi'),(4,'Kolkata Hub','Kolkata');
insert into carriers values (1,'FastLine'),(2,'BlueDart Lite'),(3,'RoadKing');
insert into customers values (1,'Acme Steel'),(2,'Birla Fabs'),(3,'Crown Infra'),(4,'Delta Works'),(5,'Eagle Tubes'),(6,'Zenith Metals');
insert into employees values
(1,'Asha',null,1),(2,'Ravi',1,1),(3,'Meena',1,2),(4,'Kiran',2,1),(5,'Joe',3,2),(6,'Tara',3,3);

insert into shipments values
(1,1,1,1,2,'2026-01-02','2026-01-05','2026-01-09',500),
(2,1,1,1,3,'2026-01-03','2026-01-06','2026-01-07',700),
(3,1,2,2,4,'2026-01-04','2026-01-08','2026-01-08',650),
(4,1,2,3,1,'2026-01-05','2026-01-09','2026-01-10',400),
(5,2,1,1,2,'2026-01-06','2026-01-09','2026-01-13',900),
(6,2,2,2,3,'2026-01-07','2026-01-10','2026-01-10',300),
(7,3,3,2,3,'2026-01-08','2026-01-12','2026-01-16',800),
(8,3,3,3,2,'2026-01-09','2026-01-13','2026-01-14',600),
(9,4,1,1,2,'2026-01-10','2026-01-13',null,450),
(10,2,2,2,4,'2026-01-11','2026-01-15','2026-01-15',550),
(11,5,3,3,1,'2026-01-12','2026-01-16','2026-01-19',350),
(12,1,3,1,2,'2026-01-13','2026-01-17','2026-01-18',750),
(13,null,2,1,2,'2026-01-14','2026-01-16','2026-01-16',200);

insert into delivery_events (ship_id,event_type,event_time,hub_id) values
(1,'PICKED','2026-01-02 09:00:00',1),(1,'IN_TRANSIT','2026-01-04 11:00:00',1),(1,'DELIVERED','2026-01-09 15:00:00',2),
(2,'PICKED','2026-01-03 09:30:00',1),(2,'DELIVERED','2026-01-07 12:00:00',3),
(3,'PICKED','2026-01-04 10:00:00',2),(3,'DELIVERED','2026-01-08 16:00:00',4),
(4,'PICKED','2026-01-05 10:00:00',3),(4,'DELIVERED','2026-01-10 10:00:00',1),
(5,'PICKED','2026-01-06 08:00:00',1),(5,'IN_TRANSIT','2026-01-09 08:00:00',1),(5,'DELIVERED','2026-01-13 14:00:00',2),
(6,'PICKED','2026-01-07 08:00:00',2),(6,'DELIVERED','2026-01-10 17:00:00',3),
(7,'PICKED','2026-01-08 08:00:00',2),(7,'IN_TRANSIT','2026-01-12 08:00:00',2),(7,'DELIVERED','2026-01-16 11:00:00',3),
(8,'PICKED','2026-01-09 08:00:00',3),(8,'DELIVERED','2026-01-14 11:00:00',2),
(9,'PICKED','2026-01-10 08:00:00',1),
(10,'PICKED','2026-01-11 08:00:00',2),(10,'DELIVERED','2026-01-15 09:00:00',4),
(11,'PICKED','2026-01-12 08:00:00',3),(11,'DELIVERED','2026-01-19 09:00:00',1),
(12,'PICKED','2026-01-13 08:00:00',1),(12,'DELIVERED','2026-01-18 09:00:00',2);
