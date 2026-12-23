use bank_db;

-- procedure 1: plain transfer with validation
-- mysql has no try catch so i use exit handler + signal
drop procedure if exists transfer_funds;
delimiter //
create procedure transfer_funds(in p_from int, in p_to int, in p_amt decimal(10,2), in p_fail int)
begin
  declare v_bal decimal(10,2);
  declare v_stat varchar(10);

  -- this is the catch part
  declare exit handler for sqlexception
  begin
    rollback;
    select 'ROLLED BACK' as result;
    resignal;
  end;

  start transaction;

  select balance, status into v_bal, v_stat from accounts where acc_id = p_from for update;

  if v_stat is null then
    signal sqlstate '45000' set message_text = 'from account not found';
  end if;
  if v_stat <> 'ACTIVE' then
    signal sqlstate '45000' set message_text = 'from account is not active';
  end if;
  if v_bal < p_amt then
    signal sqlstate '45000' set message_text = 'insufficient balance';
  end if;

  update accounts set balance = balance - p_amt where acc_id = p_from;

  -- deliberate failure after the debit (task 2)
  if p_fail = 1 then
    signal sqlstate '45000' set message_text = 'deliberate failure after debit';
  end if;

  update accounts set balance = balance + p_amt where acc_id = p_to;

  insert into transactions (acc_id, txn_date, txn_type, amount) values (p_from, curdate(), 'DEBIT', p_amt);
  insert into transactions (acc_id, txn_date, txn_type, amount) values (p_to, curdate(), 'CREDIT', p_amt);

  commit;
  select 'COMMITTED' as result;
end //
delimiter ;

-- test 1: good transfer 101 -> 102 of 1000
select * from accounts;
call transfer_funds(101, 102, 1000, 0);
select * from accounts;

-- test 2: not enough balance
call transfer_funds(102, 101, 99999, 0);

-- test 3: frozen account
call transfer_funds(103, 101, 100, 0);

-- task 2: failure after debit, balances should be same as before
select * from accounts;
call transfer_funds(101, 102, 500, 1);
select * from accounts;

-- task 3: savepoint, rollback only the fee
-- fee is 25, if the fee step fails we undo only the fee and keep the transfer
drop procedure if exists transfer_with_fee;
delimiter //
create procedure transfer_with_fee(in p_from int, in p_to int, in p_amt decimal(10,2), in p_fee decimal(10,2), in p_fee_fail int)
begin
  declare exit handler for sqlexception
  begin
    rollback;
    select 'ALL ROLLED BACK' as result;
    resignal;
  end;

  start transaction;
  update accounts set balance = balance - p_amt where acc_id = p_from;
  update accounts set balance = balance + p_amt where acc_id = p_to;

  savepoint before_fee;
  update accounts set balance = balance - p_fee where acc_id = p_from;
  insert into transactions (acc_id, txn_date, txn_type, amount) values (p_from, curdate(), 'FEE', p_fee);

  -- pretend the fee posting went wrong
  if p_fee_fail = 1 then
    rollback to savepoint before_fee;
    select 'fee undone, transfer kept' as info;
  end if;

  commit;
end //
delimiter ;

select * from accounts;
call transfer_with_fee(101, 102, 200, 25, 1);
select * from accounts;
-- fee rows should not be there, only the transfer moved money
select * from transactions where txn_type = 'FEE';

-- now the same with fee ok
call transfer_with_fee(101, 102, 200, 25, 0);
select * from accounts;
select * from transactions where txn_type = 'FEE';
