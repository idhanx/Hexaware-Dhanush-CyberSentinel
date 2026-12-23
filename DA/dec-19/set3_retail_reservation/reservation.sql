use retail_db;

-- task 1: place order with 2 lines, reserve stock first
drop procedure if exists place_order;
delimiter //
create procedure place_order(in p_cust varchar(50), in p1 int, in q1 int, in p2 int, in q2 int)
begin
  declare v_oid int;

  declare exit handler for sqlexception
  begin
    rollback;
    select 'ORDER FAILED, ROLLED BACK' as result;
    resignal;
  end;

  start transaction;

  -- line 1 stock. the where stock >= qty makes sure we never go below zero
  update products set stock = stock - q1 where product_id = p1 and stock >= q1;
  if row_count() = 0 then
    signal sqlstate '45000' set message_text = 'not enough stock for line 1';
  end if;

  update products set stock = stock - q2 where product_id = p2 and stock >= q2;
  if row_count() = 0 then
    signal sqlstate '45000' set message_text = 'not enough stock for line 2';
  end if;

  insert into orders (customer, order_date) values (p_cust, curdate());
  set v_oid = last_insert_id();

  insert into order_lines (order_id, product_id, qty, unit_price)
    select v_oid, p1, q1, price from products where product_id = p1;
  insert into order_lines (order_id, product_id, qty, unit_price)
    select v_oid, p2, q2, price from products where product_id = p2;

  commit;
  select 'ORDER PLACED' as result, v_oid as order_id;
end //
delimiter ;

-- before
select product_id, pname, stock from products where product_id in (2, 3, 4);
select count(*) as orders_before from orders;

-- good order, phone x3 and headset x5
call place_order('Latha', 2, 3, 3, 5);
select product_id, pname, stock from products where product_id in (2, 3, 4);

-- bad order, headset x2 is fine but tablet x9 is too much (stock is 5)
-- headset stock was already reduced in this transaction so it must come back
call place_order('Vikram', 3, 2, 4, 9);
select product_id, pname, stock from products where product_id in (2, 3, 4);
select count(*) as orders_after from orders;
select count(*) as lines_total from order_lines;

-- payment failed, release the stock for the good order (order 7)
-- (only to show release, i update stock back and cancel it)
start transaction;
update products p join order_lines l on l.product_id = p.product_id
   set p.stock = p.stock + l.qty where l.order_id = 7;
update orders set status = 'CANCELLED' where order_id = 7;
commit;
select product_id, pname, stock from products where product_id in (2, 3, 4);

-- task 2: products with stock below the average of their category
select p.product_id, p.pname, p.category, p.stock
from products p
where p.stock < (select avg(p2.stock) from products p2 where p2.category = p.category)
order by p.category, p.stock;
