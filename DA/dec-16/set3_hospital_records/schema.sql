-- set 3 hospital (mysql 8)
drop database if exists hospital_db;
create database hospital_db;
use hospital_db;

create table department (
    dept_id int auto_increment primary key,
    dept_name varchar(50) not null unique
);

create table doctor (
    doctor_id int auto_increment primary key,
    doctor_name varchar(60) not null,
    dept_id int not null,
    constraint fk_doc_dept foreign key (dept_id) references department(dept_id)
        on delete restrict on update cascade
);

create table patient (
    patient_id int auto_increment primary key,
    patient_name varchar(60) not null,
    address varchar(120) not null,
    phone varchar(15) not null
);

create table visit (
    visit_id int auto_increment primary key,
    patient_id int not null,
    doctor_id int not null,
    visit_date date not null,
    diagnosis varchar(100) not null,
    prescription varchar(150),
    -- mysql does not allow curdate() in check, so only a lower limit
    constraint chk_visit_date check (visit_date >= '2000-01-01'),
    constraint fk_visit_pat foreign key (patient_id) references patient(patient_id)
        on delete restrict on update cascade,
    constraint fk_visit_doc foreign key (doctor_id) references doctor(doctor_id)
        on delete restrict on update cascade
);

create table billing (
    bill_id int auto_increment primary key,
    visit_id int not null unique,
    bill_amount decimal(10,2) not null,
    status varchar(10) not null default 'Open',
    constraint chk_bill_amount check (bill_amount >= 0),
    constraint chk_bill_status check (status in ('Open', 'Paid', 'Cancelled')),
    constraint fk_bill_visit foreign key (visit_id) references visit(visit_id)
        on delete cascade on update cascade
);
