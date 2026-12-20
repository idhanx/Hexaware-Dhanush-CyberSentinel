// run with: mongosh reports.js   (mongodb 8.0)
db = db.getSiblingDB("retailreturns");
db.dropDatabase();

db.products.insertMany([
  { _id: 1, name: "Laptop" }, { _id: 2, name: "Phone" }, { _id: 3, name: "Headset" },
  { _id: 4, name: "Cable" }, { _id: 5, name: "Bag" }
]);
db.customers.insertMany([
  { _id: 1, name: "Mohan" }, { _id: 2, name: "Nisha" }, { _id: 3, name: "Omar" },
  { _id: 4, name: "Priya" }, { _id: 5, name: "Quinn" }, { _id: 6, name: "Rhea" }
]);
db.returns.insertMany([
  { _id: 1, productId: 1, customerId: 1, store: "Central", qty: 3, reason: "defect", refund: 1500 },
  { _id: 2, productId: 1, customerId: 2, store: "Hilltop", qty: 1, reason: "defect", refund: 500 },
  { _id: 3, productId: 2, customerId: 1, store: "Central", qty: 2, reason: "changed mind", refund: 400 },
  { _id: 4, productId: 2, customerId: 3, store: "Harbour", qty: 2, reason: "defect", refund: 400 },
  { _id: 5, productId: 3, customerId: 2, store: "Hilltop", qty: 4, reason: "wrong item", refund: 600 },
  { _id: 6, productId: 3, customerId: 4, store: "Lakeside", qty: 2, reason: "defect", refund: null },
  { _id: 7, productId: 4, customerId: 3, store: "Harbour", qty: 5, reason: "changed mind", refund: 100 },
  { _id: 8, productId: 4, customerId: 5, store: "Central", qty: 4, reason: "wrong item", refund: null }
]);
db.returns_feedback.insertMany([
  { returnId: 1, rating: 2, comment: "screen flickers" },
  { returnId: 2, rating: 3, comment: "ok replacement" },
  { returnId: 5, rating: 1, comment: "wrong colour sent" },
  { returnId: 6, rating: 2, comment: "no refund yet" }
]);

// pipeline 1: returns with feedback
// same as returns left join returns_feedback, no feedback gives empty array
print("pipeline 1");
printjson(db.returns.aggregate([
  { $lookup: { from: "returns_feedback", localField: "_id", foreignField: "returnId", as: "fb" } },
  { $project: { reason: 1, store: 1, rating: { $first: "$fb.rating" }, comment: { $first: "$fb.comment" } } },
  { $sort: { _id: 1 } }
]).toArray());

// pipeline 2: returns that have no feedback (sql: left join ... where fb is null)
print("pipeline 2");
printjson(db.returns.aggregate([
  { $lookup: { from: "returns_feedback", localField: "_id", foreignField: "returnId", as: "fb" } },
  { $match: { fb: { $size: 0 } } },
  { $project: { _id: 1, store: 1, reason: 1 } }
]).toArray());

// pipeline 3: average rating per product (returns -> products and feedback)
print("pipeline 3");
printjson(db.returns.aggregate([
  { $lookup: { from: "returns_feedback", localField: "_id", foreignField: "returnId", as: "fb" } },
  { $unwind: "$fb" },   // inner join style, only returns with feedback
  { $lookup: { from: "products", localField: "productId", foreignField: "_id", as: "prod" } },
  { $unwind: "$prod" },
  { $group: { _id: "$prod.name", feedbacks: { $sum: 1 }, avgRating: { $avg: "$fb.rating" } } },
  { $sort: { avgRating: 1 } }
]).toArray());
