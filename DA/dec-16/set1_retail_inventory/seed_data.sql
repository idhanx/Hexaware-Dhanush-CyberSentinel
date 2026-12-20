use retail_db;

insert into category (category_name) values
('Laptops'), ('Phones'), ('Tablets'), ('Monitors'), ('Keyboards'),
('Mice'), ('Printers'), ('Headphones'), ('Cables'), ('Storage');

insert into supplier (supplier_name, supplier_phone) values
('Alpha Traders', '044-2200-1111'),
('Beta Supplies', '044-2200-2222'),
('Cosmo Distributors', '080-4100-3333'),
('Delta Wholesale', '080-4100-4444'),
('Eagle Imports', '022-6600-5555'),
('Fusion Tech', '022-6600-6666'),
('Global Parts', '011-3300-7777'),
('Helix Sourcing', '011-3300-8888'),
('Indigo Systems', '040-5500-9999'),
('Jupiter Electronics', '040-5500-1010');

insert into warehouse (warehouse_name, city) values
('WH-Chennai', 'Chennai'),
('WH-Bangalore', 'Bangalore'),
('WH-Mumbai', 'Mumbai'),
('WH-Delhi', 'Delhi'),
('WH-Hyderabad', 'Hyderabad'),
('WH-Pune', 'Pune'),
('WH-Kolkata', 'Kolkata'),
('WH-Kochi', 'Kochi'),
('WH-Jaipur', 'Jaipur'),
('WH-Surat', 'Surat');

insert into product (sku, product_name, category_id, supplier_id, status) values
('LAP-001', 'ProBook 14 Laptop', 1, 1, 'ACTIVE'),
('LAP-002', 'ProBook 15 Laptop', 1, 1, 'DISCONTINUED'),
('PHN-001', 'Nova X Phone', 2, 2, 'ACTIVE'),
('PHN-002', 'Nova Lite Phone', 2, 2, 'ACTIVE'),
('TAB-001', 'Slate 10 Tablet', 3, 3, 'ACTIVE'),
('MON-001', 'ViewMax 24 Monitor', 4, 4, 'ACTIVE'),
('KEY-001', 'ClickPro Keyboard', 5, 5, 'ACTIVE'),
('MOU-001', 'GlideMouse Wireless', 6, 5, 'DISCONTINUED'),
('PRN-001', 'JetPrint 200 Printer', 7, 6, 'ACTIVE'),
('HDP-001', 'BassBoom Headphones', 8, 7, 'ACTIVE'),
('CAB-001', 'HDMI Cable 2m', 9, 8, 'ACTIVE'),
('STO-001', 'SwiftDrive 1TB SSD', 10, 9, 'DISCONTINUED');

insert into stock (sku, warehouse_id, quantity, reorder_level) values
('LAP-001', 1, 25, 10),
('LAP-002', 1, 4, 5),
('PHN-001', 2, 60, 20),
('PHN-002', 3, 8, 15),
('TAB-001', 4, 30, 10),
('MON-001', 5, 12, 10),
('KEY-001', 6, 100, 25),
('MOU-001', 7, 3, 10),
('PRN-001', 8, 9, 5),
('HDP-001', 9, 45, 15),
('CAB-001', 10, 200, 50),
('STO-001', 2, 6, 10),
('LAP-001', 2, 14, 10);
