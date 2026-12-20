-- schema and sample data for set 3 (mysql 8)
DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(30) NOT NULL,
    monthly_fee DECIMAL(8,2) NOT NULL,
    data_limit_gb INT NOT NULL
);

CREATE TABLE subscribers (
    sub_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    mobile VARCHAR(12) NOT NULL,
    plan_id INT NOT NULL,
    circle VARCHAR(30) NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
    call_id INT PRIMARY KEY AUTO_INCREMENT,
    sub_id INT NOT NULL,
    record_type VARCHAR(10) NOT NULL,   -- VOICE or DATA
    start_time DATETIME NOT NULL,
    duration_min INT NULL,              -- can be null if not captured
    data_mb DECIMAL(10,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (sub_id) REFERENCES subscribers(sub_id)
);

CREATE TABLE invoices (
    inv_id INT PRIMARY KEY AUTO_INCREMENT,
    sub_id INT NOT NULL,
    inv_date DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    paid_date DATE NULL,                -- null means not paid
    FOREIGN KEY (sub_id) REFERENCES subscribers(sub_id)
);

INSERT INTO plans (plan_name, monthly_fee, data_limit_gb) VALUES
('Basic', 199, 2),
('Standard', 399, 10),
('Premium', 699, 30),
('Unlimited', 999, 100);

INSERT INTO subscribers (name, mobile, plan_id, circle) VALUES
('Arjun', '9000000001', 1, 'Tamil Nadu'),
('Bala', '9000000002', 2, 'Tamil Nadu'),
('Charu', '9000000003', 2, 'Kerala'),
('Dev', '9000000004', 3, 'Karnataka'),
('Eswar', '9000000005', 1, 'Kerala'),
('Fatima', '9000000006', 3, 'Delhi'),
('Gopal', '9000000007', 4, 'Delhi'),
('Hema', '9000000008', 2, 'Karnataka'),
('Imran', '9000000009', 1, 'Tamil Nadu'),
('Jaya', '9000000010', 3, 'Kerala'),
('Kiran', '9000000011', 2, 'Delhi'),
('Lata', '9000000012', 1, 'Karnataka'),
('Mohan', '9000000013', 4, 'Tamil Nadu');

-- subscribers 12 and 13 have no records at all
INSERT INTO call_records (sub_id, record_type, start_time, duration_min, data_mb) VALUES
(1, 'VOICE', '2026-11-03 10:15:00', 12, 0),
(1, 'DATA',  '2026-11-05 20:00:00', 30, 1500),
(1, 'DATA',  '2026-11-18 21:10:00', 20, 900),
(2, 'VOICE', '2026-11-04 09:30:00', 45, 0),
(2, 'DATA',  '2026-11-10 22:00:00', 60, 4000),
(3, 'VOICE', '2026-11-06 18:20:00', 20, 0),
(3, 'DATA',  '2026-11-12 19:00:00', 120, 11000),
(4, 'VOICE', '2026-11-02 11:00:00', 100, 0),
(4, 'DATA',  '2026-11-08 20:30:00', 90, 20000),
(4, 'DATA',  '2026-11-22 21:00:00', 90, 15000),
(5, 'VOICE', '2026-11-07 08:45:00', NULL, 0),
(5, 'DATA',  '2026-11-09 13:00:00', 10, 500),
(6, 'VOICE', '2026-11-11 15:10:00', 60, 0),
(6, 'DATA',  '2026-11-14 20:00:00', 200, 25000),
(7, 'VOICE', '2026-11-13 12:00:00', 30, 0),
(7, 'DATA',  '2026-11-15 19:30:00', 300, 90000),
(8, 'VOICE', '2026-11-16 17:00:00', 15, 0),
(8, 'DATA',  '2026-11-19 20:15:00', 40, 2500),
(9, 'VOICE', '2026-11-17 10:00:00', 5, 0),
(9, 'DATA',  '2026-11-20 14:00:00', 15, 1800),
(9, 'DATA',  '2026-10-20 14:00:00', 20, 3000),
(10, 'VOICE', '2026-11-21 16:30:00', 80, 0),
(10, 'DATA',  '2026-11-23 21:45:00', 100, 12000),
(11, 'DATA',  '2026-11-24 22:30:00', 50, 9000);

INSERT INTO invoices (sub_id, inv_date, due_date, amount, paid_date) VALUES
(1, '2026-10-01', '2026-10-15', 199, '2026-10-10'),
(2, '2026-10-01', '2026-10-15', 399, '2026-10-12'),
(3, '2026-10-01', '2026-10-15', 399, NULL),
(4, '2026-10-01', '2026-10-15', 699, '2026-10-14'),
(1, '2026-11-01', '2026-11-15', 199, '2026-11-20'),
(2, '2026-11-01', '2026-11-15', 399, NULL),
(3, '2026-11-01', '2026-11-15', 799, '2026-11-16'),
(4, '2026-11-01', '2026-11-15', 999, '2026-11-10'),
(6, '2026-11-01', '2026-11-15', 699, NULL),
(7, '2026-11-01', '2026-11-15', 999, '2026-11-14'),
(1, '2026-12-01', '2026-12-15', 199, NULL),
(2, '2026-12-01', '2026-12-15', 399, NULL),
(8, '2026-12-01', '2026-12-15', 399, NULL),
(10, '2026-11-01', '2026-11-15', 699, '2026-11-12'),
(11, '2026-12-01', '2026-12-15', 399, '2026-12-05'),
(9, '2026-11-01', '2026-11-20', 199, NULL);
