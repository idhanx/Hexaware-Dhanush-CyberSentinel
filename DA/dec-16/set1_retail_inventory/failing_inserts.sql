use retail_db;

-- fail 1: duplicate key (LAP-001 already there)
insert into product (sku, product_name, category_id, supplier_id)
values ('LAP-001', 'Duplicate Laptop', 1, 1);

-- fail 2: missing parent (category 99 does not exist)
insert into product (sku, product_name, category_id, supplier_id)
values ('XXX-001', 'Ghost Product', 99, 1);

-- fail 3: negative quantity
insert into stock (sku, warehouse_id, quantity, reorder_level)
values ('PHN-001', 3, -5, 10);

-- fail 4: null in mandatory column
insert into supplier (supplier_name, supplier_phone)
values ('Kilo Traders', null);
