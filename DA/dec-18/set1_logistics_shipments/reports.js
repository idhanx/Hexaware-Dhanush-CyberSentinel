// run with: mongosh reports.js   (mongodb 8.0)
db = db.getSiblingDB("logistics");
db.dropDatabase();

db.customers.insertMany([
  { _id: 1, name: "Acme Steel" }, { _id: 2, name: "Birla Fabs" }, { _id: 3, name: "Crown Infra" },
  { _id: 4, name: "Delta Works" }, { _id: 5, name: "Eagle Tubes" }, { _id: 6, name: "Zenith Metals" }
]);
db.carriers.insertMany([
  { _id: 1, name: "FastLine" }, { _id: 2, name: "BlueDart Lite" }, { _id: 3, name: "RoadKing" }
]);
db.shipments.insertMany([
  { _id: 1, customerId: 1, carrierId: 1, origin: 1, dest: 2, promised: new Date("2026-01-05"), delivered: new Date("2026-01-09"), cost: 500 },
  { _id: 2, customerId: 1, carrierId: 1, origin: 1, dest: 3, promised: new Date("2026-01-06"), delivered: new Date("2026-01-07"), cost: 700 },
  { _id: 3, customerId: 1, carrierId: 2, origin: 2, dest: 4, promised: new Date("2026-01-08"), delivered: new Date("2026-01-08"), cost: 650 },
  { _id: 4, customerId: 1, carrierId: 2, origin: 3, dest: 1, promised: new Date("2026-01-09"), delivered: new Date("2026-01-10"), cost: 400 },
  { _id: 5, customerId: 2, carrierId: 1, origin: 1, dest: 2, promised: new Date("2026-01-09"), delivered: new Date("2026-01-13"), cost: 900 },
  { _id: 6, customerId: 2, carrierId: 2, origin: 2, dest: 3, promised: new Date("2026-01-10"), delivered: new Date("2026-01-10"), cost: 300 },
  { _id: 7, customerId: 3, carrierId: 3, origin: 2, dest: 3, promised: new Date("2026-01-12"), delivered: new Date("2026-01-16"), cost: 800 },
  { _id: 8, customerId: 3, carrierId: 3, origin: 3, dest: 2, promised: new Date("2026-01-13"), delivered: new Date("2026-01-14"), cost: 600 },
  { _id: 9, customerId: 4, carrierId: 1, origin: 1, dest: 2, promised: new Date("2026-01-13"), delivered: null, cost: 450 },
  { _id: 10, customerId: 2, carrierId: 2, origin: 2, dest: 4, promised: new Date("2026-01-15"), delivered: new Date("2026-01-15"), cost: 550 },
  { _id: 11, customerId: 5, carrierId: 3, origin: 3, dest: 1, promised: new Date("2026-01-16"), delivered: new Date("2026-01-19"), cost: 350 },
  { _id: 12, customerId: 1, carrierId: 3, origin: 1, dest: 2, promised: new Date("2026-01-17"), delivered: new Date("2026-01-18"), cost: 750 },
  { _id: 13, customerId: null, carrierId: 2, origin: 1, dest: 2, promised: new Date("2026-01-16"), delivered: new Date("2026-01-16"), cost: 200 }
]);
db.delivery_events.insertMany([
  { shipId: 1, type: "PICKED", time: new Date("2026-01-02T09:00:00Z") },
  { shipId: 1, type: "IN_TRANSIT", time: new Date("2026-01-04T11:00:00Z") },
  { shipId: 1, type: "DELIVERED", time: new Date("2026-01-09T15:00:00Z") },
  { shipId: 2, type: "PICKED", time: new Date("2026-01-03T09:30:00Z") },
  { shipId: 2, type: "DELIVERED", time: new Date("2026-01-07T12:00:00Z") },
  { shipId: 9, type: "PICKED", time: new Date("2026-01-10T08:00:00Z") }
]);

// pipeline 1: shipments with their delivery events
// shipment 13 has no events so it gets an empty array (like a left join)
print("pipeline 1");
printjson(db.shipments.aggregate([
  { $lookup: { from: "delivery_events", localField: "_id", foreignField: "shipId", as: "events" } },
  { $project: { _id: 1, cost: 1, eventCount: { $size: "$events" }, events: "$events.type" } },
  { $sort: { _id: 1 } }
]).toArray());

// pipeline 2: customers with their shipments (customer 6 gets an empty array)
print("pipeline 2");
printjson(db.customers.aggregate([
  { $lookup: { from: "shipments", localField: "_id", foreignField: "customerId", as: "ships" } },
  { $project: { name: 1, shipments: { $size: "$ships" }, totalCost: { $sum: "$ships.cost" } } },
  { $sort: { _id: 1 } }
]).toArray());

// pipeline 3: carriers with delay statistics (delay in days, only delivered shipments)
print("pipeline 3");
printjson(db.carriers.aggregate([
  { $lookup: { from: "shipments", localField: "_id", foreignField: "carrierId", as: "ships" } },
  { $unwind: "$ships" },
  { $match: { "ships.delivered": { $ne: null } } },
  { $project: {
      name: 1,
      delay: { $dateDiff: { startDate: "$ships.promised", endDate: "$ships.delivered", unit: "day" } }
  } },
  { $group: { _id: "$name", shipments: { $sum: 1 }, avgDelay: { $avg: "$delay" }, maxDelay: { $max: "$delay" } } },
  { $sort: { avgDelay: -1 } }
]).toArray());
