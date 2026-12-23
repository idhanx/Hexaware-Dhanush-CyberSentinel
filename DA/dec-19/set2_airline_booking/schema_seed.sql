drop database if exists air_db;
create database air_db;
use air_db;

create table flights (
  flight_id int primary key,
  flight_no varchar(10),
  route varchar(20)
);

create table passengers (
  pax_id int primary key,
  pax_name varchar(50)
);

create table seats (
  seat_id int auto_increment primary key,
  flight_id int,
  seat_no varchar(4),
  status varchar(10) not null default 'AVAILABLE',
  foreign key (flight_id) references flights(flight_id)
);

create table bookings (
  booking_id int auto_increment primary key,
  flight_id int,
  seat_id int,
  pax_id int,
  fare decimal(10,2),
  booked_at datetime default now(),
  foreign key (flight_id) references flights(flight_id),
  foreign key (seat_id) references seats(seat_id),
  foreign key (pax_id) references passengers(pax_id)
);

insert into flights values (1, 'HX101', 'CHN-BLR'), (2, 'HX202', 'BLR-DEL');

insert into passengers values
(1, 'Arun'), (2, 'Meena'), (3, 'Ravi'), (4, 'Divya'), (5, 'Kiran'), (6, 'Sana'), (7, 'Vikram'), (8, 'Latha');

-- flight 1 has 6 seats, flight 2 has 4 seats
insert into seats (flight_id, seat_no, status) values
(1, '1A', 'BOOKED'), (1, '1B', 'BOOKED'), (1, '1C', 'BOOKED'), (1, '1D', 'BOOKED'), (1, '1E', 'BOOKED'), (1, '1F', 'AVAILABLE'),
(2, '2A', 'BOOKED'), (2, '2B', 'BOOKED'), (2, '2C', 'BOOKED'), (2, '2D', 'AVAILABLE');

-- seat_id 1..5 are flight 1, 7..9 are flight 2 (6 is 1F, 10 is 2D)
insert into bookings (flight_id, seat_id, pax_id, fare) values
(1, 1, 1, 5000.00),
(1, 2, 2, 7000.00),
(1, 3, 3, 7000.00),
(1, 4, 4, 4000.00),
(1, 5, 5, 5000.00),
(2, 7, 6, 8000.00),
(2, 8, 7, 9000.00),
(2, 9, 8, 8000.00);
