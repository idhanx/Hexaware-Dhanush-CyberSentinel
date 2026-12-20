# Logistics Shipment Analysis

Shipments across hubs, carriers, customers and delivery events.

Files: schema_seed.sql, advanced_reports.sql, reports.js, output.md, join_choice_note.md.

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
    cost: 500,
    eventCount: 3,
    events: [
      'PICKED',
      'IN_TRANSIT',
      'DELIVERED'
    ]
  },
  {
    _id: 2,
    cost: 700,
    eventCount: 2,
    events: [
      'PICKED',
      'DELIVERED'
    ]
  },
  {
    _id: 3,
    cost: 650,
    eventCount: 0,
    events: []
  },
  {
    _id: 4,
    cost: 400,
    eventCount: 0,
    events: []
  },
  {
    _id: 5,
    cost: 900,
    eventCount: 0,
    events: []
  },
  {
    _id: 6,
    cost: 300,
    eventCount: 0,
    events: []
  },
  {
    _id: 7,
    cost: 800,
    eventCount: 0,
    events: []
  },
  {
    _id: 8,
    cost: 600,
    eventCount: 0,
    events: []
  },
  {
    _id: 9,
    cost: 450,
    eventCount: 1,
    events: [
      'PICKED'
    ]
  },
  {
    _id: 10,
    cost: 550,
    eventCount: 0,
    events: []
  },
  {
    _id: 11,
    cost: 350,
    eventCount: 0,
    events: []
  },
  {
    _id: 12,
    cost: 750,
    eventCount: 0,
    events: []
  },
  {
    _id: 13,
    cost: 200,
    eventCount: 0,
    events: []
  }
]
pipeline 2
[
  {
    _id: 1,
    name: 'Acme Steel',
    shipments: 5,
    totalCost: 3000
  },
  {
    _id: 2,
    name: 'Birla Fabs',
    shipments: 3,
    totalCost: 1750
  },
  {
    _id: 3,
    name: 'Crown Infra',
    shipments: 2,
    totalCost: 1400
  },
  {
    _id: 4,
    name: 'Delta Works',
    shipments: 1,
    totalCost: 450
  },
  {
    _id: 5,
    name: 'Eagle Tubes',
    shipments: 1,
    totalCost: 350
  },
  {
    _id: 6,
    name: 'Zenith Metals',
    shipments: 0,
    totalCost: 0
  }
]
pipeline 3
[
  {
    _id: 'FastLine',
    shipments: 3,
    avgDelay: 3,
    maxDelay: Long('4')
  },
  {
    _id: 'RoadKing',
    shipments: 4,
    avgDelay: 2.25,
    maxDelay: Long('4')
  },
  {
    _id: 'BlueDart Lite',
    shipments: 5,
    avgDelay: 0.2,
    maxDelay: Long('1')
  }
]
```
