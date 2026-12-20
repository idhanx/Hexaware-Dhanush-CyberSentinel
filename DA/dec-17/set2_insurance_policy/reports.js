// mongodb pipelines for claims notes (mongosh)
// run: mongosh --port 27017 reports.js
db = db.getSiblingDB("insurance_db");

// sample data
db.claims_notes.drop();
db.claims_notes.insertMany([
  { claimNo: "CLM-1", policyNo: "POL-2024-0003", status: "SETTLED", damageCategory: "Collision", filedOn: new Date("2026-02-10"), settledOn: new Date("2026-02-24"), notes: ["front bumper damaged", "garage bill attached"] },
  { claimNo: "CLM-2", policyNo: "POL-2025-0002", status: "REJECTED", damageCategory: "Theft", filedOn: new Date("2026-08-05"), settledOn: null, notes: ["no police report"] },
  { claimNo: "CLM-3", policyNo: "POL-2025-0001", status: "SETTLED", damageCategory: "Hospitalisation", filedOn: new Date("2026-04-20"), settledOn: new Date("2026-05-10"), notes: ["3 days stay", "discharge summary received"] },
  { claimNo: "CLM-4", policyNo: "POL-2026-0005", status: "OPEN", damageCategory: "Surgery", filedOn: new Date("2026-09-12"), settledOn: null, notes: ["waiting for hospital documents"] },
  { claimNo: "CLM-5", policyNo: "POL-2025-0009", status: "SETTLED", damageCategory: "Hospitalisation", filedOn: new Date("2026-01-15"), settledOn: new Date("2026-01-30"), notes: ["cashless claim"] },
  { claimNo: "CLM-6", policyNo: "POL-2026-0006", status: "SETTLED", damageCategory: "Fire", filedOn: new Date("2026-10-02"), settledOn: new Date("2026-10-20"), notes: ["kitchen fire", "surveyor visited"] },
  { claimNo: "CLM-7", policyNo: "POL-2026-0013", status: "OPEN", damageCategory: "Collision", filedOn: new Date("2026-10-18"), settledOn: null, notes: ["survey pending"] },
  { claimNo: "CLM-8", policyNo: "POL-2025-0001", status: "SETTLED", damageCategory: "Hospitalisation", filedOn: new Date("2026-10-25"), settledOn: new Date("2026-11-01"), notes: ["day care procedure"] },
  { claimNo: "CLM-9", policyNo: "POL-2026-0013", status: "SETTLED", damageCategory: "Collision", filedOn: new Date("2026-06-02"), settledOn: new Date("2026-06-12"), notes: ["minor scratches"] },
  { claimNo: "CLM-10", policyNo: "POL-2026-0011", status: "OPEN", damageCategory: "Water Damage", filedOn: new Date("2026-11-20"), settledOn: null, notes: ["pipe burst in bathroom"] },
  { claimNo: "CLM-11", policyNo: "POL-2025-0008", status: "REJECTED", damageCategory: "Theft", filedOn: new Date("2026-03-03"), settledOn: null, notes: ["policy lapsed on loss date"] },
  { claimNo: "CLM-12", policyNo: "POL-2026-0013", status: "SETTLED", damageCategory: "Collision", filedOn: new Date("2026-03-05"), settledOn: new Date("2026-03-26"), notes: ["total loss", "valuation done"] }
]);

// pipeline 1 : claims per status
print("claims per status");
db.claims_notes.aggregate([
  { $match: { filedOn: { $gte: new Date("2026-01-01") } } },
  { $group: { _id: "$status", total: { $sum: 1 } } },
  { $sort: { total: -1, _id: 1 } }
]).forEach(d => print(JSON.stringify(d)));

// pipeline 2 : average settlement time in days (only settled claims)
print("average settlement days by damage category");
db.claims_notes.aggregate([
  { $match: { status: "SETTLED" } },
  { $group: {
      _id: "$damageCategory",
      claims: { $sum: 1 },
      avgDays: { $avg: { $dateDiff: { startDate: "$filedOn", endDate: "$settledOn", unit: "day" } } }
  } },
  { $sort: { avgDays: -1 } }
]).forEach(d => print(JSON.stringify(d)));

print("average settlement days overall");
db.claims_notes.aggregate([
  { $match: { status: "SETTLED" } },
  { $group: {
      _id: null,
      claims: { $sum: 1 },
      avgDays: { $avg: { $dateDiff: { startDate: "$filedOn", endDate: "$settledOn", unit: "day" } } }
  } },
  { $sort: { _id: 1 } }
]).forEach(d => print(JSON.stringify(d)));

// pipeline 3 : top 3 damage categories
print("top 3 damage categories");
db.claims_notes.aggregate([
  { $match: { status: { $in: ["OPEN", "REJECTED", "SETTLED"] } } },
  { $group: { _id: "$damageCategory", total: { $sum: 1 } } },
  { $sort: { total: -1, _id: 1 } },
  { $limit: 3 }
]).forEach(d => print(JSON.stringify(d)));
