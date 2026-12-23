// single document stock update with $inc, no transaction needed
// run with: mongosh retail_db stock_update.js   (works on a standalone mongod too)

db = db.getSiblingDB("retail_db");

db.products.drop();
db.products.insertMany([
  { _id: 3, pname: "Headset", category: "Electronics", stock: 40, reserved: 0 },
  { _id: 4, pname: "Tablet", category: "Electronics", stock: 5, reserved: 0 }
]);

// reserve 5 headsets: the filter checks stock and the $inc changes it in one atomic step
var r = db.products.updateOne(
  { _id: 3, stock: { $gte: 5 } },
  { $inc: { stock: -5, reserved: 5 } }
);
print("headset matched: " + r.matchedCount + " modified: " + r.modifiedCount);
printjson(db.products.findOne({ _id: 3 }));

// try to reserve 9 tablets, only 5 in stock, so nothing matches and nothing changes
r = db.products.updateOne(
  { _id: 4, stock: { $gte: 9 } },
  { $inc: { stock: -9, reserved: 9 } }
);
print("tablet matched: " + r.matchedCount + " modified: " + r.modifiedCount);
printjson(db.products.findOne({ _id: 4 }));

// payment failed, release the 5 headsets
db.products.updateOne({ _id: 3 }, { $inc: { stock: 5, reserved: -5 } });
printjson(db.products.findOne({ _id: 3 }));
