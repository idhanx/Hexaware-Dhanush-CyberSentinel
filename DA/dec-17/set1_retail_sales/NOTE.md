# Retail Sales Reporting

Daily and monthly reports from orders, order_items, customers and products.

Files: schema_seed.sql, reports.sql, reports.js, output.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < reports.sql
mongosh --file reports.js
```

