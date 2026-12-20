# Bank Loan Portfolio

The credit team studies loans, customers, branches, repayments and guarantors.

Files: schema_seed.sql, advanced_reports.sql, reports.js, output.md, join_selection_note.md.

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
    branch: 'Anna Nagar',
    amount: 100000,
    customer: 'Arun'
  },
  {
    _id: 2,
    branch: 'T Nagar',
    amount: 50000,
    customer: 'Arun'
  },
  {
    _id: 3,
    branch: 'Anna Nagar',
    amount: 200000,
    customer: 'Bala'
  },
  {
    _id: 4,
    branch: 'Anna Nagar',
    amount: 80000,
    customer: 'Chitra'
  },
  {
    _id: 5,
    branch: 'T Nagar',
    amount: 120000,
    customer: 'Divya'
  },
  {
    _id: 6,
    branch: 'Adyar',
    amount: 300000,
    customer: 'Elan'
  },
  {
    _id: 7,
    branch: 'Adyar',
    amount: 60000,
    customer: 'Bala'
  },
  {
    _id: 8,
    branch: 'Adyar',
    amount: 10000,
    customer: 'Farah'
  }
]
pipeline 2
[
  {
    _id: 1,
    branch: 'Anna Nagar',
    amount: 100000,
    payments: 2,
    totalPaid: 18000
  },
  {
    _id: 2,
    branch: 'T Nagar',
    amount: 50000,
    payments: 1,
    totalPaid: 4500
  },
  {
    _id: 3,
    branch: 'Anna Nagar',
    amount: 200000,
    payments: 1,
    totalPaid: 9000
  },
  {
    _id: 4,
    branch: 'Anna Nagar',
    amount: 80000,
    payments: 2,
    totalPaid: 14000
  },
  {
    _id: 5,
    branch: 'T Nagar',
    amount: 120000,
    payments: 0,
    totalPaid: 0
  },
  {
    _id: 6,
    branch: 'Adyar',
    amount: 300000,
    payments: 1,
    totalPaid: 9500
  },
  {
    _id: 7,
    branch: 'Adyar',
    amount: 60000,
    payments: 0,
    totalPaid: 0
  },
  {
    _id: 8,
    branch: 'Adyar',
    amount: 10000,
    payments: 0,
    totalPaid: 0
  }
]
pipeline 3
[
  {
    _id: 1,
    branch: 'Anna Nagar',
    lastPaid: ISODate('2026-06-05T00:00:00.000Z'),
    lastAmount: 9000
  },
  {
    _id: 2,
    branch: 'T Nagar',
    lastPaid: ISODate('2026-01-10T00:00:00.000Z'),
    lastAmount: 4500
  },
  {
    _id: 3,
    branch: 'Anna Nagar',
    lastPaid: ISODate('2025-12-10T00:00:00.000Z'),
    lastAmount: 9000
  },
  {
    _id: 4,
    branch: 'Anna Nagar',
    lastPaid: ISODate('2026-05-20T00:00:00.000Z'),
    lastAmount: 7000
  },
  {
    _id: 5,
    branch: 'T Nagar'
  },
  {
    _id: 6,
    branch: 'Adyar',
    lastPaid: ISODate('2026-06-01T00:00:00.000Z'),
    lastAmount: 9500
  },
  {
    _id: 7,
    branch: 'Adyar'
  },
  {
    _id: 8,
    branch: 'Adyar'
  }
]
```
