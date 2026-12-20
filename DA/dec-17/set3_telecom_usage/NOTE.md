# Telecom Usage and Billing Reporting

Usage and billing summaries from subscribers, plans, call_records and invoices.

Files: schema_seed.sql, reports.sql, reports.js, output.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < reports.sql
mongosh --file reports.js
```

