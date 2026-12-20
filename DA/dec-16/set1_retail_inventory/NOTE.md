# Retail Inventory and Product Reviews

Stock sits in one spreadsheet and reviews are free text. Normalise to 3NF, build the tables, and keep reviews in MongoDB.

Files: schema.sql, seed_data.sql, failing_inserts.sql, update_delete.sql, collections.js, er_diagram.md.

## Run

```bash
mysql -u root -p < schema.sql
mysql -u root -p < seed_data.sql
mysql -u root -p < failing_inserts.sql
mysql -u root -p < update_delete.sql
mongosh --file collections.js
```


---

# Set 1 notes

## Normalisation
Original sheet: sku, product name, category, supplier name, supplier phone, warehouse, quantity, reorder level.

- 1NF: every cell has one value already, key is (sku, warehouse).
- 2NF: product name, category, supplier only depend on sku, not on warehouse. So I moved them to product. Quantity and reorder level depend on both sku and warehouse so they stay in stock.
- 3NF: supplier phone depends on supplier name, not on sku (transitive). Made a supplier table. Same for category, and warehouse got its own table too.

Final tables: category, supplier, warehouse, product, stock.

## Anomalies in the original sheet
| type | example |
|---|---|
| insert | cannot add a new supplier until they have at least one product row, cannot add a new warehouse with no stock |
| update | supplier phone is repeated on every product row, so changing it in one row and missing another gives two phone numbers |
| delete | deleting the last row of a supplier also deletes the supplier and its phone number |

## Failing inserts (failing_inserts.sql, real output)
```
ERROR 1062 (23000) at line 4: Duplicate entry 'LAP-001' for key 'product.PRIMARY'
ERROR 1452 (23000) at line 8: Cannot add or update a child row: a foreign key constraint fails (`retail_db`.`product`, CONSTRAINT `fk_prod_cat` FOREIGN KEY (`category_id`) REFERENCES `category` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
ERROR 3819 (HY000) at line 12: Check constraint 'chk_qty' is violated.
ERROR 1048 (23000) at line 16: Column 'supplier_phone' cannot be null
```

## Update and delete (update_delete.sql, real output)
Supplier 3 phone: before 080-4100-3333, after 080-4100-9090.

Discontinued SKUs before delete: LAP-002, MOU-001, STO-001. After delete the same select returns no rows.
Stock rows went from 13 to 10 because stock has ON DELETE CASCADE on sku (LAP-002, MOU-001, STO-001 had one row each). Products went from 12 to 9.

## What goes in MongoDB
- product reviews: free text, different tags per review, grows fast and nobody joins on it much, so a document fits better.
- search activity: write heavy log of what customers searched, no fixed shape and no need for foreign keys.

Stock, suppliers and products stay in MySQL because they need constraints and joins.

## MySQL vs MongoDB operations used
| task | MySQL | MongoDB |
|---|---|---|
| create | create table with constraints | createCollection with $jsonSchema validator |
| insert many | insert into ... values (...),(...) | insertMany([...]) |
| read | select ... where rating >= 4 | find({rating: {$gte: 4}}) |
| update | update ... set ... where | updateOne(filter, {$set: ...}) |
| delete | delete from ... where | deleteOne(filter) |
| validation | check, not null, FK | $jsonSchema (no FK) |

collections.js was only syntax checked (node --check), no mongo server was running here.

## Mongo output (collections.js)

```
reviews with rating >= 4:
[
  {
    sku: 'LAP-001',
    customer: 'Anu',
    rating: 5
  },
  {
    sku: 'PHN-001',
    customer: 'Meena',
    rating: 4
  },
  {
    sku: 'TAB-001',
    customer: 'Sana',
    rating: 5
  },
  {
    sku: 'MON-001',
    customer: 'Vikram',
    rating: 4
  }
]
validation error: Document failed validation
count now: 5
```
