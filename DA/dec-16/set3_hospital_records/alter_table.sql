use hospital_db;

-- 1. add column
alter table patient add column insurance_id varchar(20) null;
select patient_id, patient_name, insurance_id from patient limit 3;
update patient set insurance_id = 'INS-1001' where patient_id = 1;
select patient_id, patient_name, insurance_id from patient limit 3;

-- 2. rename table
alter table billing rename to visit_bill;
show tables;
select count(*) as rows_in_renamed from visit_bill;

-- 3. drop constraint (the non negative amount check)
-- a visit without a bill to play with
insert into visit (patient_id, doctor_id, visit_date, diagnosis) values (4, 8, '2026-12-19', 'Test visit');
set @vid = last_insert_id();
-- before: negative amount is blocked
insert into visit_bill (visit_id, bill_amount) values (@vid, -10);
alter table visit_bill drop check chk_bill_amount;
-- after: same insert goes through
insert into visit_bill (visit_id, bill_amount) values (@vid, -10);
select bill_id, visit_id, bill_amount from visit_bill where bill_amount < 0;
