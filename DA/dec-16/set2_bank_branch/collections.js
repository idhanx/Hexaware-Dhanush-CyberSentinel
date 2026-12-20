// mongosh script
use('bank_mongo');

db.activity_logs.drop();

// capped: old logs get overwritten once size or max is reached
db.createCollection('activity_logs', { capped: true, size: 1048576, max: 1000 });

db.activity_logs.insertMany([
  { customer_id: 1, event: 'login', ts: new Date('2026-12-01T09:00:00Z'), device: 'web' },
  { customer_id: 1, event: 'view_balance', ts: new Date('2026-12-01T09:02:00Z'), device: 'web' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-03T18:30:00Z'), device: 'mobile' },
  { customer_id: 2, event: 'login', ts: new Date('2026-12-03T19:00:00Z'), device: 'web' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-05T08:15:00Z'), device: 'mobile' },
  { customer_id: 3, event: 'login', ts: new Date('2026-12-05T10:00:00Z'), device: 'web' },
  { customer_id: 1, event: 'transfer', ts: new Date('2026-12-05T08:20:00Z'), device: 'mobile' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-08T21:10:00Z'), device: 'web' },
  { customer_id: 4, event: 'login', ts: new Date('2026-12-09T11:11:00Z'), device: 'mobile' },
  { customer_id: 1, event: 'logout', ts: new Date('2026-12-08T21:30:00Z'), device: 'web' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-10T07:45:00Z'), device: 'mobile' },
  { customer_id: 2, event: 'failed_login', ts: new Date('2026-12-10T12:00:00Z'), device: 'web' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-12T20:00:00Z'), device: 'web' },
  { customer_id: 5, event: 'login', ts: new Date('2026-12-12T20:30:00Z'), device: 'web' },
  { customer_id: 1, event: 'login', ts: new Date('2026-12-15T09:30:00Z'), device: 'mobile' },
  { customer_id: 3, event: 'view_balance', ts: new Date('2026-12-15T10:00:00Z'), device: 'mobile' },
  { customer_id: 2, event: 'login', ts: new Date('2026-12-16T13:00:00Z'), device: 'mobile' },
  { customer_id: 1, event: 'failed_login', ts: new Date('2026-12-16T13:30:00Z'), device: 'web' },
  { customer_id: 4, event: 'transfer', ts: new Date('2026-12-17T15:00:00Z'), device: 'web' },
  { customer_id: 1, event: 'logout', ts: new Date('2026-12-15T09:50:00Z'), device: 'mobile' }
]);

print('total docs: ' + db.activity_logs.countDocuments());

// last five login events of customer 1
printjson(
  db.activity_logs
    .find({ customer_id: 1, event: 'login' }, { _id: 0 })
    .sort({ ts: -1 })
    .limit(5)
    .toArray()
);
