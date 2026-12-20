# Retail Returns and Refunds

Analyse returns, refunds, products, customers and stores.

Files: schema_seed.sql, advanced_reports.sql, reports.js, output.md, join_subquery_explanation.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < advanced_reports.sql
mongosh --file reports.js
```

## Mongo output (reports.js)

```
pipeline 1
[
  {
    _id: 1,
    store: 'Central',
    reason: 'defect',
    rating: 2,
    comment: 'screen flickers'
  },
  {
    _id: 2,
    store: 'Hilltop',
    reason: 'defect',
    rating: 3,
    comment: 'ok replacement'
  },
  {
    _id: 3,
    store: 'Central',
    reason: 'changed mind'
  },
  {
    _id: 4,
    store: 'Harbour',
    reason: 'defect'
  },
  {
    _id: 5,
    store: 'Hilltop',
    reason: 'wrong item',
    rating: 1,
    comment: 'wrong colour sent'
  },
  {
    _id: 6,
    store: 'Lakeside',
    reason: 'defect',
    rating: 2,
    comment: 'no refund yet'
  },
  {
    _id: 7,
    store: 'Harbour',
    reason: 'changed mind'
  },
  {
    _id: 8,
    store: 'Central',
    reason: 'wrong item'
  }
]
pipeline 2
[
  {
    _id: 3,
    store: 'Central',
    reason: 'changed mind'
  },
  {
    _id: 4,
    store: 'Harbour',
    reason: 'defect'
  },
  {
    _id: 7,
    store: 'Harbour',
    reason: 'changed mind'
  },
  {
    _id: 8,
    store: 'Central',
    reason: 'wrong item'
  }
]
pipeline 3
[
  {
    _id: 'Headset',
    feedbacks: 2,
    avgRating: 1.5
  },
  {
    _id: 'Laptop',
    feedbacks: 2,
    avgRating: 2.5
  }
]
```
