use bank_db;
-- drop vs truncate vs delete on a test table

drop table if exists test_log;
create table test_log (id int auto_increment primary key, note varchar(30)) engine=InnoDB;
insert into test_log (note) values ('a'), ('b'), ('c'), ('d'), ('e');

-- 1. delete + rollback
select 'delete test' as step;
start transaction;
delete from test_log;
select count(*) as rows_inside_txn from test_log;
rollback;
select count(*) as rows_after_rollback from test_log;

-- delete for real, then insert, see the id
delete from test_log;
insert into test_log (note) values ('after delete');
select * from test_log;

-- 2. truncate + rollback
select 'truncate test' as step;
insert into test_log (note) values ('x'), ('y');
start transaction;
truncate table test_log;
rollback;
select count(*) as rows_after_truncate_rollback from test_log;
insert into test_log (note) values ('after truncate');
select * from test_log;

-- 3. drop + rollback
select 'drop test' as step;
start transaction;
drop table test_log;
rollback;
select * from test_log;
