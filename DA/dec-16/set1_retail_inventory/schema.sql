-- set 1 retail inventory (mysql 8)
drop database if exists retail_db;
create database retail_db;
use retail_db;

create table category (
    category_id int auto_increment primary key,
    category_name varchar(50) not null unique
);

create table supplier (
    supplier_id int auto_increment primary key,
    supplier_name varchar(80) not null unique,
    supplier_phone varchar(20) not null
);

create table warehouse (
    warehouse_id int auto_increment primary key,
    warehouse_name varchar(50) not null unique,
    city varchar(50) not null
);

create table product (
    sku varchar(10) primary key,
    product_name varchar(100) not null,
    category_id int not null,
    supplier_id int not null,
    status varchar(15) not null default 'ACTIVE',
    constraint chk_status check (status in ('ACTIVE', 'DISCONTINUED')),
    constraint fk_prod_cat foreign key (category_id) references category(category_id)
        on delete restrict on update cascade,
    constraint fk_prod_sup foreign key (supplier_id) references supplier(supplier_id)
        on delete restrict on update cascade
);

-- quantity is per product per warehouse
create table stock (
    sku varchar(10) not null,
    warehouse_id int not null,
    quantity int not null default 0,
    reorder_level int not null default 10,
    primary key (sku, warehouse_id),
    constraint chk_qty check (quantity >= 0),
    constraint chk_reorder check (reorder_level >= 0),
    constraint fk_stock_prod foreign key (sku) references product(sku)
        on delete cascade on update cascade,
    constraint fk_stock_wh foreign key (warehouse_id) references warehouse(warehouse_id)
        on delete restrict on update cascade
);
