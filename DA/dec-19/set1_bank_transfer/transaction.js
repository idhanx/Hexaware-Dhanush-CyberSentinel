// mongo version of the same transfer
// NOTE: multi-document transactions need a replica set (or sharded cluster).
// a standalone mongod will give "Transaction numbers are only allowed on a replica set member"
// run with: mongosh bank_db transaction.js

db = db.getSiblingDB("bank_db");

db.accounts.drop();
db.txns.drop();
db.accounts.insertMany([
  { _id: 101, holder: "Arun", balance: 5000, status: "ACTIVE" },
  { _id: 102, holder: "Meena", balance: 2000, status: "ACTIVE" }
]);

var session = db.getMongo().startSession();
var accs = session.getDatabase("bank_db").accounts;
var txns = session.getDatabase("bank_db").txns;

var from = 101, to = 102, amt = 1000;

session.startTransaction({
  readConcern: { level: "snapshot" },
  writeConcern: { w: "majority" }
});

try {
  var a = accs.findOne({ _id: from });  // accs comes from the session so it is inside the transaction
  if (a.status != "ACTIVE") throw new Error("account not active");
  if (a.balance < amt) throw new Error("insufficient balance");

  accs.updateOne({ _id: from }, { $inc: { balance: -amt } });
  accs.updateOne({ _id: to }, { $inc: { balance: amt } });
  txns.insertMany([
    { acc: from, type: "DEBIT", amount: amt, date: new Date() },
    { acc: to, type: "CREDIT", amount: amt, date: new Date() }
  ]);

  session.commitTransaction();
  print("committed");
} catch (e) {
  session.abortTransaction();
  print("aborted: " + e.message);
} finally {
  session.endSession();
}

printjson(db.accounts.find().toArray());
