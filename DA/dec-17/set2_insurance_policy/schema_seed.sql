-- schema and sample data for set 2 (mysql 8)
DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE customers (
    cust_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    dob DATE NOT NULL,
    city VARCHAR(30)
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY AUTO_INCREMENT,
    agent_name VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(30) NOT NULL
);

CREATE TABLE policies (
    policy_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_no VARCHAR(20) NOT NULL UNIQUE,
    cust_id INT NOT NULL,
    product_id INT NOT NULL,
    agent_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(15) NOT NULL,   -- ACTIVE, EXPIRED, CANCELLED
    annual_premium DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (cust_id) REFERENCES customers(cust_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);

CREATE TABLE premiums (
    prem_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    paid_date DATE NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    claim_date DATE NOT NULL,
    claim_amount DECIMAL(10,2) NOT NULL,
    approved_amount DECIMAL(10,2) NULL,  -- null if not approved yet
    status VARCHAR(15) NOT NULL,         -- OPEN, REJECTED, SETTLED
    settled_date DATE NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

INSERT INTO customers (name, dob, city) VALUES
('Anil Sharma', '1985-03-12', 'Chennai'),
('Bhavna Rao', '1998-07-01', 'Mumbai'),
('Chandru M', '1962-11-20', 'Madurai'),
('Deepa Nair', '1990-01-15', 'Kochi'),
('Esha Gupta', '2001-05-30', 'Delhi'),
('Farhan Ali', '1975-09-09', 'Hyderabad'),
('Gita Pillai', '1955-02-02', 'Chennai');

INSERT INTO agents (agent_name) VALUES
('Ravi'), ('Suman'), ('Kiran'), ('Latha'), ('Manoj'), ('Nisha');

INSERT INTO products (product_name) VALUES
('Health'), ('Motor'), ('Life'), ('Home');

INSERT INTO policies (policy_no, cust_id, product_id, agent_id, start_date, end_date, status, annual_premium) VALUES
('POL-2025-0001', 1, 1, 1, '2026-01-10', '2027-01-09', 'ACTIVE', 18000),
('POL-2025-0002', 1, 2, 2, '2026-06-01', '2027-05-31', 'ACTIVE', 12000),
('POL-2024-0003', 2, 2, 2, '2025-12-25', '2026-12-24', 'ACTIVE', 9000),
('POL-2023-0004', 3, 3, 3, '2023-03-01', '2043-02-28', 'ACTIVE', 30000),
('POL-2026-0005', 4, 1, 1, '2026-02-15', '2027-02-14', 'ACTIVE', 15000),
('POL-2026-0006', 5, 4, 4, '2026-08-01', '2027-07-31', 'ACTIVE', 6000),
('POL-2022-0007', 6, 3, 5, '2022-04-10', '2042-04-09', 'ACTIVE', 45000),
('POL-2025-0008', 6, 2, 5, '2025-11-05', '2026-11-04', 'EXPIRED', 14000),
('POL-2025-0009', 7, 1, 6, '2025-07-20', '2026-07-19', 'EXPIRED', 22000),
('POL-2026-0010', 7, 1, 6, '2026-07-20', '2027-07-19', 'ACTIVE', 24000),
('POL-2026-0011', 3, 4, 3, '2026-03-12', '2027-03-11', 'ACTIVE', 8000),
('POL-2026-0012', 2, 3, 4, '2026-12-01', '2046-11-30', 'ACTIVE', 20000),
('POL-2026-0013', 4, 2, 1, '2026-04-01', '2026-12-31', 'ACTIVE', 10000),
('POL-2026-0014', 5, 2, 2, '2026-05-10', '2027-05-09', 'CANCELLED', 11000);

INSERT INTO premiums (policy_id, amount, paid_date) VALUES
(1, 18000, '2026-01-10'),
(2, 6000, '2026-06-01'),
(2, 6000, '2026-12-01'),
(3, 9000, '2025-12-25'),
(4, 30000, '2026-03-01'),
(5, 15000, '2026-02-15'),
(6, 3000, '2026-08-01'),
(6, 3000, '2026-11-01'),
(7, 45000, '2026-04-10'),
(8, 14000, '2025-11-05'),
(9, 22000, '2025-07-20'),
(10, 24000, '2026-07-20'),
(11, 8000, '2026-03-12'),
(12, 20000, '2026-12-01'),
(13, 10000, '2026-04-01'),
(14, 5500, '2026-05-10');

INSERT INTO claims (policy_id, claim_date, claim_amount, approved_amount, status, settled_date) VALUES
(3, '2026-02-10', 20000, 18000, 'SETTLED', '2026-02-24'),
(2, '2026-08-05', 8000, NULL, 'REJECTED', NULL),
(1, '2026-04-20', 30000, 27000, 'SETTLED', '2026-05-10'),
(5, '2026-09-12', 12000, NULL, 'OPEN', NULL),
(9, '2026-01-15', 20000, 18000, 'SETTLED', '2026-01-30'),
(6, '2026-10-02', 15000, 12000, 'SETTLED', '2026-10-20'),
(13, '2026-10-18', 10000, NULL, 'OPEN', NULL),
(1, '2026-10-25', 9000, 8000, 'SETTLED', '2026-11-01');
