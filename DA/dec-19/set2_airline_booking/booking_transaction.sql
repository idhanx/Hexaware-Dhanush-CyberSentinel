use air_db;

-- task 1: booking procedure, check seat, insert booking, update seat in one transaction
drop procedure if exists book_seat;
delimiter //
create procedure book_seat(in p_flight int, in p_seat varchar(4), in p_pax int, in p_fare decimal(10,2))
begin
  declare v_id int;
  declare v_stat varchar(10);

  declare exit handler for sqlexception
  begin
    rollback;
    select 'BOOKING FAILED, ROLLED BACK' as result;
    resignal;
  end;

  start transaction;

  -- lock the seat row so the second customer has to wait
  select seat_id, status into v_id, v_stat
  from seats where flight_id = p_flight and seat_no = p_seat for update;

  if v_id is null then
    signal sqlstate '45000' set message_text = 'seat does not exist';
  end if;
  if v_stat <> 'AVAILABLE' then
    signal sqlstate '45000' set message_text = 'seat already booked';
  end if;

  insert into bookings (flight_id, seat_id, pax_id, fare) values (p_flight, v_id, p_pax, p_fare);
  update seats set status = 'BOOKED' where seat_id = v_id;

  commit;
  select 'BOOKED' as result, p_seat as seat;
end //
delimiter ;

-- test: book 2D, then try again (should fail), then a seat that is not there
call book_seat(2, '2D', 1, 6500);
call book_seat(2, '2D', 2, 6500);
call book_seat(2, '9Z', 2, 6500);

select * from seats where flight_id = 2;
select count(*) as bookings_on_2D from bookings where seat_id = 10;

-- put 2D back so the demos can run again
delete from bookings where seat_id = 10;
update seats set status = 'AVAILABLE' where seat_id = 10;
