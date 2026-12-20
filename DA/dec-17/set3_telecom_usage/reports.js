// mongodb pipelines for usage events (mongosh)
// run: mongosh --port 27017 reports.js
db = db.getSiblingDB("telecom_db");

// sample data, times are in UTC
db.usage_events.drop();
db.usage_events.insertMany([
  { subId: 1, tower: "TWR-101", type: "DATA", startedAt: new Date("2026-11-05T09:10:00Z"), sessionMin: 30, mb: 1500 },
  { subId: 2, tower: "TWR-101", type: "VOICE", startedAt: new Date("2026-11-05T09:40:00Z"), sessionMin: 45, mb: 0 },
  { subId: 3, tower: "TWR-102", type: "DATA", startedAt: new Date("2026-11-05T09:55:00Z"), sessionMin: 120, mb: 11000 },
  { subId: 4, tower: "TWR-101", type: "VOICE", startedAt: new Date("2026-11-05T10:05:00Z"), sessionMin: 100, mb: 0 },
  { subId: 5, tower: "TWR-103", type: "VOICE", startedAt: new Date("2026-11-05T10:30:00Z"), sessionMin: 8, mb: 0 },
  { subId: 6, tower: "TWR-102", type: "DATA", startedAt: new Date("2026-11-05T10:50:00Z"), sessionMin: 60, mb: 4000 },
  { subId: 7, tower: "TWR-104", type: "DATA", startedAt: new Date("2026-11-05T11:15:00Z"), sessionMin: 90, mb: 20000 },
  { subId: 8, tower: "TWR-101", type: "VOICE", startedAt: new Date("2026-11-05T11:20:00Z"), sessionMin: 12, mb: 0 },
  { subId: 9, tower: "TWR-103", type: "DATA", startedAt: new Date("2026-11-05T12:00:00Z"), sessionMin: 15, mb: 1800 },
  { subId: 10, tower: "TWR-101", type: "DATA", startedAt: new Date("2026-11-05T12:30:00Z"), sessionMin: 40, mb: 2500 },
  { subId: 11, tower: "TWR-102", type: "VOICE", startedAt: new Date("2026-11-05T12:45:00Z"), sessionMin: 6, mb: 0 },
  { subId: 1, tower: "TWR-103", type: "VOICE", startedAt: new Date("2026-11-05T13:10:00Z"), sessionMin: 10, mb: 0 },
  { subId: 2, tower: "TWR-104", type: "DATA", startedAt: new Date("2026-11-05T13:25:00Z"), sessionMin: 50, mb: 9000 },
  { subId: 3, tower: "TWR-101", type: "VOICE", startedAt: new Date("2026-11-05T14:00:00Z"), sessionMin: 20, mb: 0 },
  { subId: 4, tower: "TWR-102", type: "DATA", startedAt: new Date("2026-11-05T14:20:00Z"), sessionMin: 90, mb: 15000 },
  { subId: 6, tower: "TWR-101", type: "VOICE", startedAt: new Date("2026-11-05T14:40:00Z"), sessionMin: 30, mb: 0 },
  { subId: 7, tower: "TWR-101", type: "DATA", startedAt: new Date("2026-11-05T14:50:00Z"), sessionMin: 100, mb: 12000 },
  { subId: 8, tower: "TWR-103", type: "VOICE", startedAt: new Date("2026-11-05T09:20:00Z"), sessionMin: 15, mb: 0 }
]);

// pipeline 1 : hourly usage
print("hourly usage");
db.usage_events.aggregate([
  { $match: { startedAt: { $gte: new Date("2026-11-05T00:00:00Z"), $lt: new Date("2026-11-06T00:00:00Z") } } },
  { $group: { _id: { $hour: { date: "$startedAt", timezone: "UTC" } }, events: { $sum: 1 }, totalMb: { $sum: "$mb" } } },
  { $sort: { _id: 1 } }
]).forEach(d => print(JSON.stringify(d)));

// pipeline 2 : average session length
print("average session length by type");
db.usage_events.aggregate([
  { $match: { sessionMin: { $gt: 0 } } },
  { $group: { _id: "$type", sessions: { $sum: 1 }, avgMin: { $avg: "$sessionMin" } } },
  { $project: { sessions: 1, avgMin: { $round: ["$avgMin", 2] } } },
  { $sort: { _id: 1 } }
]).forEach(d => print(JSON.stringify(d)));

// pipeline 3 : busiest cell tower
print("busiest tower");
db.usage_events.aggregate([
  { $match: { type: { $in: ["VOICE", "DATA"] } } },
  { $group: { _id: "$tower", events: { $sum: 1 }, totalMb: { $sum: "$mb" } } },
  { $sort: { events: -1, _id: 1 } },
  { $limit: 1 }
]).forEach(d => print(JSON.stringify(d)));
