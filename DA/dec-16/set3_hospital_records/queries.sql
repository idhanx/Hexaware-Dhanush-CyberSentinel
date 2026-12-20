use hospital_db;

-- default status check: no status given, should become Open
insert into visit (patient_id, doctor_id, visit_date, diagnosis) values (2, 8, '2026-12-18', 'Back pain');
insert into billing (visit_id, bill_amount) values (13, 650.00);
select bill_id, visit_id, bill_amount, status from billing where visit_id = 13;

-- update
update billing set status = 'Paid' where visit_id = 13;
update patient set phone = '9100000099' where patient_id = 5;
select patient_id, patient_name, phone from patient where patient_id = 5;

-- delete a visit (its bill goes too, cascade)
delete from visit where visit_id = 13;
select count(*) as visits_left from visit;
select count(*) as bills_left from billing;

-- patients who visited in november 2026
select p.patient_name, v.visit_date, v.diagnosis
from patient p join visit v on v.patient_id = p.patient_id
where v.visit_date like '2026-11%'
order by v.visit_date;

-- doctors of cardiology
select d.doctor_name, dp.dept_name
from doctor d join department dp on dp.dept_id = d.dept_id
where dp.dept_name like 'Cardio%';

-- doctors whose name starts with Dr. B or department has 'ics' in it
select d.doctor_name, dp.dept_name
from doctor d join department dp on dp.dept_id = d.dept_id
where d.doctor_name like 'Dr. B%' or dp.dept_name like '%ics';

-- failing ones
insert into billing (visit_id, bill_amount) values (12, 100);
insert into billing (visit_id, bill_amount) values (11, -50);
insert into visit (patient_id, doctor_id, visit_date, diagnosis) values (1, 1, '1990-01-01', 'Old date');
