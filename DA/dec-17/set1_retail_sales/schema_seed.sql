-- schema and sample data for set 1 (mysql 8)
DROP DATABASE IF EXISTS retail_db;
CREATE DATABASE retail_db;
USE retail_db;

CREATE TABLE customers (
    cust_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(30) NOT NULL,
    email VARCHAR(60) NULL
);

CREATE TABLE products (
    prod_id INT PRIMARY KEY AUTO_INCREMENT,
    pname VARCHAR(50) NOT NULL,
    category VARCHAR(30) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    cust_id INT NOT NULL,
    order_date DATE NOT NULL,
    rating INT NULL,   -- feedback rating, null if customer did not rate
    FOREIGN KEY (cust_id) REFERENCES customers(cust_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    prod_id INT NOT NULL,
    qty INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) AS (qty * unit_price) STORED,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (prod_id) REFERENCES products(prod_id)
);

CREATE TABLE payments (
    pay_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    pay_date DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers (name, city, email) VALUES
('Arun Kumar', 'Chennai', 'arun@mail.com'),
('Priya Nair', 'Kochi', 'priya@mail.com'),
('Rahul Verma', 'Delhi', 'rahul@mail.com'),
('Sneha Rao', 'Chennai', NULL),
('Karthik S', 'Bangalore', 'karthik@mail.com'),
('Meena Iyer', 'Chennai', 'meena@mail.com'),
('Vikram Singh', 'Delhi', NULL),
('Divya Menon', 'Kochi', 'divya@mail.com');

INSERT INTO products (pname, category, price) VALUES
('Laptop', 'Electronics', 55000),
('Mouse', 'Electronics', 500),
('Keyboard', 'Electronics', 1200),
('Office Chair', 'Furniture', 6500),
('Notebook', 'Stationery', 60),
('Pen Pack', 'Stationery', 120);

INSERT INTO orders (cust_id, order_date, rating) VALUES
(1, '2026-10-03', 5),
(1, '2026-10-15', NULL),
(2, '2026-10-15', 4),
(3, '2026-10-28', NULL),
(1, '2026-11-02', 3),
(4, '2026-11-02', NULL),
(5, '2026-11-10', 4),
(2, '2026-11-20', NULL),
(1, '2026-11-25', 5),
(6, '2026-12-01', 4),
(3, '2026-12-01', NULL),
(2, '2026-12-05', 5),
(5, '2026-12-05', NULL),
(6, '2026-12-12', 2);

INSERT INTO order_items (order_id, prod_id, qty, unit_price) VALUES
(1, 1, 1, 55000), (1, 2, 2, 500),
(2, 4, 1, 6500), (2, 5, 10, 60),
(3, 3, 1, 1200), (3, 2, 1, 500),
(4, 1, 1, 55000),
(5, 6, 5, 120), (5, 5, 3, 60),
(6, 3, 2, 1200),
(7, 4, 1, 6500), (7, 2, 1, 500),
(8, 6, 10, 120),
(9, 3, 1, 1200), (9, 6, 2, 120),
(10, 4, 2, 6500),
(11, 2, 1, 500), (11, 3, 1, 1200),
(12, 1, 1, 55000),
(13, 5, 20, 60),
(14, 6, 5, 120), (14, 2, 1, 500);

-- payments, orders 6 and 13 are not paid
INSERT INTO payments (order_id, amount, pay_date) VALUES
(1, 56000, '2026-10-03'),
(2, 7100, '2026-10-16'),
(3, 1700, '2026-10-15'),
(4, 55000, '2026-10-30'),
(5, 780, '2026-11-03'),
(7, 7000, '2026-11-10'),
(8, 1200, '2026-11-21'),
(9, 1440, '2026-11-25'),
(10, 13000, '2026-12-02'),
(11, 1700, '2026-12-01'),
(12, 55000, '2026-12-06'),
(14, 1100, '2026-12-12');
