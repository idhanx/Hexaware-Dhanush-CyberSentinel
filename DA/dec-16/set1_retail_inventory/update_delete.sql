use retail_db;

-- task 4: fix supplier phone
-- before
select supplier_id, supplier_name, supplier_phone from supplier where supplier_id = 3;
update supplier set supplier_phone = '080-4100-9090' where supplier_id = 3;
-- after
select supplier_id, supplier_name, supplier_phone from supplier where supplier_id = 3;

-- remove discontinued skus
-- before
select sku, product_name, status from product where status = 'DISCONTINUED';
select count(*) as stock_rows_before from stock;
delete from product where status = 'DISCONTINUED';
-- after
select sku, product_name, status from product where status = 'DISCONTINUED';
select count(*) as stock_rows_after from stock;
select count(*) as products_left from product;
